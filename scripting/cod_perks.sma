#include <amxmodx>
#include <cod_perks>
#include <cod_storage>
#include <cod_logic>

#define PLUGIN_NAME "COD MOD - Perks Runtime"
#define PLUGIN_VERSION "0.3.0"
#define MAX_PLAYERS 32
#define MAX_SLOTS 3

// Wybrane w menu (zapisywane w profilu) i aktywne od ostatniego odrodzenia. -1 = pusty slot.
new g_iSelected[MAX_PLAYERS + 1][MAX_SLOTS];
new g_iActive[MAX_PLAYERS + 1][MAX_SLOTS];
new bool:g_bRestored[MAX_PLAYERS + 1];
new g_iNemesisUserId[MAX_PLAYERS + 1];
new g_pVipFlag;

public plugin_natives()
{
    register_native("cod_perks_get_kill_chance", "NativeGetKillChance");
    register_native("cod_perks_get_effect", "NativeGetEffect");
    register_native("cod_perks_get_hp_penalty", "NativeGetHpPenalty");
    register_native("cod_perks_on_spawn", "NativeOnSpawn");
    register_native("cod_perks_is_nemesis", "NativeIsNemesis");
}

public plugin_init()
{
    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, "EnCiK");
    register_clcmd("say /perk", "CmdPerkMenu");
    register_clcmd("say_team /perk", "CmdPerkMenu");
    register_event("DeathMsg", "Event_DeathMsg", "a");
    // Flaga AMXX dajaca 3 slot perkow (domyslnie "t" = ADMIN_LEVEL_H).
    g_pVipFlag = register_cvar("cod_vip_flag", "t");
}

public client_putinserver(id)
{
    ResetPerks(id);
}

public client_disconnected(id)
{
    ResetPerks(id);
}

ResetPerks(id)
{
    for (new slot = 0; slot < MAX_SLOTS; slot++)
    {
        g_iSelected[id][slot] = -1;
        g_iActive[id][slot] = -1;
    }
    g_bRestored[id] = false;
    g_iNemesisUserId[id] = 0;
}

SlotCount(id)
{
    new flag[8];
    get_pcvar_string(g_pVipFlag, flag, charsmax(flag));
    return COD_PerkSlots((get_user_flags(id) & read_flags(flag)) != 0);
}

FindPerk(const key[])
{
    for (new i = 0; i < PERK_COUNT; i++)
    {
        if (equal(key, g_szPerkIds[i]))
            return i;
    }
    return -1;
}

FindSlot(id, perk)
{
    for (new slot = 0; slot < MAX_SLOTS; slot++)
    {
        if (g_iSelected[id][slot] == perk)
            return slot;
    }
    return -1;
}

// Jednorazowe odtworzenie wyboru z profilu, gdy baza juz go zaladowala.
RestorePerks(id)
{
    if (g_bRestored[id] || !cod_storage_is_loaded(id))
        return;

    new key[48];
    for (new slot = 0; slot < MAX_SLOTS; slot++)
    {
        cod_storage_get_perk(id, slot, key, charsmax(key));
        new perk = FindPerk(key);
        g_iSelected[id][slot] = (perk >= 0 && FindSlot(id, perk) < 0) ? perk : -1;
    }
    g_bRestored[id] = true;
}

SavePerks(id)
{
    new keys[MAX_SLOTS][48];
    for (new slot = 0; slot < MAX_SLOTS; slot++)
    {
        if (g_iSelected[id][slot] >= 0)
            copy(keys[slot], charsmax(keys[]), g_szPerkIds[g_iSelected[id][slot]]);
    }
    cod_storage_set_perks(id, keys[0], keys[1], keys[2]);
}

public CmdPerkMenu(id)
{
    ShowMenu(id, 0);
    return PLUGIN_HANDLED;
}

ShowMenu(id, page)
{
    if (!is_user_connected(id))
        return;

    if (!cod_storage_is_loaded(id))
    {
        client_print(id, print_chat, "[COD MOD] Profil jest jeszcze ladowany. Sprobuj ponownie za chwile.");
        return;
    }
    RestorePerks(id);

    new title[64], label[64], info[4];
    formatex(title, charsmax(title), "\yCOD MOD \w| Perki (sloty: %d)", SlotCount(id));
    new menu = menu_create(title, "HandlePerkMenu");
    for (new i = 0; i < PERK_COUNT; i++)
    {
        num_to_str(i, info, charsmax(info));
        formatex(label, charsmax(label), "%s%s", g_szPerkNames[i], FindSlot(id, i) >= 0 ? " \y[WYBRANY]" : "");
        menu_additem(menu, label, info);
    }
    menu_setprop(menu, MPROP_EXITNAME, "Wyjdz");
    menu_display(id, menu, page);
}

