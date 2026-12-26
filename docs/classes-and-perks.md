# Klasy i perki COD MOD by EnCiK

## Źródło konfiguracji

Pełne katalogi są przechowywane jako dane maszynowe:
- `configs/classes.json` - 16 klas startowych oraz premium GOAT.
- `configs/perks.json` - 60 unikalnych perków, efekty, kategorie i rzadkości.
- `data/migrations/003_classes_perks_inventory.sql` - tabele profili klas, ekwipunku, handlu i rynku.

Nazwy, identyfikatory i wartości w JSON są źródłem prawdy dla przyszłego pluginu AMXX. Nie należy duplikować tych definicji w kilku plikach Pawn.

## 1. Klasy

Na start jest 16 klas, wszystkie dostępne bez wymagań poziomowych. Każda ma Double Jump. Wybrana klasa aktywuje się po odrodzeniu. Katalog zawiera:

| Klasa | Główna broń | Charakter |
|---|---|---|
| RIZZLER | Deagle | ofensywa i headshoty |
| SKIBIDI | MP5 Navy | mobilność |
| SIGMA | AK-47 | stabilny pojedynek |
| NPC | M4A1 | wytrzymałość |
| GYATT | XM1014 | bliski dystans |
| GOOFY | AUG | małe premie bojowe |
| FANUM TAX | Famas | ekonomia |
| SIGMA MALE | AWP | kontrola dystansu |
| RIZZ GOD | Scout | precyzja |
| OHIO FINAL BOSS | M249 | duże HP, mniejsza szybkość |
| GIGACHAD | M3 | walka frontowa |
| DELULU | Galil | ryzyko i nagroda |
| MEWING | Five-SeveN | celność |
| YAPPER | P90 | wsparcie |
| BRO IS COOKED | G3SG1 | przebijanie pancerza |
| SIX SEVEN | M4A1 | wszechstronność |

Wartości bonusów są w `configs/classes.json`. To bazowy profil testowy. Balans trzeba sprawdzić w grze przed produkcyjnym włączeniem.

### Klasa premium

**GOAT** jest klasą premium poza pulą 16 klas startowych. Ma mocniejsze premie i wymaga osobnego testu balansu. Zakup klasy nie nadaje flag AMXX ani uprawnień administracyjnych.

## 2. Perki

Katalog zawiera 60 unikalnych perków w sześciu kategoriach:

- **Ofensywne:** Glass Cannon, Head Hunter, Executioner, Armor Breaker, Last Bullet, Close Quarters, Long Shot, Double Tap, Revenge Arc, Finisher.
- **Defensywne:** Iron Skin, Kevlar Plus, Second Wind, Stubborn, Blast Padding, Flash Resist, Smoke Runner, Clutch Guard, Phoenix, Unyielding.
- **Mobilność:** Quick Feet, Bunny Hop, Lightweight, Fast Hands, Quick Scope, Side Step, Extra Bounce, Silent Steps, Runner's High, Escape Plan.
- **Ekonomia:** Aura Hunter, Headshot Bonus, Assist Share, Lucky Drop, Mission Minded, Aura Magnet, Thrifty, Streak Bonus, Daily Grind, Scavenger.
- **Użytkowe:** Steady Aim, Ammo Saver, Tracker, Medic, Grenadier, Utility Belt, Spotter, Boss Slayer, Boss Proof, Combo Master.
- **Specjalne:** Crit Chance, Crit Power, Lucky Seven, Near Death, Overclock, Life Siphon, Unstoppable, Jackpot Six Seven, One More Try, Brainrot Mode, Plot Armor.

Pełne identyfikatory, opisy, kategorie, rzadkości i wartości efektów znajdują się w `configs/perks.json`.

## 3. Sloty i ekwipunek

- Zwykły gracz: 2 aktywne perki.
- VIP: 3 aktywne perki.
- Perki zdobywa się z dropów, sklepu za AURĘ i skrzynek.
- Handel między graczami jest dozwolony.
- Duplikat tego samego perku nie tworzy drugiej kopii. Próba ponownego przyznania jest odrzucana.
- Reroll jest przewidziany jako operacja wymiany/losowania perku.
- Wystawiony na rynku perk jest blokowany w ekwipunku sprzedawcy.
- Zakup na rynku musi przenosić perk i AURĘ w jednej transakcji.
- Operacje muszą mieć identyfikatory idempotencji, aby ponowienie zapytania nie duplikowało nagrody ani transakcji.

## 4. Ważne ograniczenia implementacyjne

Katalog JSON i migracja SQL przygotowują definicje oraz trwałe struktury danych. Nie oznacza to jeszcze, że serwer AMXX obsługuje wszystkie mechaniki. Potrzebny jest plugin runtime, który:
1. wczytuje lub kompiluje katalog klas i perków,
2. pokazuje menu klas i ekwipunku,
3. aktywuje zmianę klasy przy respawnie,
4. stosuje efekty perków w odpowiednich hookach obrażeń, śmierci, przeładowania i ruchu,
5. zapisuje ekwipunek i loadout przez SQLx,
6. obsługuje drop, sklep, skrzynki, reroll i handel,
7. waliduje sloty VIP po stronie serwera,
8. respektuje limity aktywacji efektów losowych.

Nie należy wrzucać samego JSON do katalogu AMXX plugins i oczekiwać, że mechaniki zaczną działać. Przed uruchomieniem na serwerze wymagany jest kod Pawn, kompilacja i testy na kopii serwera.

## 5. Bezpieczeństwo i balans

- Klient nie może przesyłać własnych wartości obrażeń, nagród, salda AURA ani zawartości ekwipunku.
- Wszystkie losowania odbywają się po stronie serwera.
- Efekty krytyczne, lifesteal, Plot Armor i Lucky Seven muszą mieć limity częstotliwości.
- Efekty ekonomiczne muszą mieć limity i nie mogą tworzyć nieskończonego źródła AURY.
- Efekty zależne od misji, bossów, skrzynek lub HUD wymagają obecności odpowiedniego modułu.
- Bonusy klas, perków, VIP i gildii muszą być sumowane według jednego, centralnego algorytmu limitów.
- Wartości w JSON są bazą do testów i mogą wymagać korekty po testach TDM.
