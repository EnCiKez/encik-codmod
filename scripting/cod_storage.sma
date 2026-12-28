#include <amxmodx>
#include <sqlx>
#include <cod_logic>

#define PLUGIN_NAME "COD MOD - Storage"
#define PLUGIN_VERSION "0.2.0"
#define PLUGIN_AUTHOR "EnCiK"
#define MAX_PLAYERS 32

new Handle:g_hSqlTuple = Empty_Handle;
new g_pSqlHost, g_pSqlUser, g_pSqlPassword, g_pSqlDatabase, g_pSqlPort;
new bool:g_bSqlReady;
new bool:g_bProfileLoading[MAX_PLAYERS + 1];
new bool:g_bProfileLoaded[MAX_PLAYERS + 1];
new g_iPlayerId[MAX_PLAYERS + 1];
new g_iAura[MAX_PLAYERS + 1];
new g_iStoredActiveClass[MAX_PLAYERS + 1];
new g_iStoredPendingClass[MAX_PLAYERS + 1];
new g_sStoredPerks[MAX_PLAYERS + 1][3][48];
new g_iOperationCounter;
// Sesja slotu: identyfikator nadawany przy autoryzacji, z zapisanym authid.
// Callbacki SQL księgują wynik tylko dla bieżącej sesji (GetSessionSlot).
new g_iSession[MAX_PLAYERS + 1];
new g_sSessionAuth[MAX_PLAYERS + 1][40];
new g_iSessionCounter;
new g_pKillRewards;

public plugin_natives()
{
    register_native("cod_storage_is_loaded", "Native_IsLoaded");
    register_native("cod_storage_get_perk", "Native_GetPerk");
    register_native("cod_storage_set_perks", "Native_SetPerks");
    register_native("cod_storage_get_aura", "Native_GetAura");
    register_native("cod_storage_add_aura", "Native_AddAura");
    register_native("cod_storage_get_selected_class", "Native_GetSelectedClass");
    register_native("cod_storage_set_pending_class", "Native_SetPendingClass");
    register_native("cod_storage_commit_pending_class", "Native_CommitPendingClass");
}

public plugin_init()
{
    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, PLUGIN_AUTHOR);
    register_event("DeathMsg", "Event_DeathMsg", "a");
    // Tymczasowo wyłączone: nagrody AURA za zabójstwa i headshoty nie są zatwierdzone.
    // Ręczne operacje AURA (cod_storage_add_aura) działają niezależnie od tego przełącznika.
    g_pKillRewards = register_cvar("cod_aura_kill_rewards", "0");
    g_pSqlHost = register_cvar("cod_sql_host", "");
    g_pSqlUser = register_cvar("cod_sql_user", "");
    g_pSqlPassword = register_cvar("cod_sql_password", "");
    g_pSqlDatabase = register_cvar("cod_sql_database", "");
    g_pSqlPort = register_cvar("cod_sql_port", "3306");
    set_pcvar_flags(g_pSqlPassword, FCVAR_PROTECTED);
    log_amx("[COD MOD][SQL] Storage v%s zaladowany.", PLUGIN_VERSION);
}

public OnConfigsExecuted()
{
    if (g_hSqlTuple != Empty_Handle)
        return;

    new host[64], user[64], password[128], database[64], port[8], hostWithPort[96];
    get_pcvar_string(g_pSqlHost, host, charsmax(host));
    get_pcvar_string(g_pSqlUser, user, charsmax(user));
    get_pcvar_string(g_pSqlPassword, password, charsmax(password));
    get_pcvar_string(g_pSqlDatabase, database, charsmax(database));
    get_pcvar_string(g_pSqlPort, port, charsmax(port));

    if (!host[0] || !user[0] || !database[0] || !port[0] || !password[0])
    {
        log_amx("[COD MOD][SQL] Brak konfiguracji. Wymagane cod_sql_host/user/password/database/port.");
        return;
    }

    new portNumber = str_to_num(port);
    if (portNumber < 1 || portNumber > 65535)
    {
        log_amx("[COD MOD][SQL] Nieprawidlowy port SQL: %s.", port);
        return;
    }

    formatex(hostWithPort, charsmax(hostWithPort), "%s:%d", host, portNumber);
    g_hSqlTuple = SQL_MakeDbTuple(hostWithPort, user, password, database, 0);
    if (g_hSqlTuple == Empty_Handle)
    {
        log_amx("[COD MOD][SQL] Nie udalo sie utworzyc konfiguracji SQLx.");
        return;
    }

    SQL_SetCharset(g_hSqlTuple, "utf8mb4");
    log_amx("[COD MOD][SQL] Testuje polaczenie z baza %s na %s:%d.", database, host, portNumber);
    SQL_ThreadQuery(g_hSqlTuple, "OnDatabasePing", "SELECT 1");
}

