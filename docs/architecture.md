# Architektura techniczna

## Docelowe technologie
- Serwer dedykowany Counter-Strike 1.6.
- AMX Mod X jako środowisko pluginów.
- Pawn jako język źródłowy, kompilowany do plików AMXX.
- Zgodność z ReHLDS i ReGameDLL zostanie sprawdzona przed wdrożeniem.
- Planowany jest trwały zapis SQL dla danych graczy, ekonomii, gildii i wydarzeń. Silnik bazy oraz sposób połączenia wymagają decyzji przed implementacją.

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
- Zakupy, transfery perków, stawki gildii i odbiór nagród muszą korzystać z transakcji.
- Obsługa nagród musi być odporna na wielokrotne wywołanie.
- Znaczniki czasu zapisujemy w UTC.
- Konfigurację oddzielamy od kodu.
- Nie zapisujemy w repozytorium działających baz, haseł ani sekretów serwera.
- Serwer jest źródłem prawdy dla obrażeń, zabójstw, sald i własności przedmiotów.
- Każdy podsystem otrzymuje logowanie diagnostyczne i testy.

## Pierwszy etap
Minimalny rdzeń powinien ładować się na czystym serwerze testowym, zgłaszać nazwę i wersję, bezpiecznie obsługiwać wejście i wyjście gracza oraz zapisywać diagnostykę. Na tym etapie nie przyznaje nagród ani EXP. Dopiero po testach dodamy profile i mechanikę TDM.

## Kompilacja
Przed kompilacją zapisujemy dokładne wersje AMX Mod X, kompilatora, ReHLDS i ReGameDLL. Każdy plugin kompilujemy z właściwym zestawem plików include. Na serwer wdrażamy skompilowany plik AMXX, nie sam kod Pawn.