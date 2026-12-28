#include <amxmodx>
#include <fun>
#include <fakemeta>
#include <hamsandwich>
#include <cstrike>
#include <cod_core>
#include <cod_logic>
#include <cod_storage>
#include <cod_perks>

#define PLUGIN_NAME "COD MOD - Classes"
#define PLUGIN_VERSION "0.2.1"
#define PLUGIN_AUTHOR "EnCiK"

#define MAX_PLAYERS 32
#define CLASS_COUNT 17
#define PREMIUM_GOAT 16

// Dane z configs/classes.json (16 klas startowych) oraz premium GOAT (indeks 16).
// Wdrożone są bonusy: health_pct, damage_pct, speed_pct, headshot_damage_pct, weapon_damage_pct.
// Pozostałe bonusy z JSON nie są jeszcze obsługiwane (patrz docs/class-bonus-status.md).
new const g_szClassNames[CLASS_COUNT][] = {
    "RIZZLER", "SKIBIDI", "SIGMA", "NPC", "GYATT", "GOOFY", "FANUM TAX", "SIGMA MALE",
    "RIZZ GOD", "OHIO FINAL BOSS", "GIGACHAD", "DELULU", "MEWING", "YAPPER", "BRO IS COOKED",
    "SIX SEVEN", "GOAT"
};

new const g_szClassWeapons[CLASS_COUNT][] = {
    "weapon_deagle", "weapon_mp5navy", "weapon_ak47", "weapon_m4a1", "weapon_xm1014",
    "weapon_aug", "weapon_famas", "weapon_awp", "weapon_scout", "weapon_m249",
    "weapon_m3", "weapon_galil", "weapon_fiveseven", "weapon_p90", "weapon_g3sg1",
    "weapon_m4a1", ""
};

// Pelny zapas amunicji wg limitow CS 1.6, w kolejnosci klas.
new const g_iClassBpAmmo[CLASS_COUNT] = {
    35, 120, 90, 90, 32, 90, 90, 30, 90, 200, 32, 90, 100, 100, 90, 90, 0
};

new const g_iClassHealthPct[CLASS_COUNT] = {
    0, 0, 0, 12, 0, 0, 0, 0, 0, 20, 10, 0, 0, 0, 0, 7, 10
};

new const g_iClassDamagePct[CLASS_COUNT] = {
    8, 0, 5, 0, 0, 0, 0, 0, 0, 0, 6, 0, 4, 0, 3, 4, 10
};

new const g_iClassSpeedPct[CLASS_COUNT] = {
    0, 7, 0, 0, 3, 0, 0, 0, 0, -4, 0, 0, 0, 0, 0, 3, 0
};

new const g_iClassHeadshotDmgPct[CLASS_COUNT] = {
    0, 0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 5
};

new const g_iClassWeaponDmgPct[CLASS_COUNT] = {
    0, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0
};

// Klasa wybrana w menu (zmiana dopiero po respawnie) i klasa aktywna (stosowana w grze).
new g_iSelectedClass[MAX_PLAYERS + 1];
new g_iActiveClass[MAX_PLAYERS + 1];
new g_iMaxHealth[MAX_PLAYERS + 1];


// Stan prędkości: ostatnio ustawiona wartość i zapamiętana baza, żeby bonus się nie kumulował.
new Float:g_flSpeedApplied[MAX_PLAYERS + 1];
new Float:g_flSpeedBase[MAX_PLAYERS + 1];

public plugin_natives()
{
    register_native("cod_get_selected_class", "NativeGetSelectedClass");
    register_native("cod_get_active_class", "NativeGetActiveClass");
    register_native("cod_classes_get_max_health", "NativeGetMaxHealth");
    register_native("cod_set_selected_class", "NativeSetSelectedClass");
    register_native("cod_classes_get_kill_chance", "NativeGetKillChance");
    register_native("cod_classes_get_damage_pct", "NativeGetDamagePct");
}

public plugin_init()
{
    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, PLUGIN_AUTHOR);

    register_clcmd("say /class", "CmdClassMenu");
    register_clcmd("say_team /class", "CmdClassMenu");

    RegisterHam(Ham_Spawn, "player", "OnPlayerSpawn", 1);
    RegisterHam(Ham_CS_Player_ResetMaxSpeed, "player", "OnResetMaxSpeed", 1);
}

