# Migracje bazy danych

W tym katalogu przechowujemy wersjonowane pliki migracji SQL, np. 001_initial_schema.sql, 002_player_profiles.sql.

Migracje są częścią kodu projektu i muszą być śledzone przez Git. Nie umieszczaj plików migracji bezpośrednio w katalogu data/, ponieważ reguła .gitignore dla data/*.sql ignoruje pliki SQL na tym poziomie. Reguła nie obejmuje plików w podkatalogu data/migrations/.

## Migracja 001
Plik 001_initial_schema.sql tworzy:
- cod_players - stabilny profil gracza oparty na SteamID, nick i czasy aktywności;
- cod_player_wallets - saldo AURA i waluty premium;
- cod_player_stats - podstawowe liczniki zabójstw, śmierci, headshotów i pokonanych bossów;
- cod_schema_migrations - rejestr zastosowanych wersji schematu.

Migracja celowo nie definiuje pól EXP, poziomu ani przydzielonych punktów statystyk. Model EXP i system statystyk nadal wymagają decyzji właściciela.

Na obecnym etapie migrację należy zastosować ręcznie na utworzonej bazie MySQL przed uruchomieniem modułu storage. Automatyczny mechanizm wykonywania migracji zostanie dodany później.

Każda migracja powinna mieć unikalny, rosnący numer, opis, bezpieczną możliwość sprawdzenia wersji schematu i test na kopii danych. Nie umieszczaj tu danych produkcyjnych ani sekretów.