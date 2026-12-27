// Testy czystej logiki COD MOD (HP, obrażenia, prędkość, Double Jump).
// Nie wymagają serwera ani natywów AMXX. Uruchomienie opisano w tests/README.md.

#include <cod_logic>
#include <float>

new g_iPassed = 0;

// Każdy test jest asercją. Niespełniona asercja przerywa wykonanie z błędem.
// Nazwa testu służy do czytelności w kodzie; kompilator nie przekazuje jej do logu.
Check(bool:condition, const name[])
{
    #pragma unused name
    assert condition;
    g_iPassed++;
}

main()
{
    // HP po bonusie procentowym.
    Check(COD_HealthForPct(0) == 100, "HP: klasa bez bonusu = 100");
    Check(COD_HealthForPct(12) == 112, "HP: NPC +12% = 112");
    Check(COD_HealthForPct(20) == 120, "HP: OHIO FINAL BOSS +20% = 120");
    Check(COD_HealthForPct(7) == 107, "HP: SIX SEVEN +7% = 107");

    // Obrażenia po bonusie procentowym.
    Check(COD_FEqual(COD_ScaleDamage(100.0, 0), 100.0), "Obrazenia: bez bonusu bez zmian");
    Check(COD_FEqual(COD_ScaleDamage(100.0, 8), 108.0), "Obrazenia: RIZZLER +8%");
    Check(COD_FEqual(COD_ScaleDamage(50.0, 12), 56.0), "Obrazenia: 50 z +12% = 56");

    // Łączny procent obrażeń (headshot i broń addytywnie, bez kumulacji składanej).
    Check(COD_DamagePctTotal(0, 10, 7, false, false) == 0, "Obrazenia: bez trafienia w glowe i bez AWP brak bonusu");
    Check(COD_DamagePctTotal(0, 10, 7, true, false) == 10, "Obrazenia: RIZZ GOD headshot +10%");
    Check(COD_DamagePctTotal(0, 10, 7, false, true) == 7, "Obrazenia: SIGMA MALE AWP +7%");
    Check(COD_DamagePctTotal(0, 10, 7, true, true) == 17, "Obrazenia: headshot z AWP sumuje sie addytywnie");
    Check(COD_DamagePctTotal(12, 8, 0, true, false) == 20, "Obrazenia: GOAT damage_pct 12 + headshot 8 = 20");
    Check(COD_FEqual(COD_ScaleDamage(100.0, COD_DamagePctTotal(0, 10, 7, true, true)), 117.0), "Obrazenia: 100 z +17% = 117");

    // Rozróżnienie pocisków od innych obrażeń (granat, nóż, upadek).
    Check(COD_IsBulletDamage(COD_DMG_BULLET), "Obrazenia: DMG_BULLET rozpoznany jako pocisk");
    Check(COD_IsBulletDamage(COD_DMG_BULLET | (1 << 3)), "Obrazenia: pocisk z dodatkowymi bitami nadal pociskiem");
    Check(!COD_IsBulletDamage(0), "Obrazenia: brak bitow nie jest pociskiem");
    Check(!COD_IsBulletDamage(1 << 2), "Obrazenia: inny typ obrazen nie jest pociskiem");

    // Headshot: tylko trafienie w głowę bronią palną (nóż nie dostaje bonusu headshota).
    Check(COD_HeadshotBonusApplies(COD_HITGROUP_HEAD, false), "Headshot: trafienie w glowe z bronia palna");
    Check(!COD_HeadshotBonusApplies(COD_HITGROUP_HEAD, true), "Headshot: trafienie w glowe nozem nie liczy sie");
    Check(!COD_HeadshotBonusApplies(2, false), "Headshot: trafienie w korpus nie liczy sie");

    // Prędkość: pierwsze ustawienie po świeżym resecie silnika.
    new Float:base = 0.0;
    new Float:applied = 0.0;
    new Float:result = COD_ComputeMaxSpeed(250.0, 0.0, base, 7);
    Check(COD_FEqual(result, 267.5), "Predkosc: SKIBIDI +7% z 250 = 267.5");
    Check(COD_FEqual(base, 250.0), "Predkosc: zapamietana baza = 250");
    applied = result;

    // Kolejne wywołania bez resetu silnika nie mogą kumulować bonusu.
    for (new i = 0; i < 5; i++)
    {
        result = COD_ComputeMaxSpeed(applied, applied, base, 7);
        applied = result;
    }
    Check(COD_FEqual(applied, 267.5), "Predkosc: brak kumulacji po powtorzeniach");

    // Silnik zresetował prędkość do bazy: bonus liczony od nowa.
    result = COD_ComputeMaxSpeed(250.0, applied, base, 7);
    Check(COD_FEqual(result, 267.5), "Predkosc: po resecie silnika bonus nie rosnie");

    // Zmiana klasy z bonusem ujemnym (OHIO -4%) po stronie silnika.
    applied = result;
    result = COD_ComputeMaxSpeed(applied, applied, base, -4);
    Check(COD_FEqual(result, 240.0), "Predkosc: OHIO -4% z bazy 250 = 240");

    // Double Jump / Triple Jump.
    Check(COD_CanExtraJump(0, 1, 0, COD_IN_JUMP, 0), "Double Jump: pierwszy skok w powietrzu");
    Check(!COD_CanExtraJump(1, 1, 0, COD_IN_JUMP, 0), "Double Jump: drugi skok w powietrzu odrzucony");
    Check(!COD_CanExtraJump(0, 1, 0, COD_IN_JUMP, COD_IN_JUMP), "Double Jump: przytrzymanie spacji nie daje skoku");
    Check(!COD_CanExtraJump(0, 1, COD_FL_ONGROUND, COD_IN_JUMP, 0), "Double Jump: na ziemi nie liczy sie jako dodatkowy");
    Check(!COD_CanExtraJump(0, 0, 0, COD_IN_JUMP, 0), "Double Jump: klasa bez dodatkowych skokow");
    Check(COD_CanExtraJump(1, 2, 0, COD_IN_JUMP, 0), "Triple Jump: trzeci skok w powietrzu dozwolony");

    // Sentinel: liczba wykonanych asercji musi zgadzać się z liczbą testów.
    assert g_iPassed == 31;
}
