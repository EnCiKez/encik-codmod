# Kod źródłowy Pawn / AMX Mod X

W tym katalogu przechowujemy pliki źródłowe Pawn (.sma).

## Istniejące pluginy
- cod_core.sma - rejestracja moda i podstawowa obsługa cyklu życia graczy.
- cod_storage.sma - konfiguracja SQLx i asynchroniczny test połączenia z MariaDB. Na obecnym etapie nie wykonuje jeszcze zapisów profili ani ekonomii.

## Planowane moduły
- cod_player.sma - profile, EXP, poziomy i statystyki.
- cod_classes.sma - klasy i zdolności.
- cod_economy.sma - AURA, sklep i transakcje.
- cod_perks.sma - perki i aktywne zestawy.
- cod_guilds.sma - gildie, bank i AURA WAR.
- cod_events.sma - boss, misje, nagrody dzienne i Lucky Wheel.
- cod_vip.sma - uprawnienia VIP.
- cod_admin.sma - właściciel, administratorzy i logi.
- cod_ui.sma - menu, HUD i komunikaty.

## Uruchomienie modułu storage
1. Włącz moduł SQLx w AMX Mod X.
2. Skompiluj cod_storage.sma kompilatorem zgodnym z AMX Mod X 1.9+.
3. Dodaj cod_core.amxx i cod_storage.amxx do listy pluginów. Rdzeń powinien być ładowany przed modułem storage.
4. Skopiuj configs/sql.cfg.example do lokalnego sql.cfg, uzupełnij dane i dodaj exec sql.cfg do server.cfg. Plugin odczytuje ustawienia w OnConfigsExecuted, po wykonaniu konfiguracji serwera i mapy.
5. Utwórz bazę i użytkownika MariaDB z uprawnieniami tylko do tej bazy. Zalecana wersja to MariaDB 10.11 LTS lub nowsza.
6. Zastosuj migrację data/migrations/001_initial_schema.sql przed uruchomieniem modułu.

Ustaw strefę czasową MariaDB na UTC zgodnie z configs/mariadb.cnf.example.

Nie commituj lokalnego sql.cfg, prawdziwych haseł ani danych produkcyjnych.

Lista modułów opisuje plan. Nie oznacza, że wszystkie wymienione pluginy zostały już napisane. Wspólne pliki include dodamy po zaprojektowaniu interfejsów modułów.

Skompilowane pliki .amxx są artefaktami budowania i nie powinny trafiać do repozytorium.