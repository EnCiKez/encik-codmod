# Decyzje techniczne i punkty wymagające zatwierdzenia

## Wymagania przed etapami 2–3
Poniższe decyzje blokują implementację trwałej bazy danych i systemu progresji:
1. Wybór silnika bazy danych i sposobu połączenia z AMX Mod X.
2. Krzywa EXP do poziomu 67 000 oraz sposób przechowywania dużych wartości.
3. Limity statystyk i zasady ich naliczania.
4. Liczba aktywnych miejsc na perki dla zwykłego gracza i VIP-a.

## Ograniczenia Pawn i EXP
Pawn w AMX Mod X używa 32-bitowych komórek ze znakiem, których maksymalna dodatnia wartość wynosi 2 147 483 647. Przy 67 000 poziomach średnia około 32 000 EXP na poziom daje już sumę bliską temu limitowi. Krzywa z wyższą średnią może spowodować przepełnienie.
Nie implementować sumy całkowitego EXP jako zwykłej 32-bitowej liczby bez obliczeń i testów. Trzeba wybrać model bezpieczny dla Pawn i bazy danych, np. bieżący EXP poziomu, reprezentację wieloczęściową albo BIGINT w SQL z bezpieczną obsługą po stronie pluginu. Sam typ BIGINT w bazie nie usuwa ograniczenia komórki Pawn.

## Duże wartości HP
Standardowy wskaźnik zdrowia CS 1.6 może nie pokazywać poprawnie wartości powyżej 255. Dla dużych pul HP wymagany jest własny licznik HUD. Logika zdrowia i interfejs wyświetlania muszą być testowane osobno.

## Wersja AMX Mod X
Obecny plik cod_core.sma używa callbacku client_disconnected, dostępnego w AMX Mod X 1.9 oraz 1.8.3-dev. AMXX 1.8.2 go nie obsługuje. Docelową wersję środowiska trzeba potwierdzić przed kompilacją. W przypadku wsparcia 1.8.2 należy zmienić callback na kompatybilny client_disconnect i przeprowadzić testy.

## Migracje SQL
Pliki migracji muszą znajdować się w data/migrations/. Nie umieszczać migracji bezpośrednio w data/, ponieważ .gitignore celowo ignoruje pliki SQL w głównym katalogu data/ jako potencjalne dane uruchomieniowe.
