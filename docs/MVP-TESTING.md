# Instrukcja testowa MVP

## Zakres
Ten build jest wczesnym MVP do testów technicznych. Zawiera:
- `cod_core.amxx` - logowanie zdarzen wejscia/wyjscia.
- `cod_storage.amxx` - asynchroniczny profil SteamID, portfel AURA, natywy i nagrody AURA za kill/headshot.
- `cod_classes.amxx` - trzy klasy testowe.
- `cod_perks.amxx` - jeden perk testowy.

Nie zawiera jeszcze EXP, zapisu wybranej klasy/perka, double jump, gildii, VIP ani pełnego trybu TDM.

## Wymagania
- Counter-Strike 1.6 na ReHLDS + ReGameDLL.
- AMX Mod X 1.10.0-git5491.
- Moduły AMXX: `sqlx`, `fun`.
- MySQL jako baza docelowa. CI sprawdza migracje na MariaDB 10.11.

## Instalacja bazy
Wykonaj migracje w podanej kolejności na pustej bazie projektu:

```bash
mysql -u COD_USER -p COD_DATABASE < data/migrations/001_initial_schema.sql
mysql -u COD_USER -p COD_DATABASE < data/migrations/002_aura_transactions.sql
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

Hasła nie umieszczaj w repozytorium. Upewnij się, że `server.cfg` wykonuje `exec addons/amxmodx/configs/sql.cfg` przed inicjalizacją pluginu.

## Pluginy
Włącz moduły w `configs/modules.ini`:
- `sqlx`
- `fun`

W `configs/plugins.ini` dodaj w tej kolejności:

```ini
cod_core.amxx
cod_storage.amxx
cod_classes.amxx
cod_perks.amxx
```

## Komendy w grze
- `/class` - wybór jednej z trzech klas testowych; efekt aktywuje się po respawnie.
- `/perk` - włączenie/wyłączenie Meme Armor; +20 HP od następnego respawnu.

Wybrana klasa i perk są na razie przechowywane w pamięci pluginu. Restart serwera lub ponowne wejście resetuje wybór.

## Natywy storage
Plik `scripting/include/cod_storage.inc` deklaruje:
- `cod_storage_is_loaded(id)`
- `cod_storage_get_aura(id)`
- `cod_storage_add_aura(id, amount, reason[])`

`cod_storage_add_aura` działa asynchronicznie i wymaga wykonanej migracji 002.

## Test odbiorczy
1. Sprawdź `amxx plugins` i `amxx modules`.
2. Wejdź na serwer kontem Steam i sprawdź log `[COD MOD][SQL] Profil zaladowany`.
3. Sprawdź, czy gracz ma jeden rekord w `cod_players` i jeden w `cod_player_wallets`.
4. Wyjdź i wejdź ponownie. Profil musi zostać odczytany, bez duplikowania rekordów.
5. Użyj `/class`, wybierz każdą klasę i sprawdź HP po respawnie.
6. Użyj `/perk`, włącz Meme Armor i sprawdź dodatkowe 20 HP po respawnie.
7. Zabij przeciwnika i sprawdź +1 AURA; headshot powinien dać +2 AURA.
8. Zweryfikuj logi serwera pod kątem błędów SQLx i AMXX.

## Ważne ograniczenia
- AURA ma limit MVP 2 147 483 647, żeby wynik mieścił się w signed 32-bit Pawn.
- EXP nie jest jeszcze implementowany. Model EXP i poziom 67 000 wymagają osobnej decyzji.
- To build testowy, nie produkcyjny. Przed uruchomieniem na głównym serwerze wymagany jest test na kopii.
