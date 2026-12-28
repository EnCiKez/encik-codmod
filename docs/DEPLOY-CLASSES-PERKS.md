# Pakiet klas i perków - stan wdrożenia

## Zawartość przygotowana w repozytorium

- `configs/classes.json`: 16 klas startowych i premium GOAT.
- `configs/perks.json`: 60 unikalnych perków z identyfikatorami, kategoriami, opisami, rzadkością i parametrami.
- `data/migrations/003_classes_perks_inventory.sql`: tabele loadoutu, ekwipunku, historii handlu i rynku.
- `docs/classes-and-perks.md`: zasady i opis katalogu.

## Kolejność migracji

Na docelowej bazie MariaDB/MySQL migracje wykonuje się w kolejności:
1. `data/migrations/001_initial_schema.sql`
2. `data/migrations/002_aura_transactions.sql`
3. `data/migrations/003_classes_perks_inventory.sql`

Przed migracjami wykonaj kopię zapasową bazy. Nie uruchamiaj migracji na produkcyjnej bazie bez sprawdzenia jej aktualnego stanu i tabel `cod_schema_migrations`.

## Runtime walki 1/X

W `cod_combat.sma` działa jedyny wspólny `Ham_TraceAttack` dla pociskowych bonusów klas, headshotów i szans perków/klas. `cod_classes.sma` nie rejestruje już własnego hooka `Ham_TraceAttack`, dzięki czemu obrażenia pociskowe nie są modyfikowane przez dwa niezależne pluginy. Aktualne efekty klas: SIGMA MALE AWP 1/15, SIX SEVEN M4A1 1/20. Testowe perki: VETERAN INSTINCT M4A1 1/14 i AWP EXECUTION AWP 1/10. Przy jednym trafieniu wykonywany jest jeden rzut. Jeśli klasa i perk mają efekt na tę samą broń, stosowana jest lepsza pojedyncza szansa (mniejszy mianownik), bez dodawania dwóch rzutów. Efekt zadaje śmiertelne obrażenia przez standardową ścieżkę trafienia, z uwzględnieniem zapasu na pancerz i wysokie HP.

Kolejność pluginów: `cod_core.amxx`, `cod_storage.amxx`, `cod_classes.amxx`, `cod_perks.amxx`, `cod_combat.amxx`. `cod_combat.amxx` musi być po klasach i perkach, ponieważ korzysta z ich natywów.

**Ograniczenie:** menu perków jest na razie testowym wyborem dwóch slotów w pamięci. Nie zapisuje ekwipunku do SQL i nie jest jeszcze połączone z dropem, sklepem ani skrzynkami.

## Ważne: status runtime AMXX

Repozytorium zawiera na ten moment fundament `cod_core.sma` i test połączenia SQLx w `cod_storage.sma`. Nie zawiera jeszcze kompletnego pluginu Pawn, który:
- wyświetla menu klas i perków,
- aktywuje klasę przy odrodzeniu,
- stosuje 60 efektów perków,
- obsługuje drop, sklep, skrzynki i reroll,
- obsługuje handel oraz rynek,
- synchronizuje VIP-owe 3 sloty z uprawnieniami,
- zapisuje i odczytuje loadout przez SQLx.

Dlatego obecny pakiet to gotowy katalog danych i schemat bazy, ale jeszcze nie gotowy do aktywacji na serwerze gry. Nie kopiuj plików JSON do `plugins/` i nie oczekuj, że same uruchomią mechaniki.

## Bramka przed wdrożeniem

Pakiet można uznać za gotowy do serwera dopiero po:
1. napisaniu pluginu runtime Pawn,
2. kompilacji na docelowej wersji AMX Mod X,
3. testach na kopii serwera: wybór klasy, respawn, sloty 2/3, drop, duplikaty, handel, reroll, zapis po restarcie,
4. sprawdzeniu logów SQLx i logów AMXX,
5. wykonaniu backupu i dopiero potem wdrożeniu produkcyjnym.

Wartości efektów z JSON są pierwszym balansem testowym. Wymagają testów TDM przed otwarciem serwera dla graczy.
