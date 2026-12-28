#include <amxmodx>
#include <fun>
#include <cstrike>

#define PLUGIN_NAME "COD MOD - Perks Runtime"
#define PLUGIN_VERSION "0.2.0"
#define MAX_PLAYERS 32
#define PERK_M4A1_EXECUTION 0
#define PERK_AWP_EXECUTION 1

new bool:g_bM4Execution[MAX_PLAYERS + 1];
new bool:g_bAwpExecution[MAX_PLAYERS + 1];
new bool:g_bMemeArmor[MAX_PLAYERS + 1];

public plugin_natives()
{
    register_native("cod_perks_get_kill_chance", "NativeGetKillChance");
}

public plugin_init()
{
    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, "EnCiK");
    register_clcmd("say /perk", "CmdPerkMenu");
    register_clcmd("say_team /perk", "CmdPerkMenu");
    register_event("ResetHUD", "Event_ResetHUD", "be");
}

public client_putinserver(id)
{
    ResetPerks(id);
}

public client_disconnected(id)
{
    remove_task(id + 100);
    ResetPerks(id);
}

CountActivePerks(id)
{
    return (g_bM4Execution[id] ? 1 : 0) + (g_bAwpExecution[id] ? 1 : 0) + (g_bMemeArmor[id] ? 1 : 0);
}

ResetPerks(id)
{
    g_bM4Execution[id] = false;
    g_bAwpExecution[id] = false;
    g_bMemeArmor[id] = false;
}

public CmdPerkMenu(id)
{
    if (!is_user_connected(id))
        return PLUGIN_HANDLED;

    new menu = menu_create("\\yCOD MOD \\w| Perki (tryb testowy)", "HandlePerkMenu");
    menu_additem(menu, g_bM4Execution[id] ? "VETERAN INSTINCT M4A1 1/14 \\y[AKTYWNY]" : "VETERAN INSTINCT M4A1 1/14", "0");
    menu_additem(menu, g_bAwpExecution[id] ? "AWP EXECUTION 1/10 \\y[AKTYWNY]" : "AWP EXECUTION 1/10", "1");
    menu_additem(menu, g_bMemeArmor[id] ? "MEME ARMOR +20 HP \\y[AKTYWNY]" : "MEME ARMOR +20 HP", "2");
    menu_setprop(menu, MPROP_EXITNAME, "Wyjdz");
    menu_display(id, menu);
    return PLUGIN_HANDLED;
}

public HandlePerkMenu(id, menu, item)
{
    if (item == MENU_EXIT)
    {
        menu_destroy(menu);
        return PLUGIN_HANDLED;
    }

    new info[4], access, callback;
    menu_item_getinfo(menu, item, access, info, charsmax(info), _, _, callback);
    new selected = str_to_num(info);
    new bool:wasActive;
    switch (selected)
    {
        case PERK_M4A1_EXECUTION: wasActive = g_bM4Execution[id];
        case PERK_AWP_EXECUTION: wasActive = g_bAwpExecution[id];
        case 2: wasActive = g_bMemeArmor[id];
    }
    if (!wasActive && CountActivePerks(id) >= 2)
    {
        client_print(id, print_chat, "[COD MOD] Masz juz zajete 2 sloty perkow.");
        menu_destroy(menu);
        CmdPerkMenu(id);
        return PLUGIN_HANDLED;
    }
    switch (selected)
    {
        case PERK_M4A1_EXECUTION: g_bM4Execution[id] = !g_bM4Execution[id];
        case PERK_AWP_EXECUTION: g_bAwpExecution[id] = !g_bAwpExecution[id];
        case 2: g_bMemeArmor[id] = !g_bMemeArmor[id];
    }
    client_print(id, print_chat, "[COD MOD] Zmieniono aktywne perki. Efekty bojowe dzialaja od razu; wybor testowy nie jest jeszcze zapisywany w profilu.");
    menu_destroy(menu);
    CmdPerkMenu(id);
    return PLUGIN_HANDLED;
}

public Event_ResetHUD(id)
{
    if (is_user_alive(id) && g_bMemeArmor[id])
    {
        remove_task(id + 100);
        set_task(0.45, "TaskApplyPerk", id + 100);
    }
}

public TaskApplyPerk(taskId)
{
    new id = taskId - 100;
    if (!is_user_alive(id) || !g_bMemeArmor[id])
        return;

    new health = get_user_health(id);
    if (health > 0 && health < 2147483627)
        set_user_health(id, health + 20);
}

// Jeden punkt integracji dla silnika walki. Mianownik zwracany jest tylko
// dla aktywnego perku i pasującej broni.
public NativeGetKillChance(pluginId, numParams)
{
    new id = get_param(1);
    new weapon = get_param(2);
    if (id < 1 || id > MAX_PLAYERS || !is_user_connected(id))
        return 0;

    if (weapon == CSW_M4A1 && g_bM4Execution[id]) return 14;
    if (weapon == CSW_AWP && g_bAwpExecution[id]) return 10;
    return 0;
}
