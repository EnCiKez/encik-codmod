# Plan testów

Każdy podsystem musi przejść powtarzalne testy, zanim zostanie włączony na serwerze produkcyjnym.

## Początkowe obszary testów
- Ładowanie i wyłączanie pluginu oraz bezpieczna obsługa rozłączenia.
- Identyfikacja gracza i ponowne łączenie.
- EXP, limit poziomu i jednorazowe użycie /freelvl.
- Atomowość zakupów za AURĘ i obsługa braku środków.
- Własność perków, blokada wielokrotnego wystawienia i transfer na rynku.
- Blokowanie stawek gildii, trwałość postępu AURA WAR i pojedyncza wypłata.
- Przypisywanie obrażeń bossowi i ochrona przed podwójną nagrodą.
- Zapis wyniku Lucky Wheel i zużycie dokładnie jednego żetonu na losowanie.
- Uprawnienia VIP i wyposażenie po odrodzeniu.
- Kontrola uprawnień właściciela i zapis działań w dzienniku.

Przy każdym teście zapisujemy środowisko oraz dokładne wersje zależności. Nie oznaczamy testu jako zaliczonego, dopóki faktycznie nie zostanie uruchomiony.