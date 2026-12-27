# Propozycje mechanik dla niejednoznacznych bonusów klas

Ten dokument zawiera propozycje, a nie decyzje. Żadna wartość tutaj nie jest zatwierdzona i żadna nie trafia do `configs/classes.json` ani do `scripting/cod_classes.sma`, dopóki właściciel jej nie zatwierdzi.

Wartości procentowe pochodzą z `configs/classes.json`. Propozycje dotyczą tylko tego, jak mechanika ma działać, oraz ewentualnych progów, które trzeba będzie zatwierdzić osobno.

## 1. damage_close_pct (GYATT, XM1014, +10%)

**Problem:** JSON nie definiuje odległości, od której bonus działa.

**Propozycja:** Bonus dotyczy pocisków, gdy odległość między atakującym a ofiarą jest nie większa niż próg `COD_CLOSE_RANGE`. Odległość liczona przez `entity_range` w momencie trafienia w `OnTraceAttack`. Dla wartości przeliczeniowej: 1 m w CS to około 40 jednostek.

**Opcje progu do zatwierdzenia:**
- A: 500 jednostek (około 12,5 m)
- B: 1000 jednostek (około 25 m)

**Testy:** Czysta funkcja `COD_IsCloseRange(distance, threshold)` z testami granic. Efekt w grze w teście runtime.

## 2. reload_pct (SKIBIDI MP5 8%, GOOFY AUG 5%, YAPPER P90 5%)

**Problem:** Nie wiadomo, czy procent skraca czas przeładowania, czy zwiększa szybkość przeładowania, ani które wartości są progiem.

**Propozycja:** Czas przeładowania skracany o procent: `czas * (100 - pct) / 100`. Dla 8% czas jest 92% wartości bazowej. Wdrożenie przez post-hook `Ham_Weapon_Reload` i korektę czasu końca przeładowania (`m_flNextPrimaryAttack` / `m_flTimeWeaponIdle`). Trzeba potwierdzić na ReHLDS, że korekta nie łamie animacji.

**Testy:** Funkcja `COD_ScaleReloadTime` z testami w logice. Efekt w grze w teście runtime.

## 3. scope_speed_pct (SIGMA MALE AWP, +8%)

**Problem:** Nie wiadomo, czy bonus dotyczy prędkości poruszania się w lunecie.

**Propozycja:** Gdy gracz jest przybliżony (lunetą), maksymalna prędkość rośnie o procent. Stan przybliżenia z `cs_get_user_zoom`. Wdrożenie w `OnResetMaxSpeed`, bez kumulacji z `speed_pct`, bo SIGMA MALE tego nie ma.

**Testy:** Funkcja `COD_ComputeZoomSpeed` w logice. Efekt w grze w teście runtime.

## 4. recoil_pct (RIZZ GOD Scout, +8%)

**Problem:** Nie wiadomo, czy procent zmniejsza, czy zwiększa odrzut. Słowo „bonus” sugeruje zmniejszenie.

**Propozycja:** Zmniejszenie odrzutu o procent: `punchangle * (100 - pct) / 100` po każdym strzale. Hook post na `Ham_Weapon_PrimaryAttack` z korektą `pev_punchangle` gracza. Trzeba potwierdzić, że wartość punchangle jest stosowana przed kolejnym strzałem w ReHLDS.

**Testy:** Funkcja `COD_ScaleRecoil` w logice. Efekt w grze w teście runtime.

## 5. critical_chance_pct i critical_damage_pct (DELULU, 4% i 35%)

**Problem:** Brak definicji systemu krytyków. Nie wiadomo, czy 4 oznacza 4 punkty procentowe szansy, czy 4% szansy bazowej.

**Propozycja:**
- Szansa krytyka: 4 punkty procentowe na pocisk, czyli `random_num(1,100) <= 4`. Brak bazowej szansy u innych klas.
- Obrażenia krytyczne: +35% obrażeń pocisku, dodane addytywnie do `COD_DamagePctTotal`, tak jak headshot.
- Krytyk liczony w `OnTraceAttack`, przed skalowaniem.

**Do zatwierdzenia:** czy krytyk jest wizualnie oznaczany i czy działa z headshotem na tym samym pocisku (propozycja: tak, addytywnie).

**Testy:** `COD_IsCritRoll(roll, chance)` z testami granic (1 trafia, 4 trafia, 5 nie). Efekt w grze w teście runtime.

## 6. accuracy_pct (MEWING Five-seveN, +10%)

**Problem:** Nie wiadomo, jak zmienić rozrzut i czy hook jest dostępny w ReHLDS.

**Propozycja:** Zmniejszenie rozrzutu o procent przez korektę kąta pocisku w `Ham_TraceAttack` albo `FireBullets`. Wymaga zbadania, czy ReHLDS udostępnia wektor rozrzutu przed wystrzałem. Bez potwierdzenia nie wdrażać.

**Testy:** Funkcja `COD_ScaleSpread` w logice. Efekt w grze w teście runtime.

## 7. armor_penetration_pct (BRO IS COOKED G3SG1, +10%)

**Status:** Zablokowane przez wstrzymany `armor_pct`. Nie projektować przed zatwierdzeniem pancerza.

## 8. Pozostałe pola zależne od AURA i asyst

`aura_kill_pct`, `headshot_aura_pct`, `assist_aura_pct`: patrz `docs/aura-rewards-design.md`.

## Ogólne zasady propozycji

- Każda wartość progowa musi zostać zatwierdzona przed wpisaniem do konfiguracji.
- Każda mechanika musi mieć czystą funkcję w `scripting/include/cod_logic.inc` z testem w `tests/logic`.
- Efekt w grze jest oznaczany jako nieprzetestowany do czasu testu runtime na serwerze CS 1.6.