public OnDatabasePing(failState, Handle:query, error[], errorCode, data[], dataSize, Float:queueTime)
{
    if (failState != TQUERY_SUCCESS)
    {
        log_amx("[COD MOD][SQL] Blad polaczenia (%d): %s", errorCode, error);
        return;
    }

    g_bSqlReady = true;
    log_amx("[COD MOD][SQL] Polaczenie aktywne. Uruchamiam ladowanie profili.");
    for (new id = 1; id <= MAX_PLAYERS; id++)
    {
        if (is_user_connected(id) && is_user_authorized(id))
            LoadPlayerProfile(id);
    }
}

public client_authorized(id)
{
    EnsureSession(id);
    if (g_bSqlReady)
        LoadPlayerProfile(id);
}

public client_disconnected(id)
{
    if (g_bProfileLoaded[id] && g_iPlayerId[id] > 0 && g_hSqlTuple != Empty_Handle)
    {
        new query[192];
        formatex(query, charsmax(query),
            "UPDATE cod_players SET last_seen = UTC_TIMESTAMP() WHERE player_id = %d",
            g_iPlayerId[id]);
        SQL_ThreadQuery(g_hSqlTuple, "OnQueryNoop", query);
    }
    ResetPlayerData(id);
}

public plugin_end()
{
    if (g_hSqlTuple != Empty_Handle)
    {
        SQL_FreeHandle(g_hSqlTuple);
        g_hSqlTuple = Empty_Handle;
    }
}

EnsureSession(id)
{
    if (g_iSession[id] > 0)
        return;

    g_iSessionCounter = COD_NextSession(g_iSessionCounter);
    g_iSession[id] = g_iSessionCounter;
    get_user_authid(id, g_sSessionAuth[id], 39);
}

// Zwraca slot tylko wtedy, gdy callback nadal dotyczy bieżącej sesji tego gracza
// (ten sam identyfikator sesji, gracz połączony, ten sam authid). W przeciwnym razie 0.
GetSessionSlot(const data[])
{
    new id = find_player("k", data[0]);
    if (id < 1)
        return 0;

    new authid[40];
    new bool:connected = bool:is_user_connected(id);
    get_user_authid(id, authid, charsmax(authid));
    new bool:sameAuth = COD_SameAuthId(authid, g_sSessionAuth[id]);
    if (!COD_SessionIsCurrent(g_iSession[id], data[1], connected, sameAuth))
        return 0;

    return id;
}

LoadPlayerProfile(id)
{
    if (!g_bSqlReady || g_bProfileLoading[id] || g_bProfileLoaded[id] || !is_user_connected(id))
        return;

    EnsureSession(id);

    new nickname[64], safeAuth[96], safeName[128], query[512], data[2];
    if (!COD_IsPersistentSteamId(g_sSessionAuth[id]))
        return;

    get_user_name(id, nickname, charsmax(nickname));
    SQL_QuoteString(Empty_Handle, safeAuth, charsmax(safeAuth), g_sSessionAuth[id]);
    SQL_QuoteString(Empty_Handle, safeName, charsmax(safeName), nickname);
    formatex(query, charsmax(query),
        "INSERT INTO cod_players (steamid, nickname, first_seen, last_seen) VALUES ('%s', '%s', UTC_TIMESTAMP(), UTC_TIMESTAMP()) ON DUPLICATE KEY UPDATE nickname = VALUES(nickname), last_seen = UTC_TIMESTAMP()",
        safeAuth, safeName);

    data[0] = get_user_userid(id);
    data[1] = g_iSession[id];
    g_bProfileLoading[id] = true;
    SQL_ThreadQuery(g_hSqlTuple, "OnPlayerEnsured", query, data, sizeof data);
}

public OnPlayerEnsured(failState, Handle:query, error[], errorCode, data[], dataSize, Float:queueTime)
{
    new id = GetSessionSlot(data);
    if (id < 1)
        return;

    if (failState != TQUERY_SUCCESS)
    {
        g_bProfileLoading[id] = false;
        log_amx("[COD MOD][SQL] Nie udalo sie utworzyc profilu (kod %d): %s", errorCode, error);
        return;
    }

    new safeAuth[96], sql[512], callbackData[2];
    SQL_QuoteString(Empty_Handle, safeAuth, charsmax(safeAuth), g_sSessionAuth[id]);
    formatex(sql, charsmax(sql),
        "INSERT IGNORE INTO cod_player_wallets (player_id) SELECT player_id FROM cod_players WHERE steamid = '%s'",
        safeAuth);
    callbackData[0] = data[0];
    callbackData[1] = data[1];
    SQL_ThreadQuery(g_hSqlTuple, "OnWalletEnsured", sql, callbackData, sizeof callbackData);
}

