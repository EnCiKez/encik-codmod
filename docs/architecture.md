# Architektura techniczna

## Docelowe technologie
- Serwer dedykowany Counter-Strike 1.6.
- AMX Mod X jako środowisko pluginów.
- Pawn jako język źródłowy, kompilowany do plików AMXX.
- Kod obecnego rdzenia korzysta z callbacku client_disconnected, dlatego wymagane środowisko to AMX Mod X 1.9 lub nowsze. Wersja 1.8.3-dev również udostępnia ten callback, ale nie jest stabilną wersją docelową. AMXX 1.8.2 nie obsługuje client_disconnected. Jeśli projekt ma wspierać 1.8.2, trzeba zastosować zgodny callback client_disconnect i sprawdzić zachowanie na tej wersji.
- Zgodność z ReHLDS i ReGameDLL zostanie sprawdzona przed wdrożeniem.
- Wybrany silnik trwałej bazy danych: MySQL/MariaDB, z MariaDB 10.11 LTS lub nowszą jako pierwszym środowiskiem docelowym.
- AMX Mod X SQLx używa stosu klienckiego, którego zgodność z domyślnym uwierzytelnianiem MySQL 8 `caching_sha2_password` nie jest jeszcze potwierdzona. Nie wdrażamy MySQL 8 bez testu połączenia na docelowym binarium i właściwego pluginu uwierzytelniania konta.
- Połączenie pluginów AMX Mod X z bazą opieramy na module SQLx.
- `cod_storage.sma` wykonuje asynchroniczny test `SELECT 1`; pełny cykl profilu i wywołanie transakcji z Pawn pozostają kolejnym krokiem implementacji.\n- Migracja `002_aura_transactions.sql` dodaje dziennik operacji AURA z unikalnym `operation_id` oraz procedurę `cod_apply_aura_transaction`. Procedura rezerwuje identyfikator operacji, blokuje wiersz portfela, sprawdza zakres salda i zapisuje zmianę w jednej transakcji InnoDB. Powtórzenie identycznego `operation_id` zwraca poprzedni wynik bez ponownego naliczenia.
- Dane dostępowe są przekazywane przez lokalne cvars `cod_sql_*`; hasło ma flagę `FCVAR_PROTECTED` i nie trafia do repozytorium.
- Plugin odczytuje konfigurację w `OnConfigsExecuted()`, po wykonaniu plików konfiguracyjnych serwera i mapy. Loguje niesekretne wartości diagnostyczne przed próbą połączenia.
- Port jest przekazywany w pierwszym argumencie SQLx jako `host:port`, zgodnie z API modułu; osobny argument portu nie istnieje.
- Zestaw znaków połączenia jest ustawiany na `utf8mb4`.
- Serwer bazy musi mieć strefę czasową UTC: `default-time-zone = '+00:00'`. Zapytanie kontrolne: `SELECT @@global.time_zone, @@session.time_zone, NOW(), UTC_TIMESTAMP();`.
- Szczegóły puli połączeń, ponawiania połączeń i kolejkowania zapisów wymagają implementacji przed uruchomieniem systemu profili.

## Podział na pluginy
1. cod_core: cykl życia pluginów i graczy, wspólne funkcje oraz walidacja.
2. cod_storage: baza danych, migracje schematu i transakcje.
3. cod_player: profil, EXP, poziomy, statystyki i rankingi.
4. cod_classes: wybór klas i zdolności.
5. cod_economy: AURA, sklep, ekwipunek i zakupy.
6. cod_perks: definicje perków, zestawy i efekty.
7. cod_guilds: gildie, bank, ulepszenia i AURA WAR.
8. cod_events: boss, misje, nagrody dzienne i Lucky Wheel.
9. cod_vip: uprawnienia i korzyści VIP.
10. cod_admin: uprawnienia, narzędzia i dziennik działań.
11. cod_ui: menu, HUD i komunikaty.

To planowany podział, a nie informacja, że wszystkie pluginy już istnieją. Prace zaczynamy od najmniejszego działającego rdzenia.

## Zasady techniczne
- Do trwałej identyfikacji używamy stabilnego identyfikatora, np. SteamID. Numer slotu nie może być identyfikatorem w bazie.
- Przed wykonaniem opóźnionego zadania ponownie sprawdzamy połączenie i tożsamość sesji gracza.
- Nie wykonujemy blokujących operacji bazodanowych w krytycznych zdarzeniach rozgrywki.
- Stosujemy bezpieczne przekazywanie parametrów SQL i wersjonowanie schematu.
- Pliki migracji SQL przechowujemy w katalogu data/migrations/. Nie umieszczamy migracji bezpośrednio w data/, ponieważ reguła ignorowania plików SQL w katalogu głównym data/ jest celowa dla lokalnych danych uruchomieniowych.
- Zakupy, transfery perków, stawki gildii i odbiór nagród muszą korzystać z transakcji MySQL.
- Schemat bazy musi być wersjonowany migracjami w `data/migrations/`.
- Obsługa nagród musi być odporna na wielokrotne wywołanie.
- Znaczniki czasu zapisujemy w UTC. Wymaga to ustawienia strefy czasowej serwera bazy i potwierdzenia jej zapytaniem kontrolnym.
- Konfigurację oddzielamy od kodu.
- Nie zapisujemy w repozytorium działających baz, haseł ani sekretów serwera.
- Serwer jest źródłem prawdy dla obrażeń, zabójstw, sald i własności przedmiotów.
- Każdy podsystem otrzymuje logowanie diagnostyczne i testy.

## Liczby i zakresy
- Pawn w AMX Mod X używa 32-bitowej komórki ze znakiem. Maksymalna dodatnia wartość pojedynczej komórki to 2 147 483 647.
- Nie wolno bez analizy przechowywać całkowitego EXP jako zwykłej 32-bitowej sumy. Przy 67 000 poziomach średnio około 32 000 EXP na poziom niemal wyczerpuje cały dodatni zakres komórki. Rzeczywista krzywa może łatwo go przekroczyć.
- Przed implementacją rozwoju postaci trzeba wybrać bezpieczny model: np. EXP bieżącego poziomu plus osobny poziom, reprezentację wieloczęściową albo przechowywanie dużych sum w SQL BIGINT z bezpieczną konwersją. Nie zakładać, że typ BIGINT w bazie automatycznie rozwiązuje ograniczenia Pawn.
- Każde mnożenie, dodawanie nagród i obliczanie progów musi być sprawdzone pod kątem przepełnienia.
- Standardowy wskaźnik zdrowia CS 1.6 nie jest wystarczającym interfejsem dla wartości HP powyżej 255. Dla dużych pul HP projekt musi mieć własny licznik HUD, a logika HP musi być testowana niezależnie od prezentacji.

## Pierwszy etap
Minimalny rdzeń powinien ładować się na czystym serwerze testowym, zgłaszać nazwę i wersję, bezpiecznie obsługiwać wejście i wyjście gracza oraz zapisywać diagnostykę. Na tym etapie nie przyznaje nagród ani EXP. Dopiero po testach dodamy profile i mechanikę TDM.

## Kompilacja
Przed kompilacją zapisujemy dokładne wersje AMX Mod X, kompilatora, ReHLDS i ReGameDLL. Każdy plugin kompilujemy z właściwym zestawem plików include. Na serwer wdrażamy skompilowany plik AMXX, nie sam kod Pawn.
