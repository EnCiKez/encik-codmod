# Status wdrożenia bonusów klas

Źródło wartości: `configs/classes.json` (17 klas, 34 wpisy bonusów, 17 różnych nazw pól).
Test `tests/check_class_bonuses.py` pilnuje zgodności tabel Pawn z JSON i tego, że każde pole jest jawnie oznaczone.

## Jak liczymy

- **Wpis** to jedna para klasa + pole w JSON. Jest 34 wpisy.
- **Pole** to nazwa bonusu, np. `damage_pct`. Jest 17 różnych pól; `damage_pct` występuje w 7 klasach i liczy się jako 7 wpisów, nie jako jedno pole.
- Stan wdrożenia: 19 wpisów wdrożonych, 15 niewdrożonych (w tym `armor_pct`).

### Rozbieżność 16 kontra 19

Wcześniejsze raporty podawały 16 wdrożonych wpisów, a potem 19. Obie liczby są poprawne, ale dotyczą różnych momentów:

- Przed tą zmianą wdrożone były 16 wpisów: `health_pct` (5), `damage_pct` (7), `speed_pct` (4).
- Dodano 3 wpisy: `headshot_damage_pct` dla RIZZ GOD i GOAT oraz `weapon_damage_pct` dla SIGMA MALE.
- Wcześniejszy raport „2 z 18” liczył pola (nazwy), a nie wpisy: 2 nowe pola to 3 nowe wpisy. Mieszanie tych dwóch miar było błędem w raporcie.

Pola w tej chwili: wdrożone 5 z 17 (`health_pct`, `damage_pct`, `speed_pct`, `headshot_damage_pct`, `weapon_damage_pct`), niewdrożone 12 z 17.

## Tabela wszystkich 34 wpisów

