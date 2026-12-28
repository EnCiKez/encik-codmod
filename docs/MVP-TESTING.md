# Instrukcja testowa MVP

## Zakres
Ten build jest wczesnym MVP do testów technicznych. Zawiera:
- `cod_core.amxx` - logowanie zdarzen wejscia/wyjscia.
- `cod_storage.amxx` - asynchroniczny profil SteamID, portfel AURA, natywy i nagrody AURA za kill/headshot.
- `cod_classes.amxx` - 16 klas.
- `cod_perks.amxx` - 16 perków z katalogu, sloty 2/3, zapis w profilu.
- `cod_combat.amxx` - obrażenia, limity bonusów, efekty 1/X.

Nie zawiera jeszcze EXP, sklepu, rynku, dropów, gildii ani systemu VIP poza 3. slotem.

## Wymagania
- Counter-Strike 1.6 na ReHLDS + ReGameDLL.
- AMX Mod X 1.10.0-git5491.
- Moduły AMXX: `mysql` (natywy SQLx), `fun`, `cstrike`, `fakemeta`, `hamsandwich`.
- MySQL jako baza docelowa. CI sprawdza migracje na MariaDB 10.11.

## Instalacja bazy
Wykonaj migracje w podanej kolejności na pustej bazie projektu:

```bash
mysql -u COD_USER -p COD_DATABASE < data/migrations/001_initial_schema.sql
mysql -u COD_USER -p COD_DATABASE < data/migrations/002_aura_transactions.sql
mysql -u COD_USER -p COD_DATABASE < data/migrations/003_classes_perks_inventory.sql
```

Nie uruchamiaj migracji na istniejącej bazie bez kopii zapasowej i sprawdzenia tabel.

## Konfiguracja SQLx
Utwórz lokalny plik konfiguracji serwera, np. `cstrike/addons/amxmodx/configs/sql.cfg`:

```cfg
cod_sql_host "127.0.0.1"
cod_sql_user "cod_user"
cod_sql_password "USTAW_LOKALNE_HASLO"
cod_sql_database "cod_database"
cod_sql_port "3306"
```

Hasła nie umieszczaj w repozytorium. Dopisz `exec addons/amxmodx/configs/sql.cfg` na końcu `addons/amxmodx/configs/amxx.cfg` (wykonuje się po rejestracji cvarów, a przed `OnConfigsExecuted`).

## Pluginy
Włącz moduły w `configs/modules.ini`: `mysql`, `fun`, `cstrike`, `fakemeta`, `hamsandwich`.

W `configs/plugins.ini` dodaj w tej kolejności:

```ini
cod_core.amxx
cod_storage.amxx
cod_classes.amxx
cod_perks.amxx
cod_combat.amxx
mapchooser.amxx
```

`mapchooser.amxx` to standardowy plugin AMX Mod X do głosowania na mapę. Ustaw `mp_timelimit` i `maps.ini`. Nie sprawdzono jeszcze, jak działa razem z `mp_round_infinite 1`.

## Komendy w grze
- `/class` - wybór jednej z 16 klas; efekt po respawnie.
- `/perk` - wybór perków (2 sloty, VIP 3; flaga w cvarze `cod_vip_flag`, domyślnie `t`); efekt po respawnie.

Wybór klasy i perków jest zapisywany w bazie. Menu zawiera 16 z 60 perków. Na czas testów wszystkie są dostępne bez zdobywania.

## Test odbiorczy
1. Sprawdź `amxx plugins` i `amxx modules`.
2. Wejdź na serwer i sprawdź log `[COD MOD][SQL] Profil zaladowany`.
3. Wybierz klasę i 2 perki, odrodź się, sprawdź HP, prędkość i obrażenia.
4. Trzeci perk bez flagi VIP musi zostać odrzucony; z flagą przyjęty.
5. Wyjdź i wejdź ponownie: klasa i perki muszą zostać.
6. Sprawdź EXTRA BOUNCE (trzeci skok), LAST BULLET, REVENGE ARC i granaty z BLAST PADDING.
7. Poczekaj na koniec `mp_timelimit` i sprawdź głosowanie na mapę.
8. Zweryfikuj logi SQLx i AMXX.

## Ważne ograniczenia
- AURA ma limit 2 147 483 647 (signed 32-bit Pawn).
- Nagrody AURA za zabójstwa są domyślnie wyłączone (`cod_aura_kill_rewards 0`).
- EXP nie jest zaimplementowany; model wymaga decyzji.
- To build testowy, nie produkcyjny.