public OnWalletEnsured(failState, Handle:query, error[], errorCode, data[], dataSize, Float:queueTime)
{
    new id = GetSessionSlot(data);
    if (id < 1)
        return;

    if (failState != TQUERY_SUCCESS)
    {
        g_bProfileLoading[id] = false;
        log_amx("[COD MOD][SQL] Nie udalo sie utworzyc portfela (kod %d): %s", errorCode, error);
        return;
    }

    new safeAuth[96], sql[512], callbackData[2];
    SQL_QuoteString(Empty_Handle, safeAuth, charsmax(safeAuth), g_sSessionAuth[id]);
    formatex(sql, charsmax(sql),
        "INSERT IGNORE INTO cod_player_loadouts (player_id) SELECT player_id FROM cod_players WHERE steamid = '%s'",
        safeAuth);
    callbackData[0] = data[0];
    callbackData[1] = data[1];
    SQL_ThreadQuery(g_hSqlTuple, "OnLoadoutEnsured", sql, callbackData, sizeof callbackData);
}

public OnLoadoutEnsured(failState, Handle:query, error[], errorCode, data[], dataSize, Float:queueTime)
{
    new id = GetSessionSlot(data);
    if (id < 1)
        return;
    if (failState != TQUERY_SUCCESS)
    {
        g_bProfileLoading[id] = false;
        log_amx("[COD MOD][SQL] Nie udalo sie utworzyc loadoutu (kod %d): %s", errorCode, error);
        return;
    }
    new safeAuth[96], sql[768], callbackData[2];
    SQL_QuoteString(Empty_Handle, safeAuth, charsmax(safeAuth), g_sSessionAuth[id]);
    formatex(sql, charsmax(sql),
        "SELECT p.player_id, w.aura, l.active_class_id, l.pending_class_id, l.active_perk_1, l.active_perk_2, l.active_perk_3 FROM cod_players p INNER JOIN cod_player_wallets w ON w.player_id = p.player_id INNER JOIN cod_player_loadouts l ON l.player_id = p.player_id WHERE p.steamid = '%s' LIMIT 1",
        safeAuth);
    callbackData[0] = data[0];
    callbackData[1] = data[1];
    SQL_ThreadQuery(g_hSqlTuple, "OnProfileLoaded", sql, callbackData, sizeof callbackData);
}

public OnProfileLoaded(failState, Handle:query, error[], errorCode, data[], dataSize, Float:queueTime)
{
    new id = GetSessionSlot(data);
    if (id < 1)
        return;

    g_bProfileLoading[id] = false;
    if (failState != TQUERY_SUCCESS)
    {
        log_amx("[COD MOD][SQL] Blad odczytu profilu (kod %d): %s", errorCode, error);
        return;
    }

    if (SQL_NumResults(query) < 1)
    {
        log_amx("[COD MOD][SQL] Profil nie zostal znaleziony po utworzeniu.");
        return;
    }

    SQL_ReadResult(query, 0, g_iPlayerId[id]);
    SQL_ReadResult(query, 1, g_iAura[id]);
    new classKey[48];
    SQL_ReadResult(query, 2, classKey, charsmax(classKey));
    g_iStoredActiveClass[id] = COD_ClassIdFromKey(classKey);
    if (SQL_IsNull(query, 3))
    {
        g_iStoredPendingClass[id] = -1;
    }
    else
    {
        SQL_ReadResult(query, 3, classKey, charsmax(classKey));
        g_iStoredPendingClass[id] = COD_ClassIdFromKey(classKey);
    }
    if (g_iStoredActiveClass[id] < 0)
        g_iStoredActiveClass[id] = 0;
    if (g_iStoredPendingClass[id] < 0)
        g_iStoredPendingClass[id] = -1;
    for (new slot = 0; slot < 3; slot++)
    {
        if (SQL_IsNull(query, 4 + slot))
            g_sStoredPerks[id][slot][0] = 0;
        else
            SQL_ReadResult(query, 4 + slot, g_sStoredPerks[id][slot], 47);
    }
    g_bProfileLoaded[id] = true;
    log_amx("[COD MOD][SQL] Profil zaladowany: slot=%d player_id=%d AURA=%d.",
        id, g_iPlayerId[id], g_iAura[id]);
}

