#include <amxmodx>
#include <fakemeta>
#include <hamsandwich>
#include <cstrike>
#include <cod_logic>

#define PLUGIN_NAME "COD MOD by EnCiK"
#define PLUGIN_VERSION "0.2.1"
#define PLUGIN_AUTHOR "EnCiK"

#define MAX_PLAYERS 32

// Przesunięcia ID zadań, żeby nie kolidowały z innymi modułami (ID gracza + offset).
#define TASK_JOIN 1000
#define TASK_RESPAWN 2000

#define RESPAWN_DELAY 2.0
#define MAX_EXTRA_JUMPS 2

new g_iExtraJumps[MAX_PLAYERS + 1];
new g_iJumpsUsed[MAX_PLAYERS + 1];

// Stan rundy i mapy: odradzanie jest dozwolone tylko w trakcie rundy.
new bool:g_bRoundEnded;
new bool:g_bMapEnding;
new g_pRoundInfinite;

public plugin_natives()
{
    register_native("cod_set_extra_jumps", "NativeSetExtraJumps");
}

public plugin_init()
{
    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, PLUGIN_AUTHOR);

    RegisterHam(Ham_Spawn, "player", "OnPlayerSpawn", 1);
    RegisterHam(Ham_Killed, "player", "OnPlayerKilled", 1);
    register_forward(FM_PlayerPreThink, "OnPlayerPreThink");

    register_logevent("OnRoundEnd", 2, "1=Round_End");
    register_logevent("OnRoundStart", 2, "1=Round_Start");

    // ReGameDLL_CS: TDM nie może kończyć rundy po czasie, bombie, hostach ani wybiciu drużyny.
    // Wartość 1 blokuje wszystkie warunki końca rundy. Wymagany ReGameDLL_CS.
    g_pRoundInfinite = get_cvar_pointer("mp_round_infinite");
    if (g_pRoundInfinite)
    {
        set_pcvar_num(g_pRoundInfinite, 1);
        log_amx("[COD MOD] TDM: mp_round_infinite ustawiono na 1 (rundy nie koncza sie automatycznie).");
    }
    else
    {
        log_amx("[COD MOD][BLAD] Brak cvara mp_round_infinite. TDM wymaga ReGameDLL_CS; sprawdz GameDLL.");
    }

    log_amx("[COD MOD] Uruchomiono wersje %s (TDM, Double Jump, respawn).", PLUGIN_VERSION);
}

public plugin_end()
{
    // Po tym zdarzeniu nie planujemy już odrodzeń.
    g_bMapEnding = true;
}

public client_putinserver(id)
{
    if (!is_user_connected(id))
    {
        return;
    }

    g_iExtraJumps[id] = 0;
    g_iJumpsUsed[id] = 0;

    new player_name[32];
    get_user_name(id, player_name, charsmax(player_name));

    log_amx("[COD MOD] Gracz dolaczyl do serwera: %s (slot %d).", player_name, id);

    // Krótkie opóźnienie, bo ustawienie drużyny tuż po połączeniu bywa ignorowane.
    set_task(1.0, "TaskAutoJoin", TASK_JOIN + id);
}

public client_disconnected(id)
{
    remove_task(TASK_JOIN + id);
    remove_task(TASK_RESPAWN + id);

    g_iExtraJumps[id] = 0;
    g_iJumpsUsed[id] = 0;

    new player_name[32];
    get_user_name(id, player_name, charsmax(player_name));

    log_amx("[COD MOD] Gracz opuscil serwer: %s (slot %d).", player_name, id);
}

// Odradzanie jest dozwolone tylko w trakcie rundy i przed zmianą mapy.
bool:CanRespawnNow()
{
    return !g_bRoundEnded && !g_bMapEnding;
}

public OnRoundEnd()
{
    g_bRoundEnded = true;

    // Anuluj odrodzenia zaplanowane przed końcem rundy.
    new players[MAX_PLAYERS], count, i;
    get_players(players, count, "h");
    for (i = 0; i < count; i++)
    {
        remove_task(TASK_RESPAWN + players[i]);
    }
}

