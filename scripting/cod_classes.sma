#include <amxmodx>
#include <fun>

#define PLUGIN_NAME "COD MOD - Classes MVP"
#define PLUGIN_VERSION "0.1.0"
#define MAX_PLAYERS 32

new const g_szClassNames[][] = {
    "RIZZLER",
    "SIGMA",
    "SIX SEVEN"
};
new const g_iClassHealth[] = { 125, 110, 100 };

new g_iSelectedClass[MAX_PLAYERS + 1];

public plugin_init()
{
    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, "EnCiK");
    register_clcmd("say /class", "CmdClassMenu");
    register_clcmd("say_team /class", "CmdClassMenu");
    register_event("ResetHUD", "Event_ResetHUD", "be");
}

public client_putinserver(id)
{
    g_iSelectedClass[id] = 0;
}

public client_disconnected(id)
{
    remove_task(id);
    g_iSelectedClass[id] = 0;
}

public CmdClassMenu(id)
{
    if (!is_user_connected(id))
        return PLUGIN_HANDLED;

    new menu = menu_create("\yCOD MOD \w| Wybierz klase", "HandleClassMenu");
    new item[4], label[96];

    for (new i = 0; i < sizeof g_szClassNames; i++)
    {
        num_to_str(i, item, charsmax(item));
        formatex(label, charsmax(label), "%s \d(HP: %d)%s",
            g_szClassNames[i], g_iClassHealth[i],
            g_iSelectedClass[id] == i ? " \y[WYBRANA]" : "");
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

    if (classId >= 0 && classId < sizeof g_szClassNames)
    {
        g_iSelectedClass[id] = classId;
        client_print_color(id, print_team_default,
            "^4[COD MOD]^1 Wybrano klase ^3%s^1. Zmiana zadziala po nastepnym respawnie.",
            g_szClassNames[classId]);
    }

    menu_destroy(menu);
    return PLUGIN_HANDLED;
}

public Event_ResetHUD(id)
{
    if (is_user_alive(id))
    {
        remove_task(id);
        set_task(0.25, "TaskApplyClass", id);
    }
}

public TaskApplyClass(id)
{
    if (!is_user_alive(id))
        return;

    new classId = g_iSelectedClass[id];
    if (classId < 0 || classId >= sizeof g_szClassNames)
        classId = 0;

    set_user_health(id, g_iClassHealth[classId]);
    client_print(id, print_center, "Klasa: %s", g_szClassNames[classId]);
}
