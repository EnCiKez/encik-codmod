# Plan realizacji projektu

Plan określa kolejność prac. Każdy etap kończy się przeglądem kodu i testami przed rozpoczęciem następnego.

## Etap 0: Fundament repozytorium
- Polska dokumentacja i zatwierdzona specyfikacja.
- Podstawowy plugin cod_core.
- Zasady bezpieczeństwa i ignorowanie plików poufnych.
- Potwierdzenie docelowej wersji AMX Mod X. Obecny kod wymaga AMXX 1.9 lub nowszego z uwagi na client_disconnected.
- Przygotowanie środowiska kompilacji i testów.

## Etap 1: Rdzeń serwera
- Wspólne funkcje i stałe.
- Bezpieczna obsługa połączenia, wejścia do gry i rozłączenia.
- Rejestrowanie błędów i informacji diagnostycznych.
- Test ładowania i wyłączania pluginu na docelowej wersji AMXX.

## Decyzje wymagane przed etapami 2–3
Decyzje już zatwierdzone:
- Baza danych: MySQL.
- Aktywne perki: 2 miejsca dla zwykłego gracza i 3 miejsca dla VIP-a.

Przed implementacją progresji nadal wymagają decyzji lub akceptacji:
1. Model EXP i krzywa do poziomu 67 000, wraz z bezpiecznym przechowywaniem wartości bez przepełnień 32-bitowego Pawn.
2. Propozycja limitów i przeliczników statystyk z `docs/statistics-proposal.md`.

Nie traktować propozycji statystyk jako zatwierdzonej konfiguracji, dopóki właściciel jej nie zaakceptuje.

## Etap 2: Dane graczy
- Plugin cod_storage z asynchronicznym testem połączenia MySQL przez SQLx.
- Konfiguracja połączenia przez lokalne cvars, bez sekretów w repozytorium.
- Pierwsza migracja profili, portfeli AURA/waluty premium i statystyk podstawowych.
- Schemat danych i kolejne wersjonowane migracje w katalogu data/migrations/.
- Stabilna identyfikacja SteamID.
- Profil, zapis i odczyt danych oraz obsługa ponownego połączenia.
- Testy trwałości i odzyskiwania po restarcie.

## Etap 3: Rozgrywka podstawowa
- Team Deathmatch i automatyczne odradzanie.
- Wynik drużynowy i głosowanie na mapę.
- EXP, poziomy, punkty statystyk i profile po zatwierdzeniu modelu danych i progresji.
- Testy limitów oraz ochrony przed wielokrotnym przyznaniem nagród.

## Etap 4: Klasy i walka
- System wyboru klas.
- Double Jump i Triple Jump VIP.
- Zdolności klas, HP i obrażenia po zatwierdzeniu wartości.
- Własny licznik HUD dla dużych wartości HP, niezależny od standardowego wskaźnika zdrowia CS 1.6.
- Perki i ich efekty z limitem 2 aktywnych miejsc dla zwykłego gracza oraz 3 dla VIP-a.

## Etap 5: Ekonomia
- Księga AURY i historia transakcji.
- Sklep, ekwipunek, żetony i Lucky Wheel.
- Rynek perków i handel.
- Testy transakcji, blokad i ochrony przed duplikacją.

## Etap 6: Społeczność
- Gildie, role, bank i ulepszenia.
- AURA WAR z trwałym postępem i automatyczną wypłatą.
- Misje, nagrody dzienne, rankingi i komunikaty.

## Etap 7: VIP, wydarzenia i administracja
- VIP i klasy premium.
- PLAYER BOSS oraz losowane zdolności.
- Narzędzia właściciela, uprawnienia i dziennik działań.
- Awaryjne blokady ekonomii.

## Etap 8: Testy i wdrożenie
- Testy obciążeniowe i testy exploitów.
- Kopia zapasowa oraz procedura odtworzenia.
- Test na odizolowanym serwerze.
- Dopiero po akceptacji: wdrożenie na serwerze publicznym.

## Zasada blokująca
Nie przechodzimy do kolejnego etapu, jeśli poprzedni nie ma działającego kodu, przeglądu i potwierdzonych testów. Wartości, których właściciel nie zatwierdził, nie mogą być arbitralnie dopisywane przez programistę.