public Event_DeathMsg()
{
    new killer = read_data(1);
    new victim = read_data(2);
    new headshot = read_data(3);

    new bool:validKill = (killer >= 1 && killer <= MAX_PLAYERS && killer != victim
        && is_user_connected(killer) && g_bProfileLoaded[killer]);

    // Gdy przełącznik jest wyłączony, funkcja zwraca 0 i nic nie jest zapisywane.
    new amount = COD_AuraRewardForDeath(get_pcvar_num(g_pKillRewards) != 0, headshot != 0, validKill);
    if (amount <= 0)
        return;

    QueueAuraTransaction(killer, amount, headshot ? "headshot" : "kill");
}

public OnAuraTransaction(failState, Handle:query, error[], errorCode, data[], dataSize, Float:queueTime)
{
    new id = GetSessionSlot(data);
    if (failState != TQUERY_SUCCESS)
    {
        log_amx("[COD MOD][AURA] Transakcja nieudana (kod %d): %s", errorCode, error);
        return;
    }

    // Saldo w bazie dotyczy player_id zapisanego przy kolejkowaniu, a nie gracza obecnego w slocie.
    // Dla nieaktualnej sesji pamięć slotu nie jest zmieniana.
    if (id < 1)
    {
        log_amx("[COD MOD][AURA] Wynik transakcji dla zakonczonej sesji: pamiec slotu nie zmieniona.");
        return;
    }

    if (!g_bProfileLoaded[id])
        return;

    new status[16];
    SQL_ReadResult(query, 0, status, charsmax(status));
    SQL_ReadResult(query, 1, g_iAura[id]);
    log_amx("[COD MOD][AURA] Wynik: %s, saldo=%d.", status, g_iAura[id]);
}

public OnQueryNoop(failState, Handle:query, error[], errorCode, data[], dataSize, Float:queueTime)
{
    if (failState != TQUERY_SUCCESS)
        log_amx("[COD MOD][SQL] Blad zapisu diagnostycznego (kod %d): %s", errorCode, error);
}

public Native_GetSelectedClass(plugin, params)
{
    new id = get_param(1);
    if (id < 1 || id > MAX_PLAYERS || !g_bProfileLoaded[id])
        return -1;
    return g_iStoredPendingClass[id] >= 0 ? g_iStoredPendingClass[id] : g_iStoredActiveClass[id];
}

public Native_SetPendingClass(plugin, params)
{
    new id = get_param(1), classId = get_param(2);
    if (id < 1 || id > MAX_PLAYERS || !g_bProfileLoaded[id] || classId < 0 || classId >= 16)
        return 0;
    new classKey[48], sql[256], data[2];
    COD_ClassKey(classId, classKey, charsmax(classKey));
    formatex(sql, charsmax(sql), "UPDATE cod_player_loadouts SET pending_class_id = '%s' WHERE player_id = %d", classKey, g_iPlayerId[id]);
    data[0] = get_user_userid(id);
    data[1] = g_iSession[id];
    g_iStoredPendingClass[id] = classId;
    SQL_ThreadQuery(g_hSqlTuple, "OnClassWrite", sql, data, sizeof data);
    return 1;
}

public Native_CommitPendingClass(plugin, params)
{
    new id = get_param(1);
    if (id < 1 || id > MAX_PLAYERS || !g_bProfileLoaded[id] || g_iStoredPendingClass[id] < 0)
        return 0;
    new sql[256], data[2];
    formatex(sql, charsmax(sql), "UPDATE cod_player_loadouts SET active_class_id = pending_class_id, pending_class_id = NULL WHERE player_id = %d AND pending_class_id IS NOT NULL", g_iPlayerId[id]);
    data[0] = get_user_userid(id);
    data[1] = g_iSession[id];
    g_iStoredActiveClass[id] = g_iStoredPendingClass[id];
    g_iStoredPendingClass[id] = -1;
    SQL_ThreadQuery(g_hSqlTuple, "OnClassWrite", sql, data, sizeof data);
    return 1;
}

public OnClassWrite(failState, Handle:query, error[], errorCode, data[], dataSize, Float:queueTime)
{
    if (failState != TQUERY_SUCCESS)
        log_amx("[COD MOD][SQL] Blad zapisu loadoutu (kod %d): %s", errorCode, error);
}

