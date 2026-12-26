# Klasy i perki

Dokument opisuje zatwierdzone założenia systemu klas i perków w COD MOD by EnCiK. Konkretne wartości obrażeń, szans, bonusów i pełna lista nazw wymagają osobnego balansu oraz testów. Nie należy dopisywać ich do kodu na podstawie domysłów.

## 1. Założenia wspólne

- Tryb rozgrywki: Team Deathmatch (CT kontra TT).
- Maksymalny poziom postaci: 67 000.
- Styl projektu: humor internetowy, TikTok/brainrot, klasyczne memy i polski humor.
- Rozwój ma być prosty do zrozumienia, ale dawać dużo kombinacji.
- Możliwe są bardzo wytrzymałe postacie, również buildy osiągające około 15 000 HP i więcej. Wymaga to mechanik ofensywnych oraz kontroli balansu, aby pojedynki nie trwały bez końca.

## 2. System klas

### Klasy startowe

- Na start przewidziano 16 klas.
- Wszystkie 16 klas jest dostępnych od początku. Nie trzeba ich odblokowywać poziomem.
- Gracz wybiera klasę z menu.
- Klasę można zmienić w dowolnym momencie, ale wybór zapisuje się jako oczekujący. Nowa klasa zaczyna działać dopiero po najbliższym odrodzeniu.
- Każda klasa powinna mieć własną tożsamość: zestaw broni lub preferowany styl walki oraz charakterystyczne bonusy.
- Klasy muszą pozostać użyteczne w TDM. Żadna nie może być obowiązkowym wyborem ani całkowicie dominować pozostałych.

### Nazewnictwo i klimat

Nazwy mają łączyć trendy TikToka, brainrot, memy i polski humor. Zatwierdzone przykłady kierunku nazewnictwa to: RIZZLER, SKIBIDI, SIGMA i NPC. Motyw SIX SEVEN / 67 może pojawiać się w nazwach, opisach i elementach progresji.

Powyższe nazwy są przykładami zaakceptowanego stylu, a nie kompletną listą 16 klas. Konkretne nazwy, bronie, bonusy i parametry każdej klasy należy zatwierdzić w osobnym katalogu.

### Klasy premium

- Planowane są klasy premium kupowane bezpośrednio za prawdziwe pieniądze.
- Przykładowa klasa premium: GOAT.
- Klasy premium mogą być mocne i atrakcyjne, ale muszą być balansowane. Zakup nie może oznaczać automatycznej wygranej ani łamać rozgrywki.
- Dostęp premium i uprawnienia administracyjne to osobne systemy. Klasa premium nie nadaje uprawnień na serwerze.

## 3. Statystyki i wytrzymałość

System ma pozwalać na mocne, wyspecjalizowane buildy, w tym postacie z bardzo dużą liczbą punktów zdrowia. Przykładowy kierunek to 15 000 HP lub więcej.

Wysokie HP musi być równoważone przez mechaniki ofensywne, ograniczenia i kontrę. Wśród rozważanych mechanik są efekty szansowe, np. 1/12 lub 1/7 na uruchomienie specjalnego efektu eliminującego przeciwnika. To przykłady kierunku mechaniki, a nie zatwierdzone wartości dla konkretnej klasy lub perku.

Nie wolno wdrażać losowej eliminacji bez:
- jasnego komunikatu i opisu działania,
- kontroli częstotliwości aktywacji,
- testów wpływu na TDM,
- zabezpieczenia przed wielokrotnym naliczaniem efektu w jednym zdarzeniu.

## 4. System perków

### Kolekcja i wyposażenie

- Początkowy katalog ma obejmować 60 perków.
- Zwykły gracz może mieć aktywne 2 perki jednocześnie.
- VIP może mieć aktywne 3 perki jednocześnie.
- Perki tworzą build postaci i powinny uzupełniać styl wybranej klasy.
- Efekty perków muszą być czytelne i możliwe do sprawdzenia przez serwer.

### Zdobywanie perków

Perki można zdobywać na kilka sposobów:
- dropy za zabójstwa,
- sklep za walutę AURA,
- skrzynki i nagrody specjalne.

Szanse dropu, ceny, zawartość skrzynek i wagi losowania wymagają osobnego balansu. Losowanie musi odbywać się po stronie serwera.

### Duplikaty, handel i reroll

- Handel perkami między graczami jest dozwolony.
- Duplikaty zdobyte przez gracza przepadają. Nie tworzą kolejnej kopii przedmiotu.
- Dostępny będzie reroll, czyli ponowne losowanie lub zmiana perku zgodnie z regułami systemu.
- Operacje handlu, zakupu, dropu i reroll muszą być atomowe i zapisywane trwale, aby uniknąć duplikowania przedmiotów przy lagach, rozłączeniu lub ponownym wysłaniu żądania.

### Projektowanie efektów

Katalog powinien mieszać perki ofensywne, defensywne, mobilnościowe, ekonomiczne i użytkowe. To kategorie porządkujące przyszłą listę, a nie zatwierdzenie konkretnych efektów.

Każdy perk powinien mieć:
1. unikalny identyfikator techniczny,
2. nazwę widoczną dla gracza,
3. krótki opis działania,
4. kategorię i poziom rzadkości,
5. parametry efektu,
6. zasady łączenia z klasami i innymi perkami,
7. informację o ograniczeniach lub czasie odnowienia.

Nazwy perków mają trzymać się humorystycznego stylu projektu. Zatwierdzony przykład klimatu nazwy: BRO IS COOKED. Pełne 60 nazw i ich konkretne efekty pozostają do opracowania i zatwierdzenia.

## 5. Zasady balansu

- Klasa i perki nie mogą tworzyć kombinacji, która daje stałą, niekontrowaną przewagę.
- Bonusy procentowe, szanse aktywacji i wartości HP muszą mieć limity.
- Efekty tego samego rodzaju muszą mieć jasno określone zasady: sumowanie, mnożenie albo wybór silniejszego efektu.
- Losowe efekty muszą być mierzalne w testach.
- VIP i klasy premium mogą dawać dodatkowe możliwości, ale nie mogą omijać zabezpieczeń ani zasad serwera.
- Każda zmiana parametrów powinna być zapisana w dokumentacji i przetestowana.

## 6. Co pozostaje do ustalenia

Poniższe elementy nie mają jeszcze zatwierdzonych szczegółów:
- pełna lista 16 klas wraz z bronią i bonusami,
- pełna lista 60 perków wraz z efektami,
- konkretne wartości statystyk i limity,
- rzadkości perków oraz szanse dropu,
- ceny w sklepie i koszt rerolla,
- dokładne zasady łączenia efektów klas i perków,
- parametry i ograniczenia efektów szansowych.

Do czasu zatwierdzenia tych danych są one specyfikacją otwartą. Kod nie powinien zawierać przypadkowych wartości zastępczych.
