#include <amxmodx>
#include <fun>

#define PLUGIN_NAME "COD MOD - Perks MVP"
#define PLUGIN_VERSION "0.1.0"
#define MAX_PLAYERS 32

new bool:g_bMemeArmor[MAX_PLAYERS + 1];

public plugin_init()
{
    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, "EnCiK");
    register_clcmd("say /perk", "CmdPerkMenu");
    register_clcmd("say_team /perk", "CmdPerkMenu");
    register_event("ResetHUD", "Event_ResetHUD", "be");
}

public client_putinserver(id)
{
    g_bMemeArmor[id] = false;
}

public client_disconnected(id)
{
    remove_task(id + 100);
    g_bMemeArmor[id] = false;
}

public CmdPerkMenu(id)
{
    if (!is_user_connected(id))
        return PLUGIN_HANDLED;

    new menu = menu_create("\yCOD MOD \w| Perki testowe", "HandlePerkMenu");
    menu_additem(menu,
        g_bMemeArmor[id] ? "Meme Armor \y[AKTYWNY]" : "Meme Armor \d[WYLACZONY]",
        "toggle");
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

    g_bMemeArmor[id] = !g_bMemeArmor[id];
    client_print(id, print_chat, "[COD MOD] Meme Armor: %s. Efekt od nastepnego respawnu.",
        g_bMemeArmor[id] ? "WLACZONY" : "WYLACZONY");

    menu_destroy(menu);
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

    client_print(id, print_center, "Perk: MEME ARMOR (+20 HP)");
}
