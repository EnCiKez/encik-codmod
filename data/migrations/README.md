# Migracje bazy danych

W tym katalogu przechowujemy wersjonowane pliki migracji SQL, np. `001_initial_schema.sql`, `002_player_profiles.sql`.

Migracje są częścią kodu projektu i muszą być śledzone przez Git. Nie umieszczaj plików migracji bezpośrednio w katalogu `data/`, ponieważ reguła `.gitignore` dla `data/*.sql` ignoruje pliki SQL na tym poziomie. Reguła nie obejmuje plików w podkatalogu `data/migrations/`.

Każda migracja powinna mieć unikalny, rosnący numer, opis, bezpieczną możliwość sprawdzenia wersji schematu i test na kopii danych. Nie umieszczaj tu danych produkcyjnych ani sekretów.