# Profil balansu TDM v1

## Zmiany
- GOAT: +10% obrazen, +10% HP, +5% obrazen headshot.
- Obnizono wybrane bonusy ofensywne, defensywne i ekonomiczne perkow.
- Zachowano 16 klas startowych, 60 perkow, 2 sloty zwykle i 3 sloty VIP.
- Bonusy maja byc sumowane addytywnie.

## Docelowe limity laczne
| Obszar | Limit |
|---|---:|
| Obrazenia | +25% |
| Obrazenia headshot | +30% |
| Szybkosc | +12% |
| Dodatkowe HP z bonusow | +20% |
| Redukcja obrazen | 25% |
| Skracanie przeladowania | 20% |
| Szansa na krytyk | 10% |
| Lifesteal | 5% |
| Bonus AURA | 25% |
| Szansa na drop | 10% |
| Szybkostrzelnosc | +10% |

**Uwaga:** limity sa zapisane jako docelowa specyfikacja. Nie sa jeszcze egzekwowane przez plugin runtime. Nie wolno przedstawiać ich jako aktywnych na serwerze, dopoki centralny kalkulator bonusow nie zostanie wdrozony i przetestowany.

## Zasady
1. Bonusy klas, perkow, VIP i statystyk sumuja sie addytywnie.
2. Globalny limit obejmuje wszystkie zrodla bonusu.
3. Kilka perkow nie moze zwielokrotnic szansy na ten sam efekt losowy.
4. Nie dopuszczamy perkow gwarantujacych natychmiastowe zabicie zwyklego gracza.
5. Bonusy AURA i dropow musza miec limity.
6. HP z poziomow wymaga osobnego modelu skali dla poziomow 1, 100, 1 000, 10 000 i 67 000.

## Bramka wdrozenia
Przed aktywacja perkow wymagane sa: centralny kalkulator bonusow, walidacja slotow, testy sumowania i limitow, a nastepnie test runtime na kopii serwera.