| # | Pole | Klasa | Wartość z JSON | Status | Plik obsługujący | Sposób testowania |
|---|---|---|---|---|---|---|
| 1 | `damage_pct` | RIZZLER | 8 | Wdrożone | scripting/cod_classes.sma: OnTraceAttack (pociski), cod_combat.sma: OnTakeDamage (niepociskowe) | Test logiki COD_ScaleDamage; w grze: runtime, ten sam strzał z bonusem i bez |
| 2 | `headshot_aura_pct` | RIZZLER | 5 | Zablokowane: wymaga nagród AURA w grze | brak; projekt w docs/aura-rewards-design.md | po wdrożeniu nagród AURA |
| 3 | `speed_pct` | SKIBIDI | 7 | Wdrożone | scripting/cod_classes.sma: OnResetMaxSpeed (COD_ComputeMaxSpeed) | Test logiki prędkości bez kumulacji; w grze: runtime |
| 4 | `reload_pct` | SKIBIDI | 8 | Wymaga decyzji: znaczenie procentu niejasne | brak | propozycja w docs/class-bonus-proposals.md |
| 5 | `damage_pct` | SIGMA | 5 | Wdrożone | scripting/cod_classes.sma: OnTraceAttack (pociski), cod_combat.sma: OnTakeDamage (niepociskowe) | Test logiki COD_ScaleDamage; w grze: runtime, ten sam strzał z bonusem i bez |
| 6 | `armor_pct` | SIGMA | 8 | Wstrzymane: wymaga osobnego zatwierdzenia właściciela | brak (celowo) | brak; nie wdrażać przed zatwierdzeniem |
| 7 | `health_pct` | NPC | 12 | Wdrożone | scripting/cod_classes.sma: OnPlayerSpawn (COD_HealthForPct) | Test logiki HP (test_cod_logic); w grze: runtime, spawn z HP |
| 8 | `damage_close_pct` | GYATT | 10 | Wymaga decyzji: brak progu odległości | brak | propozycja w docs/class-bonus-proposals.md |
| 9 | `speed_pct` | GYATT | 3 | Wdrożone | scripting/cod_classes.sma: OnResetMaxSpeed (COD_ComputeMaxSpeed) | Test logiki prędkości bez kumulacji; w grze: runtime |
| 10 | `aura_kill_pct` | GOOFY | 8 | Zablokowane: wymaga nagród AURA w grze | brak; projekt w docs/aura-rewards-design.md | po wdrożeniu nagród AURA |
| 11 | `reload_pct` | GOOFY | 5 | Wymaga decyzji: znaczenie procentu niejasne | brak | propozycja w docs/class-bonus-proposals.md |
| 12 | `aura_kill_pct` | FANUM TAX | 15 | Zablokowane: wymaga nagród AURA w grze | brak; projekt w docs/aura-rewards-design.md | po wdrożeniu nagród AURA |
| 13 | `weapon_damage_pct` | SIGMA MALE | 7 | Wdrożone (poprawione w tej turze) | scripting/cod_classes.sma: OnTraceAttack, CSW_AWP, COD_DamagePctTotal | Test logiki COD_DamagePctTotal; w grze: runtime, AWP i inna broń |
| 14 | `scope_speed_pct` | SIGMA MALE | 8 | Wymaga decyzji: moment i zakres działania niejasne | brak | propozycja w docs/class-bonus-proposals.md |
| 15 | `headshot_damage_pct` | RIZZ GOD | 10 | Wdrożone (poprawione w tej turze) | scripting/cod_classes.sma: OnTraceAttack, COD_DamagePctTotal | Test logiki COD_DamagePctTotal i COD_HeadshotBonusApplies (wykonywany w CI); w grze: runtime, trafienie w głowę, w korpus i nożem |
| 16 | `recoil_pct` | RIZZ GOD | 8 | Wymaga decyzji: mechanika odrzutu niejasna | brak | propozycja w docs/class-bonus-proposals.md |
| 17 | `health_pct` | OHIO FINAL BOSS | 20 | Wdrożone | scripting/cod_classes.sma: OnPlayerSpawn (COD_HealthForPct) | Test logiki HP (test_cod_logic); w grze: runtime, spawn z HP |
| 18 | `speed_pct` | OHIO FINAL BOSS | -4 | Wdrożone | scripting/cod_classes.sma: OnResetMaxSpeed (COD_ComputeMaxSpeed) | Test logiki prędkości bez kumulacji; w grze: runtime |
| 19 | `health_pct` | GIGACHAD | 10 | Wdrożone | scripting/cod_classes.sma: OnPlayerSpawn (COD_HealthForPct) | Test logiki HP (test_cod_logic); w grze: runtime, spawn z HP |
| 20 | `damage_pct` | GIGACHAD | 6 | Wdrożone | scripting/cod_classes.sma: OnTraceAttack (pociski), cod_combat.sma: OnTakeDamage (niepociskowe) | Test logiki COD_ScaleDamage; w grze: runtime, ten sam strzał z bonusem i bez |
| 21 | `critical_chance_pct` | DELULU | 4 | Wymaga decyzji: system krytyków niezdefiniowany | brak | propozycja w docs/class-bonus-proposals.md |
| 22 | `critical_damage_pct` | DELULU | 35 | Wymaga decyzji: system krytyków niezdefiniowany | brak | propozycja w docs/class-bonus-proposals.md |
| 23 | `damage_pct` | MEWING | 4 | Wdrożone | scripting/cod_classes.sma: OnTraceAttack (pociski), cod_combat.sma: OnTakeDamage (niepociskowe) | Test logiki COD_ScaleDamage; w grze: runtime, ten sam strzał z bonusem i bez |
| 24 | `accuracy_pct` | MEWING | 10 | Wymaga decyzji: mechanika rozrzutu niejasna | brak | propozycja w docs/class-bonus-proposals.md |
| 25 | `assist_aura_pct` | YAPPER | 20 | Zablokowane: wymaga asyst i nagród AURA | brak; projekt w docs/aura-rewards-design.md | po wdrożeniu asyst i AURA |
| 26 | `reload_pct` | YAPPER | 5 | Wymaga decyzji: znaczenie procentu niejasne | brak | propozycja w docs/class-bonus-proposals.md |
| 27 | `armor_penetration_pct` | BRO IS COOKED | 10 | Zablokowane: wymaga systemu pancerza (wstrzymanego) | brak | po zatwierdzeniu pancerza |
| 28 | `damage_pct` | BRO IS COOKED | 3 | Wdrożone | scripting/cod_classes.sma: OnTraceAttack (pociski), cod_combat.sma: OnTakeDamage (niepociskowe) | Test logiki COD_ScaleDamage; w grze: runtime, ten sam strzał z bonusem i bez |
| 29 | `health_pct` | SIX SEVEN | 7 | Wdrożone | scripting/cod_classes.sma: OnPlayerSpawn (COD_HealthForPct) | Test logiki HP (test_cod_logic); w grze: runtime, spawn z HP |
| 30 | `damage_pct` | SIX SEVEN | 4 | Wdrożone | scripting/cod_classes.sma: OnTraceAttack (pociski), cod_combat.sma: OnTakeDamage (niepociskowe) | Test logiki COD_ScaleDamage; w grze: runtime, ten sam strzał z bonusem i bez |
| 31 | `speed_pct` | SIX SEVEN | 3 | Wdrożone | scripting/cod_classes.sma: OnResetMaxSpeed (COD_ComputeMaxSpeed) | Test logiki prędkości bez kumulacji; w grze: runtime |
| 32 | `damage_pct` | GOAT | 10 | Wdrożone | scripting/cod_classes.sma: OnTraceAttack (pociski), cod_combat.sma: OnTakeDamage (niepociskowe) | Test logiki COD_ScaleDamage; w grze: runtime, ten sam strzał z bonusem i bez |
| 33 | `health_pct` | GOAT | 10 | Wdrożone | scripting/cod_classes.sma: OnPlayerSpawn (COD_HealthForPct) | Test logiki HP (test_cod_logic); w grze: runtime, spawn z HP |
| 34 | `headshot_damage_pct` | GOAT | 5 | Wdrożone (poprawione w tej turze) | scripting/cod_classes.sma: OnTraceAttack, COD_DamagePctTotal | Test logiki COD_DamagePctTotal i COD_HeadshotBonusApplies (wykonywany w CI); w grze: runtime, trafienie w głowę, w korpus i nożem |

