# Migracje bazy danych

Wersjonowane migracje SQL przechowujemy wyłącznie w tym katalogu. Nie umieszczaj plików migracji bezpośrednio w `data/`, ponieważ reguła .gitignore celowo ignoruje pliki SQL w głównym katalogu danych.

## Migracja 001: initial schema
Tworzy:
- `cod_players` - profil gracza po SteamID;
- `cod_player_wallets` - saldo AURA i waluty premium;
- `cod_player_stats` - podstawowe liczniki;
- `cod_schema_migrations` - rejestr schematu.

## Migracja 002: AURA transactions
Tworzy:
- `cod_aura_transactions` - dziennik zmian salda z unikalnym `operation_id`;
- procedurę `cod_apply_aura_transaction` - atomowe naliczanie i wydawanie AURA z blokadą wiersza portfela, kontrolą salda i obsługą ponowienia operacji.

Dla MVP saldo AURA jest ograniczone do 2 147 483 647, ponieważ obecna reprezentacja w Pawn korzysta z signed 32-bit cell. Nie zwiększaj limitu, dopóki nie zostanie wdrożona i przetestowana bezpieczna reprezentacja 64-bitowa.

## Silnik i testy
Docelowy wybór to MySQL. GitHub Actions sprawdza migracje i transakcje na MariaDB 10.11 jako teście zgodności. Nie traktujemy tego jako zmiany wyboru silnika produkcyjnego.

Migracje uruchamiaj w kolejności 001, 002. Przed zastosowaniem na istniejącej bazie wykonaj kopię zapasową. Na tym etapie migracje są wykonywane ręcznie, a nie automatycznie przez plugin.