public HandlePerkMenu(id, menu, item)
{
    if (item == MENU_EXIT || !cod_storage_is_loaded(id))
    {
        menu_destroy(menu);
        return PLUGIN_HANDLED;
    }

    new info[4], access, callback;
    menu_item_getinfo(menu, item, access, info, charsmax(info), _, _, callback);
    menu_destroy(menu);

    new perk = str_to_num(info);
    new slot = FindSlot(id, perk);
    if (slot >= 0)
    {
        g_iSelected[id][slot] = -1;
    }
    else
    {
        new slots = SlotCount(id);
        for (new i = 0; i < slots && slot < 0; i++)
        {
            if (g_iSelected[id][i] < 0)
                slot = i;
        }
        if (slot < 0)
        {
            client_print(id, print_chat, "[COD MOD] Wszystkie sloty perkow sa zajete. Najpierw odznacz jeden.");
            ShowMenu(id, item / 7);
            return PLUGIN_HANDLED;
        }
        g_iSelected[id][slot] = perk;
    }

    SavePerks(id);
    client_print(id, print_chat, "[COD MOD] Zapisano. Zmiana zadziala po nastepnym respawnie.");
    ShowMenu(id, item / 7);
    return PLUGIN_HANDLED;
}

public Event_DeathMsg()
{
    new killer = read_data(1);
    new victim = read_data(2);
    if (killer >= 1 && killer <= MAX_PLAYERS && victim >= 1 && victim <= MAX_PLAYERS
        && killer != victim && is_user_connected(killer))
    {
        g_iNemesisUserId[victim] = get_user_userid(killer);
    }
}

public NativeOnSpawn(pluginId, numParams)
{
    new id = get_param(1);
    if (id < 1 || id > MAX_PLAYERS || !is_user_connected(id))
        return 0;

    RestorePerks(id);
    new slots = SlotCount(id);
    for (new slot = 0; slot < MAX_SLOTS; slot++)
        g_iActive[id][slot] = slot < slots ? g_iSelected[id][slot] : -1;
    return 1;
}

public NativeGetEffect(pluginId, numParams)
{
    new id = get_param(1), effect = get_param(2), total = 0;
    if (id < 1 || id > MAX_PLAYERS)
        return 0;

    for (new slot = 0; slot < MAX_SLOTS; slot++)
    {
        new perk = g_iActive[id][slot];
        if (perk >= 0 && g_iPerkEffect[perk] == effect)
            total += g_iPerkValue[perk];
    }
    return total;
}

public NativeGetHpPenalty(pluginId, numParams)
{
    new id = get_param(1), total = 0;
    if (id < 1 || id > MAX_PLAYERS)
        return 0;

    for (new slot = 0; slot < MAX_SLOTS; slot++)
    {
        if (g_iActive[id][slot] >= 0)
            total += g_iPerkHpPenalty[g_iActive[id][slot]];
    }
    return total;
}

// Mianownik 1/X dla aktywnego perku i pasujacej broni (najlepszy z aktywnych).
public NativeGetKillChance(pluginId, numParams)
{
    new id = get_param(1), weapon = get_param(2), best = 0;
    if (id < 1 || id > MAX_PLAYERS || !is_user_connected(id))
        return 0;

    for (new slot = 0; slot < MAX_SLOTS; slot++)
    {
        new perk = g_iActive[id][slot];
        if (perk >= 0 && g_iPerkEffect[perk] == EFFECT_INSTANT_KILL_CHANCE && g_iPerkWeapon[perk] == weapon)
            best = COD_BestKillChance(best, g_iPerkValue[perk]);
    }
    return best;
}

public NativeIsNemesis(pluginId, numParams)
{
    new attacker = get_param(1), victim = get_param(2);
    if (attacker < 1 || attacker > MAX_PLAYERS || victim < 1 || victim > MAX_PLAYERS || !is_user_connected(victim))
        return 0;

    return g_iNemesisUserId[attacker] != 0 && g_iNemesisUserId[attacker] == get_user_userid(victim);
}
