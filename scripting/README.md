# Kod źródłowy Pawn / AMX Mod X

## Pluginy obecne w MVP
- `cod_core.sma` - rejestracja moda i logowanie wejścia/wyjścia.
- `cod_storage.sma` - asynchroniczne tworzenie i odczyt profilu SteamID, portfel AURA, natywy storage i nagrody AURA za kill/headshot.
- `cod_classes.sma` - wybór 16 klas startowych, aktywacja przy respawnie, bonusy statystyk i natywy klas.
- `cod_perks.sma` - testowy runtime trzech perków z limitem dwóch slotów (bez trwałego loadoutu).\n- `cod_combat.sma` - centralna obsługa obrażeń pociskowych i wspólnej szansy 1/X klasy/perku.

## Wymagania
- AMX Mod X 1.10.0-git5491.
- Moduły `sqlx` i `fun`.
- Migracje 001 i 002 zastosowane na bazie projektu.
- Szczegóły instalacji: `docs/MVP-TESTING.md`.

## Kolejność pluginów
```ini
cod_core.amxx
cod_storage.amxx
cod_classes.amxx
cod_perks.amxx
cod_combat.amxx
```

## Natywy storage
Deklaracje znajdują się w `scripting/include/cod_storage.inc`:
- `cod_storage_is_loaded(id)`
- `cod_storage_get_aura(id)`
- `cod_storage_add_aura(id, amount, reason[])`

## Ważne ograniczenia
Perki są na razie testowym wyborem w pamięci i nie są zapisywane po wyjściu. EXP, poziomy, double jump, VIP, gildie i pozostałe systemy nie są częścią tego builda. AURA ma limit 2 147 483 647 do czasu wdrożenia bezpiecznej reprezentacji 64-bitowej w Pawn.

Skompilowane pliki .amxx są artefaktami budowania i nie powinny trafiać do repozytorium.

## Przełącznik nagród AURA za zabójstwa

- Cvar `cod_aura_kill_rewards` (domyślnie `0`) steruje automatycznym przyznawaniem AURY za zabójstwa i headshoty w `cod_storage.sma`.
- Wyłączenie nie wpływa na ręczne operacje AURA (`cod_storage_add_aura`) ani na transakcje SQL.
