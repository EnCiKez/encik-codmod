# Plan testów

Każdy podsystem musi przejść powtarzalne testy, zanim zostanie włączony na serwerze produkcyjnym.

## Testy magazynu danych
- Test na MariaDB 10.11 LTS lub nowszej z InnoDB i zestawem znaków utf8mb4.
- Sprawdzenie logów pierwszego startu: cvars z sql.cfg muszą być odczytane w OnConfigsExecuted przed wysłaniem SELECT 1.
- Potwierdzenie, że log diagnostyczny pokazuje host, użytkownika, bazę i port, ale nigdy hasło.
- Test błędnego hasła, niedostępnego hosta, nieprawidłowego portu i nieistniejącej bazy.
- Test MySQL 8 osobno, z domyślnym caching_sha2_password i ewentualnie kompatybilnym pluginem uwierzytelniania. Nie zakładać zgodności bez testu.
- Weryfikacja UTC: @@global.time_zone i @@session.time_zone mają zwracać +00:00; porównać NOW() z UTC_TIMESTAMP().
- Weryfikacja migracji 001: tabele, klucze obce, indeks SteamID i ponowne uruchomienie migracji.
- Identyfikator w cod_schema_migrations musi być zgodny z nazwą pliku: 001_initial_schema.
- Ponowne zastosowanie migracji ma nie tworzyć drugiego wpisu dla tego samego schematu.
- Zmiana mapy nie może zwalniać uchwytu SQLx używanego przez zapytanie ani inicjalizować drugiego połączenia.\n- Migracja 002 tworzy `cod_aura_transactions` i procedurę `cod_apply_aura_transaction`.\n- Procedura AURA: wpłata, wypłata, ponowienie tego samego `operation_id`, brak środków, nieistniejący portfel i kontrola niezmienności salda po błędzie.\n- Ponowne zastosowanie migracji 002 nie może tworzyć duplikatów ani pozostawić uszkodzonej procedury.\n- Testy migracji i procedury są uruchamiane automatycznie na MariaDB 10.11 w GitHub Actions.

## Pozostałe obszary testów
- Ładowanie i wyłączanie pluginu oraz bezpieczna obsługa rozłączenia.
- Identyfikacja gracza i ponowne łączenie.
- Utworzenie profilu tylko raz dla danego SteamID.
- EXP, limit poziomu i jednorazowe użycie /freelvl po zatwierdzeniu modelu EXP.
- Limity statystyk dopiero po akceptacji propozycji.
- Aktywne miejsca na perki: 2 zwykły gracz, 3 VIP.
- Atomowość zakupów za AURĘ i obsługa braku środków.
- Własność perków, blokada wielokrotnego wystawienia i transfer na rynku.
- Blokowanie stawek gildii, trwałość postępu AURA WAR i pojedyncza wypłata.
- Przypisywanie obrażeń bossowi i ochrona przed podwójną nagrodą.
- Zapis wyniku Lucky Wheel i zużycie dokładnie jednego żetonu na losowanie.
- Uprawnienia VIP i wyposażenie po odrodzeniu.
- Kontrola uprawnień właściciela i zapis działań w dzienniku.

## Etap A: klasy, Double Jump, HP, obrażenia, prędkość

