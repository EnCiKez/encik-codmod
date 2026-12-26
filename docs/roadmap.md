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
Nie rozpoczynamy implementacji trwałych danych i progresji, dopóki właściciel nie zatwierdzi:
1. Silnika bazy danych i sposobu połączenia z AMX Mod X.
2. Modelu EXP, krzywej do poziomu 67 000 i bezpiecznego przechowywania wartości bez przepełnień 32-bitowego Pawn.
3. Limitów statystyk oraz zasad ich naliczania.
4. Liczby aktywnych miejsc na perki dla zwykłego gracza i VIP-a.

## Etap 2: Dane graczy
- Wybór silnika bazy danych.
- Schemat danych i wersjonowane migracje w katalogu data/migrations/.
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
- Perki i ich efekty po ustaleniu liczby aktywnych miejsc.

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