public client_putinserver(id)
{
    g_iSelectedClass[id] = 0;
    g_iActiveClass[id] = 0;
    g_flSpeedApplied[id] = 0.0;
    g_flSpeedBase[id] = 0.0;
}

public client_disconnected(id)
{
    g_iSelectedClass[id] = 0;
    g_iActiveClass[id] = 0;
    g_flSpeedApplied[id] = 0.0;
    g_flSpeedBase[id] = 0.0;
}

// Zwraca 1, jeśli klasa została wybrana. GOAT nie jest jeszcze dostępny do wyboru.
bool:SetSelectedClass(id, classId)
{
    if (classId < 0 || classId >= PREMIUM_GOAT)
    {
        return false;
    }

    if (!cod_storage_is_loaded(id) || !cod_storage_set_pending_class(id, classId))
        return false;
    g_iSelectedClass[id] = classId;
    return true;
}

public CmdClassMenu(id)
{
    if (!is_user_connected(id))
    {
        return PLUGIN_HANDLED;
    }

    new menu = menu_create("\yCOD MOD \w| Wybierz klase", "HandleClassMenu");
    new item[4], label[96];

    for (new i = 0; i < CLASS_COUNT; i++)
    {
        num_to_str(i, item, charsmax(item));

        if (i == PREMIUM_GOAT)
        {
            formatex(label, charsmax(label), "%s \d(premium - wkrotce)", g_szClassNames[i]);
        }
        else
        {
            new hp = COD_HealthForPct(g_iClassHealthPct[i]);
            formatex(label, charsmax(label), "%s \d(HP: %d)%s%s",
                g_szClassNames[i], hp,
                g_iSelectedClass[id] == i ? " \y[WYBRANA]" : "",
                g_iActiveClass[id] == i ? " \w[AKTYWNA]" : "");
        }

        menu_additem(menu, label, item);
    }

    menu_setprop(menu, MPROP_EXITNAME, "Wyjdz");
    menu_display(id, menu);
    return PLUGIN_HANDLED;
}

public HandleClassMenu(id, menu, item)
{
    if (item == MENU_EXIT)
    {
        menu_destroy(menu);
        return PLUGIN_HANDLED;
    }

    new info[4], access, callback;
    menu_item_getinfo(menu, item, access, info, charsmax(info), _, _, callback);
    new classId = str_to_num(info);

    if (classId == PREMIUM_GOAT)
    {
        client_print(id, print_chat, "^4[COD MOD]^1 Klasa ^3GOAT^1 bedzie dostepna po wdrozeniu zakupow premium.");
    }
    else if (!cod_storage_is_loaded(id))
    {
        client_print(id, print_chat, "^4[COD MOD]^1 Profil jest jeszcze ladowany. Sprobuj ponownie za chwile.");
    }
    else if (SetSelectedClass(id, classId))
    {
        client_print(id, print_chat,
            "^4[COD MOD]^1 Wybrano klase ^3%s^1. Zacznie obowiazywac po nastepnym respawnie.",
            g_szClassNames[classId]);
    }

    menu_destroy(menu);
    return PLUGIN_HANDLED;
}

// Klasa wybrana staje się aktywna dopiero tutaj, przy odrodzeniu.
public OnPlayerSpawn(id)
{
    if (!is_user_alive(id))
    {
        return;
    }

    new storedClass = cod_storage_get_selected_class(id);
    if (storedClass >= 0 && storedClass < PREMIUM_GOAT)
        g_iSelectedClass[id] = storedClass;
    g_iActiveClass[id] = g_iSelectedClass[id];
    new classId = g_iActiveClass[id];
    if (cod_storage_is_loaded(id))
        cod_storage_commit_pending_class(id);

    // Nowe odrodzenie zaczyna prędkość od świeżej bazy silnika.
    g_flSpeedApplied[id] = 0.0;
    g_flSpeedBase[id] = 0.0;

    strip_user_weapons(id);
    give_item(id, "weapon_knife");

    if (g_szClassWeapons[classId][0] != EOS)
    {
        give_item(id, g_szClassWeapons[classId]);
        cs_set_user_bpammo(id, get_weaponid(g_szClassWeapons[classId]), g_iClassBpAmmo[classId]);
    }

    // Perki wybrane w menu zaczynaja dzialac od tego odrodzenia.
    cod_perks_on_spawn(id);
    new healthPct = g_iClassHealthPct[classId]
        + cod_perks_get_effect(id, EFFECT_HEALTH_PCT)
        + cod_perks_get_effect(id, EFFECT_RESPAWN_HEALTH_PCT)
        - cod_perks_get_hp_penalty(id);
    g_iMaxHealth[id] = COD_HealthForPct(COD_CapHealthPct(healthPct));
    set_user_health(id, g_iMaxHealth[id]);

    // Double Jump jest cechą każdej klasy; perk moze dodac trzeci skok.
    cod_set_extra_jumps(id, 1 + cod_perks_get_effect(id, EFFECT_EXTRA_JUMP));

    client_print(id, print_center, "Klasa: %s", g_szClassNames[classId]);
}

