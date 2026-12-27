# Status wdrożenia bonusów klas

Źródło wartości: `configs/classes.json`. Stan obowiązuje dla etapu A.
Test `tests/check_class_bonuses.py` pilnuje, żeby ten dokument i tabele w kodzie się zgadzały.

## Wdrożone (działają w grze po respawnie)

| Bonus | Znaczenie w kodzie | Klasy |
|---|---|---|
| `health_pct` | HP = 100 + 100 * procent / 100 | NPC 12, OHIO FINAL BOSS 20, GIGACHAD 10, SIX SEVEN 7 |
| `damage_pct` | Obrażenia zadawane przez gracza zwiększone o procent | RIZZLER 8, SIGMA 5, GIGACHAD 6, MEWING 4, BRO IS COOKED 3, SIX SEVEN 4 |
| `speed_pct` | Maksymalna prędkość po resecie silnika zwiększona o procent; bonus nie kumuluje się | SKIBIDI 7, GYATT 3, OHIO FINAL BOSS -4, SIX SEVEN 3 |
| `headshot_damage_pct` | Obrażenia zwiększone o procent tylko przy trafieniu w głowę (TraceAttack, hitgroup HEAD) | RIZZ GOD 10, GOAT 8 |
| `weapon_damage_pct` | Obrażenia zwiększone o procent tylko przy AWP (`CSW_AWP`) | SIGMA MALE 7 |

Bonusy obrażeń (`damage_pct`, `headshot_damage_pct`, `weapon_damage_pct`) sumują się addytywnie w `COD_DamagePctTotal` i nie składają się z sobą.

Double Jump (jeden dodatkowy skok w powietrzu) jest zaimplementowany dla wszystkich klas startowych. Działanie w grze wymaga testu na serwerze testowym (patrz `tests/README.md`).

## Niewdrożone (nie deklarować jako działające)

| Bonus | Klasy z bonusem | Uwagi |
|---|---|---|
| `armor_pct` | SIGMA 8 | Zasada: 100 bazowych AP + procent bonusu. Wdrożenie wstrzymane do zatwierdzenia. |
| `damage_close_pct` | GYATT 10 | Wymaga rozpoznania dystansu. |
| `aura_kill_pct` | GOOFY 8, FANUM TAX 15 | Wymaga systemu AURA. |
| `reload_pct` | SKIBIDI 8, GOOFY 5, YAPPER 5 | Wymaga hooka przeładowania. |
| `scope_speed_pct` | SIGMA MALE 8 | Wymaga hooka lunety. |
| `headshot_aura_pct` | RIZZLER 5 | Wymaga systemu AURA. |
| `recoil_pct` | RIZZ GOD 8 | Wymaga modyfikacji odrzutu. |
| `critical_chance_pct` | DELULU 4 | Wymaga systemu krytyków. |
| `critical_damage_pct` | DELULU 35 | Wymaga systemu krytyków. |
| `accuracy_pct` | MEWING 10 | Wymaga modyfikacji rozrzutu. |
| `assist_aura_pct` | YAPPER 20 | Wymaga systemu asyst i AURA. |
| `armor_penetration_pct` | BRO IS COOKED 10 | Wymaga modyfikacji pancerza. |

## Klasa GOAT

GOAT jest klasą premium z `configs/classes.json`. Nie jest dostępna do wyboru, dopóki nie wdrożymy zakupów premium. Jego bonusy (`health_pct` 12, `damage_pct` 12, `headshot_damage_pct` 8) są w tabelach, ale nie wejdą w grę, dopóki klasa nie jest dostępna.
