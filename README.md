# COD MOD by EnCiK

Autorska modyfikacja Counter-Strike 1.6 tworzona w AMX Mod X i Pawn.

## Stan projektu
- Etap: MVP storage w implementacji; profil gracza i transakcje AURA wymagają przejścia CI i testu na serwerze
- Wymagane środowisko: AMX Mod X 1.10.0-git5491 (kompilator CI)
- Gra: Counter-Strike 1.6
- Główny tryb: Team Deathmatch (CT kontra TT)
- Maksymalny poziom: 67 000
- Główna waluta: AURA
- Baza danych: MySQL (wybór docelowy); MariaDB 10.11 jest używana w CI do testów zgodności
- Aktywne perki: 2 zwykły gracz / 3 VIP
- Model EXP: zamrożony, nie implementować przed osobną decyzją\n- Limit AURA MVP: 2 147 483 647, zgodny z signed 32-bit Pawn

Repozytorium jest głównym źródłem kodu, konfiguracji, testów i dokumentacji. Mechaniki oznaczone jako nierozstrzygnięte nie mogą być wdrażane na podstawie wymyślonych wartości.

## MVP i testy\n- Instrukcja wdrożenia i odbioru: `docs/MVP-TESTING.md`\n- Build MVP: core, storage, 3 klasy testowe i 1 perk testowy.\n\n## Planowane systemy
- Team Deathmatch, automatyczne odradzanie i głosowanie na mapę
- 16 klas startowych i klasa premium GOAT (katalog: `configs/classes.json`)
- 60 perków, ekwipunek, sloty 2/3 i planowany rynek (katalog: `configs/perks.json`)
- Dokumentacja: `docs/classes-and-perks.md` oraz `docs/DEPLOY-CLASSES-PERKS.md`
- Rozwój postaci, EXP i statystyki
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
Używamy AMX Mod X 1.10.0-git5491 i modułu SQLx. Wersje ReHLDS i ReGameDLL muszą zostać odczytane i potwierdzone na docelowym serwerze przed wdrożeniem.

## Aktualny stan
`cod_storage.sma` implementuje asynchroniczne tworzenie i odczyt profilu po SteamID oraz natywy odczytu i naliczania AURA przez procedurę transakcyjną. Migracje 001 i 002 tworzą schemat profilu i portfela. Kod wymaga zielonego CI oraz testu integracyjnego na serwerze gry. Nie oznacza to jeszcze kompletnego moda.