COD_ClassIdFromKey(const key[])
{
    new const keys[][] = {"rizzler", "skibidi", "sigma", "npc", "gyatt", "goofy", "fanum", "sigma_male", "rizz_god", "ohio", "gigachad", "delulu", "mewing", "yapper", "bro_cooked", "six_seven"};
    for (new i = 0; i < sizeof keys; i++)
        if (equali(key, keys[i]))
            return i;
    return -1;
}

COD_ClassKey(classId, key[], len)
{
    new const keys[][] = {"rizzler", "skibidi", "sigma", "npc", "gyatt", "goofy", "fanum", "sigma_male", "rizz_god", "ohio", "gigachad", "delulu", "mewing", "yapper", "bro_cooked", "six_seven"};
    if (classId < 0 || classId >= sizeof keys)
        copy(key, len, "rizzler");
    else
        copy(key, len, keys[classId]);
}

public Native_GetPerk(plugin, params)
{
    new id = get_param(1), slot = get_param(2);
    if (id < 1 || id > MAX_PLAYERS || !g_bProfileLoaded[id] || slot < 0 || slot > 2)
    {
        set_string(3, "", get_param(4));
        return 0;
    }
    set_string(3, g_sStoredPerks[id][slot], get_param(4));
    return 1;
}

public Native_SetPerks(plugin, params)
{
    new id = get_param(1);
    if (id < 1 || id > MAX_PLAYERS || !g_bProfileLoaded[id])
        return 0;

    new safe[3][96];
    for (new slot = 0; slot < 3; slot++)
    {
        get_string(2 + slot, g_sStoredPerks[id][slot], 47);
        SQL_QuoteString(Empty_Handle, safe[slot], 95, g_sStoredPerks[id][slot]);
    }

    new sql[512], data[2];
    formatex(sql, charsmax(sql),
        "UPDATE cod_player_loadouts SET active_perk_1 = NULLIF('%s', ''), active_perk_2 = NULLIF('%s', ''), active_perk_3 = NULLIF('%s', '') WHERE player_id = %d",
        safe[0], safe[1], safe[2], g_iPlayerId[id]);
    data[0] = get_user_userid(id);
    data[1] = g_iSession[id];
    SQL_ThreadQuery(g_hSqlTuple, "OnClassWrite", sql, data, sizeof data);
    return 1;
}

public Native_IsLoaded(plugin, params)
{
    new id = get_param(1);
    if (id < 1 || id > MAX_PLAYERS)
        return 0;
    return g_bProfileLoaded[id];
}

public Native_GetAura(plugin, params)
{
    new id = get_param(1);
    if (id < 1 || id > MAX_PLAYERS || !g_bProfileLoaded[id])
        return 0;
    return g_iAura[id];
}

public Native_AddAura(plugin, params)
{
    new id = get_param(1), amount = get_param(2);
    new reason[64];

    if (id < 1 || id > MAX_PLAYERS || !g_bProfileLoaded[id] || amount == 0)
        return 0;

    get_string(3, reason, charsmax(reason));
    return QueueAuraTransaction(id, amount, reason);
}

QueueAuraTransaction(id, amount, const reason[])
{
    new safeReason[128], operationId[64], sql[512], data[2];

    if (!g_bProfileLoaded[id] || amount == 0)
        return 0;

    SQL_QuoteString(Empty_Handle, safeReason, charsmax(safeReason), reason);
    g_iOperationCounter++;
    formatex(operationId, charsmax(operationId), "cod-%d-%d-%d",
        g_iPlayerId[id], get_systime(), g_iOperationCounter);
    formatex(sql, charsmax(sql), "CALL cod_apply_aura_transaction('%s', %d, %d, '%s')",
        operationId, g_iPlayerId[id], amount, safeReason);

    data[0] = get_user_userid(id);
    data[1] = g_iSession[id];
    SQL_ThreadQuery(g_hSqlTuple, "OnAuraTransaction", sql, data, sizeof data);
    return 1;
}

ResetPlayerData(id)
{
    g_bProfileLoading[id] = false;
    g_bProfileLoaded[id] = false;
    g_iPlayerId[id] = 0;
    g_iAura[id] = 0;
    g_iStoredActiveClass[id] = 0;
    g_iStoredPendingClass[id] = -1;
    for (new slot = 0; slot < 3; slot++)
        g_sStoredPerks[id][slot][0] = 0;
    // Koniec sesji: callbacki z tą sesją przestają być ważne.
    g_iSession[id] = 0;
    g_sSessionAuth[id][0] = 0;
}