Legenda statusu:
- **Wdrożone** — jest kod i test logiki. Efekt w grze nie został jeszcze sprawdzony na serwerze CS 1.6; test runtime jest opisany w `tests/README.md`.
- **Wstrzymane** — wymaga osobnego zatwierdzenia właściciela. Nie wdrażać.
- **Wymaga decyzji** — mechanika nie jest jednoznaczna. Propozycje są w `docs/class-bonus-proposals.md`. Nie są zatwierdzone.
- **Zablokowane** — zależy od innego systemu (AURA, asysty, pancerz). Projekt AURA w `docs/aura-rewards-design.md`.

## Zasady obsługi bonusów pociskowych

- Pociski są skalowane w `OnTraceAttack`, dla każdego trafienia osobno. Dzięki temu śrut liczy się poprawnie.
- Obrażenia niepociskowe (granat, nóż, upadek) dostają tylko `damage_pct` w `OnTakeDamage`.
- Bonusy pociskowe sumują się addytywnie w `COD_DamagePctTotal`, bez składania.
- Bonusy nie zależą od stanu zapamiętanego między odrodzeniami. Klasa jest czytana z `g_iActiveClass` przy każdym trafieniu, a zmiana klasy działa od następnego respawnu.

## Wdrożone bonusy: szczegóły

- `health_pct`: HP = 100 + 100 · procent / 100, stosowane przy odrodzeniu.
- `damage_pct`: obrażenia zwiększone o procent; pociski w `OnTraceAttack`, reszta w `OnTakeDamage`.
- `speed_pct`: maksymalna prędkość po resecie silnika; bonus nie kumuluje się (`COD_ComputeMaxSpeed`).
- `headshot_damage_pct`: obrażenia zwiększone tylko przy trafieniu w głowę (hitgroup HEAD) bronią palną. Nóż nie dostaje tego bonusu (`COD_HeadshotBonusApplies`).
- `weapon_damage_pct`: obrażenia zwiększone tylko przy AWP (`CSW_AWP`).
- Double Jump: cecha bazowa każdej klasy, nie wpis w JSON.

## Klasa GOAT

GOAT jest klasą premium i nie jest dostępna do wyboru, dopóki nie wdrożymy zakupów premium. Jego bonusy `health_pct` 12, `damage_pct` 12 i `headshot_damage_pct` 8 są w tabelach, ale nie wejdą w grę, dopóki klasa nie jest dostępna.
