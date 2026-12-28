#include <cod_logic>
#define COD_TEST_COMPLETE 49374
new g_iPassed = 0;
Check(bool:condition, const name[])
{
    #pragma unused name
    assert condition;
    g_iPassed++;
}
main()
{
    Check(COD_BestKillChance(0, 0) == 0, "Brak zrodel nie daje szansy");
    Check(COD_BestKillChance(14, 0) == 14, "Klasa bez perku zachowuje szanse");
    Check(COD_BestKillChance(0, 10) == 10, "Perk bez klasy zachowuje szanse");
    Check(COD_BestKillChance(14, 10) == 10, "Wygrywa silniejsza szansa perku");
    Check(COD_BestKillChance(10, 14) == 10, "Wygrywa silniejsza szansa klasy");
    Check(COD_BestKillChance(1, 1) == 1, "1/1 pozostaje gwarantowane");
    Check(COD_BestKillChance(-1, 14) == 14, "Ujemna wartosc klasy jest ignorowana");
    Check(COD_KillChanceTriggered(14, 1), "Rzut 1 aktywuje 1/14");
    Check(!COD_KillChanceTriggered(14, 14), "Rzut 14 nie aktywuje 1/14");
    Check(!COD_KillChanceTriggered(0, 1), "Brak szansy nie aktywuje efektu");
    Check(!COD_KillChanceTriggered(14, 0), "Rzut poza zakresem odrzucony");
    Check(!COD_KillChanceTriggered(14, 15), "Rzut ponad mianownik odrzucony");
    assert g_iPassed == 12;
    return COD_TEST_COMPLETE;
}
