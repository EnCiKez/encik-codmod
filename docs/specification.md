# Specyfikacja rozgrywki COD MOD by EnCiK

Ten dokument jest źródłem zatwierdzonych decyzji dotyczących rozgrywki. Wartości i mechaniki oznaczone jako nierozstrzygnięte wymagają decyzji właściciela przed implementacją.

## Decyzje techniczne projektu
- Baza danych: MySQL.
- Model naliczania i przechowywania EXP: nierozstrzygnięty. Wymaga osobnej decyzji przed implementacją progresji.
- Statystyki: limity i przeliczniki są na etapie propozycji opisanej w `docs/statistics-proposal.md`; nie są jeszcze zatwierdzone.
- Aktywne miejsca na perki: 2 dla zwykłego gracza i 3 dla VIP-a.

## 1. Podstawy serwera
- Gra: Counter-Strike 1.6.
- Tryb: Team Deathmatch, CT kontra TT.
- Nieustanna walka i automatyczne odradzanie w losowych punktach.
- Wynik drużynowy zależy od liczby zabójstw.
- EXP i AURA są przyznawane za zatwierdzone aktywności, zabójstwa, asysty, misje i wydarzenia.
- Standardowa mapa trwa 30 minut.
- Po czasie gracze głosują: przedłużenie o 15 minut albo zmiana mapy.
- Na jednej mapie można przeprowadzić maksymalnie jedno przedłużenie.
- Głosowanie odbywa się spośród propozycji map. System ogranicza częste powtórki.
- Administrator może ręcznie zmienić mapę.

## 2. Poziomy, EXP i profil
- Maksymalny poziom: 67 000.
- Każdy awans daje 5 punktów statystyk.
- Komenda /freelvl daje jednorazowo na konto +1000 poziomów i 5000 punktów statystyk, z uwzględnieniem limitu 67 000.
- Właściciel może przywrócić możliwość użycia /freelvl i zmienić wysokość nagrody.
- Nagrody EXP:

| Akcja | Zwykły gracz | VIP |
|---|---:|---:|
| Zabójstwo | 100 EXP | 150 EXP |
| Bonus za headshot | +50 EXP | +75 EXP |
| Asysta | 40 EXP | 60 EXP |

- VIP otrzymuje o 50% więcej EXP za wymienione akcje.
- Model przechowywania i naliczania EXP oraz krzywa wymaganego EXP pozostają nierozstrzygnięte. Nie wdrażać wybranego modelu bez osobnej decyzji właściciela.
- Każdy awans nadal daje 5 punktów statystyk.
- Limity i przeliczniki statystyk nie są zatwierdzone. Obowiązuje osobny dokument `docs/statistics-proposal.md`, który zawiera propozycję do przeglądu, a nie gotową specyfikację.
- Profil pokazuje nick, avatar Steam jeśli dostępny, poziom, EXP, klasę, gildię i rangę, zabójstwa, zgony, headshoty, K/D, najlepszą serię, AURĘ, pokonanych bossów, odznaki i tytuły po wdrożeniu, datę pierwszego wejścia i czas gry.
- Komendy: /profil, /profil <nick>, /toplvl, /topkill, /topkd.
- Rankingi są trwałe, nie resetują się przy zmianie mapy ani restarcie i pokazują pozycję gracza.
- Ranking ma prezentować TOP 10 lub TOP 15; dokładny wariant pozostaje do decyzji.
- /toplvl sortuje po poziomie, a przy remisie po EXP. Prestiż nie został zatwierdzony.