### Uruchamiane automatycznie
- `python3 tests/check_class_bonuses.py` sprawdza, czy tabele bonusów w `cod_classes.sma` zgadzają się z `configs/classes.json`, a każdy bonus jest jawnie oznaczony jako wdrożony albo niewdrożony.
- `tests/logic/test_cod_logic.sma` jest kompilowany `-d2` (asercje są usuwane przy niższym poziomie) i **wykonywany** w jobie `logic-tests` w CI przez `tests/run_logic_tests.sh`. Runtime AMX jest budowany z przypiętego commita compuphase/Pawn (`db97293`), a wykonawca to `tests/runner/cod_test_runner.c`. Test kończy się kodem 1 przy pierwszej niespełnionej asercji. Test HP, obrażeń (w tym headshot i AWP), prędkości bez kumulacji, rozróżnienia pocisków, wykluczenia noża z headshota i Double/Triple Jump.
- Przed wykonaniem skrypt sprawdza `tests/check_assertion_count.py`: sentinel `assert g_iPassed == N` musi zgadzać się z liczbą wywołań `Check()`.
- Uruchomienie lokalne: `PAWNCC=/ścieżka/pawncc PAWN_SRC=/ścieżka/Pawn ./tests/run_logic_tests.sh`.
- Kontrola spójności JSON z kodem i fundamentu klas: `python3 tests/check_class_bonuses.py` (uruchamiana w jobie `compile`).
- Kompilacja pluginów AMXX (`scripting/`) i testów kompilatorem AMX Mod X 1.10 odbywa się w jobie `compile`.
- Testy migracji SQL na MariaDB 10.11 działają w jobie `test-database`.

### Uruchamiane ręcznie (wymagany serwer testowy)
Testy logiki wykonują się już automatycznie w CI (patrz wyżej). Testy runtime poniżej wymagają serwera CS 1.6 i nie są uruchamiane w CI.

### Scenariusz na serwerze testowym (`tests/runtime/cod_selftest.sma`)
1. Załaduj `cod_core.amxx` przed `cod_classes.amxx` (zależność natywów).
2. Wejdź na serwer jako administrator z uprawnieniem RCON i wpisz `cod_selftest`.
3. W logu AMXX szukaj linii `[COD TEST]`. Każdy test ma wynik PASS albo FAIL.
4. Ręcznie sprawdź Double Jump: w powietrzu jeden dodatkowy skok, przytrzymanie spacji nie daje wielu skoków, po dotknięciu ziemi licznik się zeruje.
5. Ręcznie sprawdź obrażenia: klasa z `damage_pct` zadaje więcej obrażeń niż bez bonusu w tym samym strzale.

Wyniki zapisuj z wersją AMX Mod X, ReHLDS, ReGameDLL i datą testu. Test nie jest zaliczony, dopóki nie został uruchomiony na serwerze.

Przy każdym teście zapisujemy środowisko oraz dokładne wersje zależności. Nie oznaczamy testu jako zaliczonego, dopóki faktycznie nie zostanie uruchomiony.

## Kategorie testów i ich ograniczenia

- Runner Pawn (`tests/logic`, uruchamiany w jobie `logic-tests`): czysta logika, 62 asercje, sprawdzane przez `check_assertion_count.py`. Literały tekstowe nie są używane w testach tożsamości, bo pawncc i amxxpc pakują je inaczej.
- Testy kompilacji (job `compile`): kompilacja `scripting/` i testów AMXX 1.10. Lokalnie amxxpc jest 32-bitowy, więc kompilacja odbywa się wyłącznie w CI.
- Testy SQL (job `test-database`): migracje i procedura `cod_apply_aura_transaction`. Nie obejmują natywów `cod_storage`.
- Testy wymagające serwera CS 1.6 (ReGameDLL/AMXX): nie zostały uruchomione. Wymagają dostępu do serwera.

## Pliki testów logiki (tests/logic)

- `test_cod_logic.sma`: HP, obrażenia, prędkość, Double Jump, przełącznik AURA, tożsamość (wersja podstawowa).
- `test_identity.sma`: pełny format SteamID wg ReHLDS: akceptowane i odrzucane wartości, porównanie authid (patrz `docs/identity-audit.md`).
- `test_callbacks.sma`: sesja callbacków (`COD_SessionIsCurrent`, `COD_NextSession`) i decyzja kolejki zdarzeń (`COD_EventAction`), patrz `docs/storage-audit.md` i `docs/event-queue-design.md`.

Łańcuchy w testach są budowane znak po znaku. Literały tekstowe i inicjalizatory tablic są pakowane inaczej przez pawncc, więc nie są używane jako dane wejściowe.

Testy callbacków SQL i zdarzeń w pluginie (`GetSessionSlot`, natywy) nie są testami jednostkowymi. Wymagają serwera i bazy.