public OnRoundStart()
{
    g_bRoundEnded = false;
}

// Przydział do drużyny TDM: mniej liczna drużyna dostaje nowego gracza.
public TaskAutoJoin(taskId)
{
    new id = taskId - TASK_JOIN;
    if (!is_user_connected(id) || g_bMapEnding)
    {
        return;
    }

    // Między rundami nie przydzielamy drużyny od razu, tylko ponawiamy próbę po chwili.
    if (g_bRoundEnded)
    {
        set_task(1.0, "TaskAutoJoin", taskId);
        return;
    }

    new CsTeams:current = cs_get_user_team(id);
    if (current == CS_TEAM_T || current == CS_TEAM_CT)
    {
        return;
    }

    new players[MAX_PLAYERS], count, i;
    new ctCount = 0, tCount = 0;
    get_players(players, count, "h");
    for (i = 0; i < count; i++)
    {
        switch (cs_get_user_team(players[i]))
        {
            case CS_TEAM_CT: ctCount++;
            case CS_TEAM_T: tCount++;
        }
    }

    if (ctCount <= tCount)
    {
        cs_set_user_team(id, CS_TEAM_CT);
    }
    else
    {
        cs_set_user_team(id, CS_TEAM_T);
    }

    ExecuteHamB(Ham_CS_RoundRespawn, id);
}

public OnPlayerSpawn(id)
{
    if (!is_user_alive(id))
    {
        return;
    }

    // Każde odrodzenie zaczyna się z pełną liczbą skoków do wykorzystania.
    g_iJumpsUsed[id] = 0;
}

public OnPlayerKilled(victim, attacker, shouldgib)
{
    remove_task(TASK_RESPAWN + victim);

    if (CanRespawnNow())
    {
        set_task(RESPAWN_DELAY, "TaskRespawn", TASK_RESPAWN + victim);
    }

    return HAM_IGNORED;
}

public TaskRespawn(taskId)
{
    new id = taskId - TASK_RESPAWN;
    if (!is_user_connected(id) || is_user_alive(id) || !CanRespawnNow())
    {
        return;
    }

    new CsTeams:team = cs_get_user_team(id);
    if (team != CS_TEAM_T && team != CS_TEAM_CT)
    {
        return;
    }

    ExecuteHamB(Ham_CS_RoundRespawn, id);
}

// Double Jump: dodatkowe skoki w powietrzu. Pierwszy skok z ziemi to zwykły skok silnika.
public OnPlayerPreThink(id)
{
    if (!is_user_alive(id))
    {
        return FMRES_IGNORED;
    }

    new flags = pev(id, pev_flags);
    if (flags & FL_ONGROUND)
    {
        g_iJumpsUsed[id] = 0;
        return FMRES_IGNORED;
    }

    new buttons = pev(id, pev_button);
    new oldButtons = pev(id, pev_oldbuttons);

    if (COD_CanExtraJump(g_iJumpsUsed[id], g_iExtraJumps[id], flags, buttons, oldButtons))
    {
        g_iJumpsUsed[id]++;

        new Float:velocity[3];
        pev(id, pev_velocity, velocity);
        velocity[2] = COD_JUMP_VELOCITY;
        set_pev(id, pev_velocity, velocity);
    }

    return FMRES_IGNORED;
}

public NativeSetExtraJumps(pluginId, numParams)
{
    new id = get_param(1);
    new count = get_param(2);

    if (id < 1 || id > MAX_PLAYERS || !is_user_connected(id))
    {
        return 0;
    }

    if (count < 0)
    {
        count = 0;
    }
    else if (count > MAX_EXTRA_JUMPS)
    {
        count = MAX_EXTRA_JUMPS;
    }

    g_iExtraJumps[id] = count;
    return 1;
}