## 3. Klasy i walka
- Na start przewidziano 16 klas. Wszystkie są dostępne od początku, bez blokad poziomowych.
- Gracz może wybrać inną klasę w dowolnym momencie. Zmiana aktywuje się po śmierci i odrodzeniu.
- Motyw klas: memy, trendy TikTok, Brainrot i polski humor.
- Ostateczne nazwy i zdolności klas wymagają zatwierdzenia.
- Każda klasa ma Double Jump, czyli dwa skoki.
- Klasy premium są osobnym zakupem za prawdziwe pieniądze, niezależnym od VIP.
- Klasy premium mogą mieć silniejsze, unikalne zdolności, ale muszą mieć praktyczne kontry i rozsądny balans.
- Projekt zakłada duże pule zdrowia, nawet ponad 15 000 HP.
- Mechaniki natychmiastowego zabicia mogą współistnieć z dużym HP. Konkretne szanse i balans pozostają do ustalenia.
- Broń i mapy mogą być klasyczne oraz niestandardowe.
- System perków jest częścią moda.

## 4. AURA, sklep i perki
- Główna waluta: AURA.
- AURA można zdobywać za zabójstwa, asysty, aktywność, misje i wydarzenia.
- Waluta premium jest oddzielna i może być kupowana za prawdziwe pieniądze.
- Sklep ma oferować losowy perk, przedmioty związane z EXP, boost życia/HP, boost obrażeń/DMG i żetony Lucky Wheel kupowane za AURĘ.
- Ceny, wartości, czas działania i zasady kumulowania efektów pozostają do ustalenia.
- Dodatkowe pomysły, takie jak EXP BOOST, AURA BOOST, LUCK BOOST, reset statystyk, SHIELD TOKEN, DOUBLE DROP, AURA MAGNET i REVIVE TOKEN, są propozycjami, a nie zatwierdzonymi funkcjami.
- Perki można zdobywać z dropu za zabójstwa, sklepu za AURĘ i skrzynek.
- Handel perkami między graczami jest dozwolony po potwierdzeniu obu stron i z zabezpieczeniami antyfraudowymi.
- Duplikaty przepadają. Nie ma zatwierdzonej wymiany duplikatów na walutę ani ulepszania duplikatów.
- Możliwa jest zmiana lub ponowne losowanie perku.
- Zwykły gracz może mieć jednocześnie 2 aktywne perki.
- VIP może mieć jednocześnie 3 aktywne perki.
- Początkowa liczba perków i poziomy rzadkości pozostają do ustalenia.

### Rynek perków
- Komenda /rynek.
- Gracz wystawia posiadany perk za AURĘ. Wystawiony przedmiot zostaje zablokowany w jego ekwipunku.
- Tego samego perku nie można wystawić ponownie.
- Zakup przenosi perk do kupującego, a AURĘ do sprzedającego w jednej transakcji.
- Rynek obsługuje potwierdzanie zakupu, anulowanie własnej oferty, historię, wyszukiwanie, filtrowanie rzadkości i sortowanie po cenie lub dacie.
- Prowizja wynosi 5% i jest usuwana z obiegu.
- Maksymalna liczba aktywnych ofert pozostaje do ustalenia.

### Lucky Wheel
- Komenda /wheel.
- Animację widzi wyłącznie osoba losująca.
- Brak dziennego i tygodniowego limitu losowań.
- Jedno losowanie zużywa jeden żeton Lucky Wheel.
- Żetony kupuje się za AURĘ w /sklep, a niewykorzystane pozostają w ekwipunku.
- Serwer ustala i zapisuje wynik przed animacją. Animacja wyłącznie prezentuje ustalony wynik.
- Pozostali gracze nie widzą animacji. Przy JACKPOT SIX SEVEN może pojawić się komunikat dla całego serwera.
- Cena żetonu i tabela nagród pozostają do ustalenia.

## 5. VIP
VIP jest osobnym zakupem, niezależnym od klas premium.
- VIP ma Triple Jump, czyli trzy skoki. Zwykłe klasy mają Double Jump.
- Prędkość ruchu VIP jest zwiększona o 10%.
- Przy każdym odrodzeniu VIP otrzymuje HE, 2 Flashbang i Smoke.
- VIP otrzymuje dodatkową walutę za zabójstwo i większą premię za headshot. Rodzaj waluty i kwoty pozostają do ustalenia.
- Status VIP jest widoczny w tabeli wyników.
- Komunikaty informują o wejściu i wyjściu VIP-a.
- /vips pokazuje obecnych VIP-ów, a /vip opisuje korzyści.
- Nagrody EXP VIP określono w sekcji 2.
- Czas trwania VIP-a, cena i warianty pakietów pozostają do ustalenia.

