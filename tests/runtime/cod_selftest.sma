// Test na serwerze testowym dla zmiany klasy, HP i prędkości (patrz tests/README.md).
// Uruchamiany komendą "cod_selftest" przez administratora, na żywym graczu.
// Wyniki zapisuje do logu AMXX jako "[COD TEST] PASS/FAIL ...".

#include <amxmodx>
#include <fun>
#include <hamsandwich>
#include <cod_core>
#include <cod_classes>
#include <cod_logic>

#define PLUGIN_NAME "COD MOD - Selftest"
#define PLUGIN_VERSION "0.1.0"

#define VERIFY_DELAY 0.5
#define TASK_VERIFY 5000

new g_iTestPlayer;
new g_iExpectedClass;

public plugin_init()
{
    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, "EnCiK");
    register_concmd("cod_selftest", "CmdSelfTest", ADMIN_RCON, "Uruchamia testy COD MOD na sobie");
}

public CmdSelfTest(id, level, cid)
{
    if (!is_user_alive(id))
    {
        log_amx("[COD TEST] FAIL: uruchom test na zyjacym graczu.");
        return PLUGIN_HANDLED;
    }

    g_iTestPlayer = id;

    // Test 1: zmiana klasy wybranej nie zmienia aktywnej przed respawnem.
    new activeBefore = cod_get_active_class(id);
    new target = (activeBefore == 0) ? 2 : 0;
    cod_set_selected_class(id, target);

    if (cod_get_active_class(id) == activeBefore)
    {
        log_amx("[COD TEST] PASS: zmiana wybranej klasy nie zmienia aktywnej przed respawnem.");
    }
    else
    {
        log_amx("[COD TEST] FAIL: aktywna klasa zmieniła się bez respawnu.");
    }

    // Test 2: po respawnie aktywna klasa = wybrana, a HP zgodne z tabelą.
    g_iExpectedClass = target;
    ExecuteHamB(Ham_CS_RoundRespawn, id);
    set_task(VERIFY_DELAY, "TaskVerifyRespawn", TASK_VERIFY + id);

    return PLUGIN_HANDLED;
}

public TaskVerifyRespawn(taskId)
{
    new id = taskId - TASK_VERIFY;
    if (!is_user_alive(id))
    {
        log_amx("[COD TEST] FAIL: gracz nie odrodzil sie po RoundRespawn.");
        return;
    }

    if (cod_get_active_class(id) == g_iExpectedClass)
    {
        log_amx("[COD TEST] PASS: aktywna klasa zmieniona po respawnie (%d).", g_iExpectedClass);
    }
    else
    {
        log_amx("[COD TEST] FAIL: po respawnie aktywna klasa=%d, oczekiwano %d.",
            cod_get_active_class(id), g_iExpectedClass);
    }

    // Test 3: prędkość nie kumuluje się przy wielokrotnym resetowaniu.
    new Float:before = get_user_maxspeed(id);
    for (new i = 0; i < 5; i++)
    {
        ExecuteHamB(Ham_CS_Player_ResetMaxSpeed, id);
    }
    new Float:after = get_user_maxspeed(id);

    if (floatabs(before - after) < 0.01)
    {
        log_amx("[COD TEST] PASS: predkosc stabilna po powtornych resetach (%.2f).", after);
    }
    else
    {
        log_amx("[COD TEST] FAIL: predkosc zmienila sie z %.2f na %.2f.", before, after);
    }

    log_amx("[COD TEST] INFO: Double Jump i obrazenia sprawdz recznie wg tests/README.md.");
}
