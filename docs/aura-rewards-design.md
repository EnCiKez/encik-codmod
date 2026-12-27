# Projekt: bonusy AURA przy nagrodach za zabójstwa, headshoty i asysty

Status: projekt techniczny. Bonusy AURA (`aura_kill_pct`, `headshot_aura_pct`, `assist_aura_pct`) nie są wdrożone, dopóki nagrody AURA w grze nie są gotowe i przetestowane.

## Stan obecny (stan kodu w `scripting/cod_storage.sma`)

- `Event_DeathMsg` przyznaje 1 AURA za zabójstwo i 2 AURA za headshot. Te wartości są w kodzie na stałe i nie mają źródła w specyfikacji. Zatwierdzenie kwot jest wymagane.
- Nie ma asyst. CS 1.6 nie podaje asyst w zdarzeniu śmierci.
- `QueueAuraTransaction` buduje `operation_id` jako `cod-<player_id>-<systime>-<licznik>`. Licznik jest w pamięci i resetuje się przy restarcie, więc to nie jest klucz idempotentny. Ponowna wysyłka tego samego zdarzenia po błędzie SQL może naliczyć nagrodę drugi raz.
- Nagroda nie zna klasy gracza, więc bonusy klasowe nie mają gdzie się podpiąć.

**Decyzja do podjęcia (bez zmiany kodu):** kod już dziś przyznaje nagrody 1 i 2 AURA, a te wartości nie są zatwierdzone. Dyrektor nie zatwierdził jeszcze kwot. Do czasu decyzji należy albo wyłączyć naliczanie (np. przełącznikiem domyślnie wyłączonym), albo jawnie zaakceptować te wartości jako tymczasowe. Nie zmieniałem tego w tej turze, bo to zmiana zachowania działającego kodu.

## Wymagania

1. Nagroda za zabójstwo, za headshota i za asystę.
2. Procentowe zwiększenie nagrody wynikające z klasy zabójcy lub asystującego.
3. Brak wielokrotnego naliczenia tej samej nagrody, także po ponowieniu zapytania.
4. Poprawna obsługa śmierci, rozłączenia i ponownego połączenia.

## Propozycja

### Identyfikator zdarzenia (klucz idempotentności)

Każda śmierć dostaje identyfikator z serwera, zanim cokolwiek zostanie wysłane do bazy:

`death_key = <server_start_unix>-<death_seq>`

- `server_start_unix` to czas startu serwera zapisany raz na starcie pluginu.
- `death_seq` to licznik śmierci od tego startu.

Nagrody dla tej śmierci dostają `operation_id`:

- zabójstwo: `kill:<death_key>:<killer_player_id>`
- headshot: ten sam klucz z przyrostkiem `:hs` (jedna nagroda za zabójstwo, a headshot zamiast niej, nie obie)
- asysta: `assist:<death_key>:<assister_player_id>`

Ten sam identyfikator dla tej samej śmierci zawsze daje ten sam `operation_id`, więc ponowienie zapytania jest bezpieczne. Procedura `cod_apply_aura_transaction` już odrzuca duplikat przez unikalny klucz `operation_id`.

Uwaga: `server_start_unix` plus licznik nie jest odporny na restart w tej samej sekundzie. Propozycja: losowy identyfikator startu zapisany w `cod_server_sessions` (migracja 004) albo użycie czasu z milisekundami. Wymaga decyzji technicznej.

### Kwota nagrody

Podstawa nagrody (`base_aura_kill`, `base_aura_headshot`, `base_aura_assist`) do zatwierdzenia przez właściciela. Do tego czasu kod korzysta z wartości obecnych w `cod_storage.sma` i oznacza je jako tymczasowe.

Bonus klasowy:

`reward = base + (base * pct) / 100` (dzielenie całkowite, w dół)

Dla `aura_kill_pct` 8 i bazy 10 nagroda wynosi 10 + 0 = 10 (bo 80/100 = 0). Zaokrąglenie w dół jest celowe, żeby bonus nie zawyżał nagrody. Dla bazy 100 i 8% wynosi 108. Propozycja: zaokrąglać nagrodę klasową w górę, jeśli właściciel woli, żeby mały bonus był widoczny. Do decyzji.