## 6. Gildie i AURA WAR
### Gildie
- Zakładanie gildii z nazwą, tagiem i emblematem.
- Zaproszenia, usuwanie członków i role: Lider, Zastępca, Oficer, Członek.
- Własny poziom, EXP, bank, wspólne misje, statystyki i rankingi.
- Ranking uwzględnia wygrane wojny, zabójstwa, aktywność i najlepszego gracza gildii.
- Waluty gildii: AURA i GP, czyli punkty gildyjne.
- GP zdobywa się za wojny, wspólne misje, aktywność i wydarzenia. Wydaje się je na rozwój, emblematy, ulepszenia i dodatki.

### Ulepszenia gildii
- Zatwierdzone kategorie: zdrowie, pancerz i szybkość poruszania się.
- Ulepszenia stale działają na członków, również podczas AURA WAR.
- Wojna nie wyłącza, nie zmniejsza ani nie resetuje ulepszeń.
- Wartości, limity i koszty GP pozostają do ustalenia.
- Należy zapobiec niekontrolowanemu łączeniu bonusów z klasami, perkami, statystykami i VIP-em.

### AURA WAR
- Lider lub Zastępca może wypowiedzieć wojnę albo przyjąć wyzwanie.
- Gildia wyzywająca wybiera cel zabójstw, np. 100, 250, 500 lub 1000, oraz stawkę AURY.
- Obie gildie muszą postawić identyczną stawkę. Po zaakceptowaniu AURA jest blokowana w obu bankach.
- Wygrywa gildia, która jako pierwsza osiągnie cel. Zwycięzca otrzymuje całą pulę.
- Liczą się zabójstwa członków gildii na graczach przeciwnej drużyny TDM, a nie tylko na członkach rywalizującej gildii.
- Zabójstwa własnej drużyny nie są liczone.
- Wojna nie ma limitu czasu i trwa mimo zmiany mapy, restartu mapy, restartu serwera i ponownego uruchomienia pluginu.
- Stan i wyniki są trwale zapisywane w bazie.
- Po rozpoczęciu nie można zmienić celu ani stawki.
- Obowiązuje ochrona przed farmieniem tych samych graczy.
- System przechowuje historię wojen, stawek, wyników i zwycięstw.
- Po rozstrzygnięciu nagroda jest wypłacana automatycznie.
- Status i postęp wojny są widoczne w HUD oraz menu gildii.

## 7. PLAYER BOSS
- Administrator ze specjalną flagą uruchamia /boss.
- Komenda otwiera menu wyboru gracza. Administrator może wybrać dowolnego gracza, również siebie.
- Wprowadzenie obejmuje krótkie przyciemnienie ekranu, efekty dźwiękowe i komunikat.
- Boss ma osobną, dużą pulę HP. Obrażenia są liczone niezależnie od standardowego HP gracza.
- Podczas wydarzenia obrażenia między zwykłymi graczami są wyłączone. Wszyscy atakują bossa.
- System zapisuje rzeczywiste obrażenia każdego uczestnika.
- EXP i AURA są przyznawane proporcjonalnie do obrażeń. Ostatni cios i pokonanie bossa dają dodatkowe nagrody.
- Zabezpieczenia blokują samodzielne farmienie, podwójne nagrody i ponowne odbieranie nagrody po wyjściu oraz powrocie.
- Pasek zdrowia bossa jest widoczny dla wszystkich.
- Po zakończeniu wraca zwykły TDM.
- Na każde wydarzenie losowane są 3 z 6 zdolności:
  1. RAGE MODE: zwiększa obrażenia.
  2. REGENERATION: odnawia część HP.
  3. GROUND SLAM: odpycha pobliskich graczy.
  4. DARKNESS: na krótko ogranicza widoczność.
  5. SHIELD: na krótko zmniejsza otrzymywane obrażenia.
  6. FINAL FORM: wzmacnia bossa po spadku HP poniżej określonego progu.
