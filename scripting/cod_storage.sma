#include <amxmodx>
#include <sqlx>

#define PLUGIN_NAME "COD MOD - Storage"
#define PLUGIN_VERSION "0.1.1"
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

    // Puste wartosci domyslne pozwalaja wykryc brak sql.cfg.
    g_pSqlHost = register_cvar("cod_sql_host", "");
    g_pSqlUser = register_cvar("cod_sql_user", "");
    g_pSqlPassword = register_cvar("cod_sql_password", "");
    g_pSqlDatabase = register_cvar("cod_sql_database", "");
    g_pSqlPort = register_cvar("cod_sql_port", "3306");

    set_pcvar_flags(g_pSqlPassword, FCVAR_PROTECTED);
    log_amx("[COD MOD][SQL] Plugin magazynu danych zaladowany (v%s).", PLUGIN_VERSION);
}

// Ten forward uruchamia sie po wykonaniu server.cfg, amxx.cfg i konfiguracji mapy.
public OnConfigsExecuted()
{
    new host[64];
    new user[64];
    new password[128];
    new database[64];
    new port[8];
    new hostWithPort[96];
    new portNumber;

    if (g_hSqlTuple != Empty_Handle)
    {
        log_amx("[COD MOD][SQL] Polaczenie zostalo juz zainicjalizowane. Pomijam ponowna inicjalizacje.");
        return;
    }

    get_pcvar_string(g_pSqlHost, host, charsmax(host));
    get_pcvar_string(g_pSqlUser, user, charsmax(user));
    get_pcvar_string(g_pSqlPassword, password, charsmax(password));
    get_pcvar_string(g_pSqlDatabase, database, charsmax(database));
    get_pcvar_string(g_pSqlPort, port, charsmax(port));

    log_amx("[COD MOD][SQL] Konfiguracja odczytana: host='%s', user='%s', database='%s', port='%s', haslo=%s.",
        host, user, database, port, password[0] ? "USTAWIONE" : "PUSTE");

    if (!host[0] || !user[0] || !database[0] || !port[0])
    {
        log_amx("[COD MOD][SQL] Brak wymaganych wartosci. Sprawdz, czy server.cfg wykonuje: exec sql.cfg");
        return;
    }

    portNumber = str_to_num(port);
    if (portNumber < 1 || portNumber > 65535)
    {
        log_amx("[COD MOD][SQL] Nieprawidlowy port SQL: %s.", port);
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

    if (!SQL_SetCharset(g_hSqlTuple, "utf8mb4"))
    {
        log_amx("[COD MOD][SQL] Ostrzezenie: nie udalo sie ustawic zestawu znakow utf8mb4.");
    }

    log_amx("[COD MOD][SQL] Wysylam test polaczenia do serwera bazy danych...");
    SQL_ThreadQuery(g_hSqlTuple, "OnDatabasePing", "SELECT 1");
}

public OnDatabasePing(failState, Handle:query, error[], errorCode, data[], dataSize, Float:queueTime)
{
    if (failState == TQUERY_SUCCESS)
    {
        log_amx("[COD MOD][SQL] Polaczenie z baza danych dziala poprawnie.");
    }
    else
    {
        log_amx("[COD MOD][SQL] Blad polaczenia/zapytania (kod %d): %s", errorCode, error);
        log_amx("[COD MOD][SQL] Dla MariaDB/MySQL sprawdz host, port, uprawnienia i metode uwierzytelniania konta.");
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
