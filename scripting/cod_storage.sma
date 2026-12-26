#include <amxmodx>
#include <sqlx>

#define PLUGIN_NAME "COD MOD - Storage"
#define PLUGIN_VERSION "0.1.0"
#define PLUGIN_AUTHOR "EnCiK"

new Handle:g_hSqlTuple = Empty_Handle;
new g_pSqlHost;
new g_pSqlUser;
new g_pSqlPassword;
new g_pSqlDatabase;
new g_pSqlPort;

public plugin_init()
{
    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, PLUGIN_AUTHOR);

    g_pSqlHost = register_cvar("cod_sql_host", "127.0.0.1");
    g_pSqlUser = register_cvar("cod_sql_user", "codmod");
    g_pSqlPassword = register_cvar("cod_sql_password", "");
    g_pSqlDatabase = register_cvar("cod_sql_database", "codmod");
    g_pSqlPort = register_cvar("cod_sql_port", "3306");

    set_pcvar_flags(g_pSqlPassword, FCVAR_PROTECTED);
    log_amx("[COD MOD][SQL] Plugin magazynu danych zaladowany.");
}

public plugin_cfg()
{
    new host[64];
    new user[64];
    new password[128];
    new database[64];
    new port[8];
    new hostWithPort[96];
    new portNumber;

    get_pcvar_string(g_pSqlHost, host, charsmax(host));
    get_pcvar_string(g_pSqlUser, user, charsmax(user));
    get_pcvar_string(g_pSqlPassword, password, charsmax(password));
    get_pcvar_string(g_pSqlDatabase, database, charsmax(database));
    get_pcvar_string(g_pSqlPort, port, charsmax(port));

    if (!host[0] || !user[0] || !database[0] || !port[0])
    {
        log_amx("[COD MOD][SQL] Brak wymaganej konfiguracji polaczenia. Sprawdz cod_sql_*.");
        return;
    }

    portNumber = str_to_num(port);
    if (portNumber < 1 || portNumber > 65535)
    {
        log_amx("[COD MOD][SQL] Nieprawidlowy port MySQL: %s.", port);
        return;
    }

    // SQLx odczytuje port z pierwszego argumentu w formacie host:port.
    formatex(hostWithPort, charsmax(hostWithPort), "%s:%d", host, portNumber);
    g_hSqlTuple = SQL_MakeDbTuple(hostWithPort, user, password, database, 0);

    if (g_hSqlTuple == Empty_Handle)
    {
        log_amx("[COD MOD][SQL] Nie udalo sie utworzyc konfiguracji polaczenia.");
        return;
    }

    SQL_SetCharset(g_hSqlTuple, "utf8mb4");

    log_amx("[COD MOD][SQL] Sprawdzanie polaczenia z MySQL...");
    SQL_ThreadQuery(g_hSqlTuple, "OnDatabasePing", "SELECT 1");
}

public OnDatabasePing(failState, Handle:query, error[], errorCode, data[], dataSize, Float:queueTime)
{
    if (failState == TQUERY_SUCCESS)
    {
        log_amx("[COD MOD][SQL] Polaczenie z MySQL dziala poprawnie.");
    }
    else
    {
        log_amx("[COD MOD][SQL] Blad polaczenia/zapytania (kod %d): %s", errorCode, error);
    }

    // SQL_ThreadQuery zarzadza uchwytem zapytania. Nie zwalniamy go recznie.
}

public plugin_end()
{
    if (g_hSqlTuple != Empty_Handle)
    {
        SQL_FreeHandle(g_hSqlTuple);
        g_hSqlTuple = Empty_Handle;
    }
}
