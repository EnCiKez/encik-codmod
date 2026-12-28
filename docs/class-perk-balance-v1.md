# Profil balansu TDM v1

## Zmiany
- GOAT: +10% obrazen, +10% HP, +5% obrazen headshot.
- Obnizono wybrane bonusy ofensywne, defensywne i ekonomiczne perkow.
- Zachowano 16 klas startowych, 60 perkow, 2 sloty zwykle i 3 sloty VIP.
- Dwa sloty po dawnych perkach bossowych przeznaczono na mechaniki 1/X: VETERAN INSTINCT (M4A1 1/14) i AWP EXECUTION (AWP 1/10).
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
3. Ten sam efekt 1/X z klasy i perkow nie sumuje sie; dla jednego trafienia wybierana jest najwyzsza aktywna szansa.
4. Efekt 1/X moze natychmiast zabic zwyklego gracza niezaleznie od poziomu i HP.
5. Boss event oraz mechaniki przeznaczone do walki z bossem zostaja usuniete z projektu.
6. Bonusy AURA i dropow musza miec limity.
7. HP z poziomow wymaga osobnego modelu skali dla poziomow 1, 100, 1 000, 10 000 i 67 000.

## Bramka wdrozenia
Przed aktywacja perkow wymagane sa: centralny kalkulator bonusow, walidacja slotow, testy sumowania i limitow, a nastepnie test runtime na kopii serwera.
