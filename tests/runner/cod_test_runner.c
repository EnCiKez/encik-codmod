/*
 * Minimalny wykonawca testów AMX dla COD MOD.
 *
 * Uruchamia skompilowany program Pawn z funkcją main() i zwraca 0 tylko wtedy,
 * gdy wykonanie zakończyło się bez błędu. Niespełniona asercja (assert) daje
 * AMX_ERR_ASSERT i kończy program z kodem 1.
 *
 * Źródła runtime Pawn (katalog amx) pochodzą z repozytorium compuphase/Pawn.
 * Nie zależy od serwera CS ani AMX Mod X.
 */
#include <stdio.h>
#include "amx.h"
#include "amxaux.h"

// Musi być zgodne z COD_TEST_COMPLETE w tests/logic/*.sma.
#define COD_TEST_COMPLETE 49374

int AMXEXPORT AMXAPI amx_FloatInit(AMX *amx);
int AMXEXPORT AMXAPI amx_FloatCleanup(AMX *amx);

int main(int argc, char *argv[])
{
    AMX amx;
    cell ret = 0;
    int err;

    if (argc < 2)
    {
        fprintf(stderr, "Użycie: %s <program.amx>\n", argv[0]);
        return 2;
    }

    err = aux_LoadProgram(&amx, argv[1], NULL);
    if (err != AMX_ERR_NONE)
    {
        fprintf(stderr, "Nie można załadować %s (kod %d)\n", argv[1], err);
        return 3;
    }

    err = amx_FloatInit(&amx);
    if (err != AMX_ERR_NONE)
    {
        fprintf(stderr, "Nie można zainicjalizować natywów float (kod %d)\n", err);
        aux_FreeProgram(&amx);
        return 4;
    }

    err = amx_Exec(&amx, &ret, AMX_EXEC_MAIN);

    amx_FloatCleanup(&amx);
    aux_FreeProgram(&amx);

    if (err != AMX_ERR_NONE)
    {
        fprintf(stderr, "Błąd wykonania %s: kod %d%s\n", argv[1], err,
            err == AMX_ERR_ASSERT ? " (asercja)" : "");
        return 1;
    }

    // Program musi zwrócić znacznik ukończenia; wczesny return daje 0 i nie przechodzi.
    if (ret != COD_TEST_COMPLETE)
    {
        fprintf(stderr, "Test %s nie dotarł do końca (zwrócono %ld, oczekiwano %d)\n",
            argv[1], (long)ret, COD_TEST_COMPLETE);
        return 1;
    }

    return 0;
}
