# COD MOD by EnCiK

Autorska modyfikacja Counter-Strike 1.6 tworzona w AMX Mod X i Pawn.

## Stan projektu
- Etap: fundamenty bazy danych; migracja 002 i testy transakcji AURA w przygotowaniu do weryfikacji CI
- Wymagane środowisko dla obecnego rdzenia: AMX Mod X 1.10.0-git5491 (wersja kompilatora używana przez CI)
- Gra: Counter-Strike 1.6
- Główny tryb: Team Deathmatch (CT kontra TT)
- Maksymalny poziom: 67 000
- Główna waluta: AURA
- Baza danych: MySQL 8 (wybór docelowy); MariaDB 10.11 jest używana w CI jako test zgodności, nie jako drugi wybór produkcyjny
- Aktywne perki: 2 zwykły gracz / 3 VIP
- Model EXP: do decyzji

Repozytorium jest głównym źródłem kodu, konfiguracji, testów i dokumentacji. Mechaniki oznaczone jako nierozstrzygnięte nie mogą być wdrażane na podstawie wymyślonych wartości.

## Planowane systemy
- Team Deathmatch, automatyczne odradzanie i głosowanie na mapę
- 16 klas startowych, rozwój postaci, EXP i statystyki
- Ekonomia AURA, sklep, perki i Lucky Wheel
- VIP oraz klasy premium
- Gildie, ulepszenia gildii i trwałe wojny AURA WAR
- Bossy, misje i nagrody dzienne
- Profile, rankingi, komunikaty za zabójstwa i narzędzia właściciela
- Trwały zapis danych, dziennik działań i zabezpieczenia przed exploitami

## Struktura repozytorium
- docs/ - specyfikacja, architektura, plan, propozycja statystyk i decyzje do zatwierdzenia
- data/migrations/ - wersjonowane migracje SQL
- scripting/ - kod źródłowy Pawn dla AMX Mod X
- configs/ - przykładowe konfiguracje
- data/ - dokumentacja danych i migracje bazy
- tests/ - plan testów

## Zasady pracy
1. Wdrażamy jeden podsystem na raz.
2. Decyzje dotyczące rozgrywki zapisujemy w dokumentacji.
3. Nie zmieniamy po cichu zatwierdzonych mechanik.
4. Postępy graczy i gildii muszą przetrwać zmianę mapy oraz restart.
5. Nagrody, zakupy, wymiany i działania administracyjne są weryfikowane po stronie serwera.
6. Nie zapisujemy w repozytorium haseł, danych RCON, sekretów Steam ani działających baz danych.
7. Każdy plugin testujemy przed uruchomieniem na serwerze produkcyjnym.

## Środowisko
Docelowo używamy AMX Mod X i języka Pawn. Wymagany jest moduł SQLx. Serwer testowy musi używać AMX Mod X 1.10.0-git5491; wersje ReHLDS i ReGameDLL trzeba odczytać z działającego serwera i potwierdzić przed wdrożeniem.

## Aktualny stan
W repozytorium znajduje się cod_core.sma oraz pierwszy cod_storage.sma. Moduł storage wykonuje asynchroniczny test połączenia z bazą przez SQLx; nie zapisuje jeszcze profili ani ekonomii. Pierwsza migracja tworzy tabele graczy, portfeli i podstawowych statystyk. Kod nie został jeszcze skompilowany ani uruchomiony na serwerze gry. Serwer gry nie został zainstalowany.
