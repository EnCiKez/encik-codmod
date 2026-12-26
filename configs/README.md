# Konfiguracja

W tym katalogu przechowujemy bezpieczne, opisane przykłady konfiguracji serwera i pluginów.

## MariaDB / SQLx
- Zalecanym i pierwszym środowiskiem docelowym jest MariaDB 10.11 LTS lub nowsza.
- AMX Mod X SQLx korzysta ze starszego stosu klienckiego MySQL, dlatego nie zakładamy zgodności MySQL 8 z domyślnym uwierzytelnianiem `caching_sha2_password` bez testu na docelowym binarium.
- Przykładowe ustawienia połączenia znajdują się w `sql.cfg.example`.
- Skopiuj plik do lokalnego `sql.cfg`, wpisz dane dostępowe i wykonaj go z `server.cfg` poleceniem `exec sql.cfg`.
- Plugin odczytuje cvars w `OnConfigsExecuted()`, czyli po wykonaniu `server.cfg`, `amxx.cfg` i konfiguracji mapy. Loguje host, użytkownika, bazę, port oraz informację, czy hasło jest ustawione. Hasło nigdy nie jest wypisywane.
- W logu szukaj wpisu `[COD MOD][SQL] Konfiguracja odczytana:`. Jeśli pola host/user/database są puste, sprawdź ścieżkę i polecenie `exec sql.cfg`.
- Lokalny `sql.cfg` nie może być dodawany do repozytorium.
- Użytkownik bazy powinien mieć dostęp wyłącznie do bazy COD MOD i tylko wymagane uprawnienia.

## UTC
- Przykładowa konfiguracja serwera znajduje się w `mariadb.cnf.example`.
- Ustaw `default-time-zone = '+00:00'` w sekcji `[mysqld]` i zrestartuj MariaDB.
- Zweryfikuj ustawienie: `SELECT @@global.time_zone, @@session.time_zone, NOW(), UTC_TIMESTAMP();`. Oczekiwane wartości `@@global.time_zone` i `@@session.time_zone` to `+00:00`.
- Kolumny z `CURRENT_TIMESTAMP` i `DATETIME` są zależne od strefy sesji/serwera, dlatego ustawienie UTC jest wymagane.

Nie zapisujemy tutaj produkcyjnych haseł, danych RCON, kluczy prywatnych ani sekretów serwera. W przykładach stosujemy wartości zastępcze, a lokalne pliki z sekretami przechowujemy poza repozytorium.