- HP, czas, czasy odnowienia i nagrody pozostają do ustalenia.

## 8. Misje i nagrody dzienne
- Misje dzienne, tygodniowe i wydarzeniowe.
- Nagrody mogą obejmować AURĘ, EXP, perki, skrzynki i przedmioty specjalne.
- Komenda /misje pokazuje postęp. Nagroda jest przyznawana automatycznie po ukończeniu.
- /daily uruchamia system nagród za kolejne dni logowania.
- Siódmy dzień ma specjalną nagrodę.
- Nagrody mogą obejmować AURĘ, EXP, perki i skrzynki.
- Seria i odbiór są zapisywane trwale, a system blokuje wielokrotne odbieranie tej samej nagrody.

## 9. Komunikaty za zabójstwa
- Specjalne komunikaty za zwykłe zabójstwa, headshoty i zabicie bossa.
- Rzadkie losowe teksty i dźwięki.
- Gracz może włączyć lub wyłączyć komunikaty.
- Właściciel może dodawać własne teksty i nimi zarządzać.
- Przykładowy styl: BRO IS COOKED, ALE GO UGOTOWAŁ, SIX SEVEN MOMENT, SKILL ISSUE.

## 10. Narzędzia właściciela
- Komenda /owner, dostępna wyłącznie dla właściciela.
- Zarządzanie graczami: lista online, kick/ban/unban, zmiana poziomu, EXP i AURY, nadawanie perków, zmiana klasy, podgląd statystyk i historii.
- Administracja: rangi i flagi, dodawanie administratorów, uprawnienia i logi.
- Ekonomia: AURA i waluta premium, rynek, prowizje, ceny i transakcje.
- Klasy i perki: tworzenie, edycja, włączanie, wyłączanie, parametry, szanse i klasy premium.
- Wydarzenia: uruchamianie i kończenie bossów, nagrody, misje i wydarzenia.
- Gildie: podgląd, banki, GP, wojny i spory.
- Serwer: zmiana mapy, restart mapy i serwera, konfiguracja oraz przełączniki systemów.
- Statystyki i logi: liczba graczy, rankingi, ekonomia, zakupy i działania administracyjne.
- Ustawienia główne: limity poziomów i statystyk, EXP, nagrody, VIP i sklep.
- Awaryjna blokada handlu, zakupów i wymian podczas exploita.
- Narzędzia testowe: GOD MODE, niewidzialność, własne HP, obrażenia i szybkość, noclip, test szans natychmiastowego zabicia oraz zamrożenie wszystkich graczy.
- GOD MODE i niewidzialność można włączać niezależnie. Oba tryby wyłączają się automatycznie po wyjściu właściciela.
- Zabójstwa w trybie testowym nie przyznają nagród.
- Akcje właściciela są sprawdzane po stronie serwera, ważne operacje wymagają potwierdzenia, a zmiany są zapisywane w logach.
- Administrator nie może sam nadać sobie statusu właściciela.

## 11. Wygląd
- Kolorowy, memiczny interfejs, HUD, efekty, animacje i easter eggi.
- Przykładowe komunikaty: [67] BRO IS COOKED, [GOAT] +1 AURA, [SIX SEVEN] 67 MOMENT, ALE GO UGOTOWAŁ.

## 12. Wymagania bezpieczeństwa i trwałości
- Ekonomia, ekwipunek, nagrody za walkę i uprawnienia są weryfikowane po stronie serwera.
- Dane trwałe muszą przetrwać zmianę mapy i restart serwera.
- Rynek, blokowanie stawek gildii, zakupy i odbiór nagród muszą być atomowe i odporne na powtórzenie.
- Nie ufamy wartościom przesyłanym przez klienta: kwotom nagród, obrażeniom, saldom ani własności przedmiotów.
- Zapisujemy uprzywilejowane zmiany i ważne operacje ekonomiczne.
- Nierozstrzygnięte wartości liczbowe pozostają nieustalone do czasu decyzji właściciela.