// Wszystkie obrażenia (pociski i pozostałe) rozlicza wspólny cod_combat.

public OnResetMaxSpeed(id)
{
    if (!is_user_alive(id))
    {
        return HAM_IGNORED;
    }

    new pct = COD_CapSpeedPct(g_iClassSpeedPct[g_iActiveClass[id]]
        + cod_perks_get_effect(id, EFFECT_SPEED_PCT));
    if (pct == 0)
    {
        return HAM_IGNORED;
    }

    new Float:current = get_user_maxspeed(id);
    new Float:result = COD_ComputeMaxSpeed(current, g_flSpeedApplied[id], g_flSpeedBase[id], pct);

    set_user_maxspeed(id, result);
    g_flSpeedApplied[id] = result;
    return HAM_IGNORED;
}

public NativeGetSelectedClass(pluginId, numParams)
{
    new id = get_param(1);
    if (id < 1 || id > MAX_PLAYERS)
    {
        return -1;
    }

    return g_iSelectedClass[id];
}

public NativeGetActiveClass(pluginId, numParams)
{
    new id = get_param(1);
    if (id < 1 || id > MAX_PLAYERS)
    {
        return -1;
    }

    return g_iActiveClass[id];
}

public NativeGetMaxHealth(pluginId, numParams)
{
    new id = get_param(1);
    return (id >= 1 && id <= MAX_PLAYERS) ? g_iMaxHealth[id] : 0;
}

public NativeSetSelectedClass(pluginId, numParams)
{
    new id = get_param(1);
    new classId = get_param(2);

    if (id < 1 || id > MAX_PLAYERS || !is_user_connected(id))
    {
        return 0;
    }

    return SetSelectedClass(id, classId) ? 1 : 0;
}

// Zwraca mianownik szansy klasy dla konkretnej broni. 0 oznacza brak efektu.
// Sigma Male: AWP 1/15. Six Seven: M4A1 1/20.
public NativeGetKillChance(pluginId, numParams)
{
    new id = get_param(1);
    new weapon = get_param(2);
    if (id < 1 || id > MAX_PLAYERS || !is_user_connected(id))
        return 0;

    switch (g_iActiveClass[id])
    {
        case 7: return weapon == CSW_AWP ? 15 : 0;
        case 15: return weapon == CSW_M4A1 ? 20 : 0;
    }
    return 0;
}

// Procent obrażeń klasowych dla pojedynczego trafienia. Centralny silnik walki
// wywołuje tę funkcję w swoim Ham_TraceAttack, aby nie rejestrować drugiego hooka.
public NativeGetDamagePct(pluginId, numParams)
{
    new id = get_param(1);
    new weapon = get_param(2);
    new hitgroup = get_param(3);

    if (id < 1 || id > MAX_PLAYERS || !is_user_connected(id))
        return 0;

    new classId = g_iActiveClass[id];
    if (classId < 0 || classId >= CLASS_COUNT)
        return 0;

    new bool:knife = (weapon == CSW_KNIFE);
    new bool:headshot = COD_HeadshotBonusApplies(hitgroup, knife);
    new bool:awp = (weapon == CSW_AWP);

    return COD_DamagePctTotal(
        g_iClassDamagePct[classId],
        g_iClassHeadshotDmgPct[classId],
        g_iClassWeaponDmgPct[classId],
        headshot,
        awp
    );
}