### Asysta

CS 1.6 nie podaje asyst, więc plugin musi śledzić obrażenia:

- W `OnTraceAttack` zapisujemy sumę obrażeń zadanych przez każdego atakującego danej ofierze, od ostatniego odrodzenia ofiary.
- Asystę dostaje każdy gracz, który zadał co najmniej `ASSIST_MIN_DAMAGE` obrażeń, i nie jest zabójcą. Próg do zatwierdzenia.
- Tablica obrażeń jest czyszczona przy odrodzeniu ofiary, przy rozłączeniu atakującego i przy zmianie mapy.

### Śmierć, rozłączenie i ponowne połączenie

- Nagroda za zabójstwo jest naliczana tylko, gdy zabójca jest połączony i ma załadowany profil. Jeśli profil nie jest załadowany, nagroda trafia do kolejki z kluczem zdarzenia i jest naliczana po załadowaniu, a nie tracona.
- Rozłączenie zabójcy po śmierci nie anuluje nagrody, bo klucz jest zapisany po stronie serwera. Naliczenie idzie po identyfikatorze gracza z bazy, nie po slocie.
- Ponowne połączenie tego samego SteamID nie może powtórzyć nagrody, bo klucz jest ten sam.

### Ochrona przed farmieniem

- Zabójstwo tego samego gracza przez tego samego zabójcę liczy się raz na odrodzenie ofiary (licznik par w pamięci, czyszczony przy zmianie mapy).
- Teamkill nie daje nagrody.

## Plan wdrożenia (po zatwierdzeniu)

1. Zatwierdzić kwoty bazowe i próg asysty.
2. Dodać migrację 004 dla sesji serwera, jeśli wybrane zostanie rozwiązanie z tabelą.
3. Wydzielić logikę nagród do `cod_logic.inc` (czyste funkcje: `COD_ClassRewardAura`, `COD_AssistEligible`, `COD_BuildRewardKey`) i napisać testy w `tests/logic`.
4. Podłączyć nagrody do `Event_DeathMsg` i tablicy asyst.
5. Testy migracji i procedury na MariaDB w CI; testy kolejki i idempotentności w logice.
6. Test runtime na serwerze CS 1.6: zabójstwo, headshot, asysta, rozłączenie zabójcy, ponowne połączenie, zmiana mapy.

## Czego nie wolno robić

- Nie zwiększać limitu salda ponad `2 147 483 647` bez osobnego projektu (patrz `docs/decisions-pending.md`).
- Nie wdrażać bonusów AURA jako działających przed testem runtime nagród.

## Decyzja dyrektora: tymczasowe wyłączenie nagród za zabójstwa i headshoty

- Cvar `cod_aura_kill_rewards` (`cod_storage.sma`) ma domyślnie wartość `0`: automatyczne przyznawanie AURY za zabójstwa i headshoty jest wyłączone.
- Wartość `1` przywraca dotychczasowe nagrody tymczasowe (`COD_TEMP_AURA_KILL` = 1, `COD_TEMP_AURA_HEADSHOT` = 2). Nie są one zatwierdzone jako wartości docelowe.
- Przełącznik działa tylko na ścieżkę zdarzeń śmierci. Ręczne operacje AURA przez `cod_storage_add_aura` i transakcje przez `cod_apply_aura_transaction` nie są blokowane.
- Nie wdrożono bonusów AURA, asyst ani perków. Mechanizm nagród nie został usunięty.
- Test `COD_AuraRewardForDeath` (tests/logic) sprawdza brak nagrody przy wyłączonym przełączniku oraz poprawne wartości przy włączonym.
- Trwałego, idempotentnego `operation_id` jeszcze nie ma. Obecny format `cod-<player_id>-<systime>-<licznik>` nie jest odporny na restart serwera. Szczegóły: docs/storage-audit.md.
