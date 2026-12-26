#include <amxmodx>

#define PLUGIN_NAME "COD MOD by EnCiK"
#define PLUGIN_VERSION "0.1.0"
#define PLUGIN_AUTHOR "EnCiK"

public plugin_init()
{
    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, PLUGIN_AUTHOR);

    log_amx("[COD MOD] Uruchomiono wersje %s.", PLUGIN_VERSION);
}

public client_putinserver(id)
{
    if (!is_user_connected(id))
    {
        return;
    }

    new player_name[32];
    get_user_name(id, player_name, charsmax(player_name));

    log_amx("[COD MOD] Gracz dolaczyl do serwera: %s (slot %d).", player_name, id);
}

public client_disconnected(id)
{
    new player_name[32];
    get_user_name(id, player_name, charsmax(player_name));

    log_amx("[COD MOD] Gracz opuscil serwer: %s (slot %d).", player_name, id);
}
