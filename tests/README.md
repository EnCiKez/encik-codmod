# Plan testów

Każdy podsystem musi przejść powtarzalne testy, zanim zostanie włączony na serwerze produkcyjnym.

## Testy magazynu danych
- Test na MariaDB 10.11 LTS lub nowszej z InnoDB i zestawem znaków utf8mb4.
- Sprawdzenie logów pierwszego startu: cvars z sql.cfg muszą być odczytane w OnConfigsExecuted przed wysłaniem SELECT 1.
- Potwierdzenie, że log diagnostyczny pokazuje host, użytkownika, bazę i port, ale nigdy hasło.
- Test błędnego hasła, niedostępnego hosta, nieprawidłowego portu i nieistniejącej bazy.
- Test MySQL 8 osobno, z domyślnym caching_sha2_password i ewentualnie kompatybilnym pluginem uwierzytelniania. Nie zakładać zgodności bez testu.
- Weryfikacja UTC: @@global.time_zone i @@session.time_zone mają zwracać +00:00; porównać NOW() z UTC_TIMESTAMP().
- Weryfikacja migracji 001: tabele, klucze obce, indeks SteamID i ponowne uruchomienie migracji.
- Identyfikator w cod_schema_migrations musi być zgodny z nazwą pliku: 001_initial_schema.
- Ponowne zastosowanie migracji ma nie tworzyć drugiego wpisu dla tego samego schematu.
- Zmiana mapy nie może zwalniać uchwytu SQLx używanego przez zapytanie ani inicjalizować drugiego połączenia.\n- Migracja 002 tworzy `cod_aura_transactions` i procedurę `cod_apply_aura_transaction`.\n- Procedura AURA: wpłata, wypłata, ponowienie tego samego `operation_id`, brak środków, nieistniejący portfel i kontrola niezmienności salda po błędzie.\n- Ponowne zastosowanie migracji 002 nie może tworzyć duplikatów ani pozostawić uszkodzonej procedury.\n- Testy migracji i procedury są uruchamiane automatycznie na MariaDB 10.11 w GitHub Actions.

## Pozostałe obszary testów
- Ładowanie i wyłączanie pluginu oraz bezpieczna obsługa rozłączenia.
- Identyfikacja gracza i ponowne łączenie.
- Utworzenie profilu tylko raz dla danego SteamID.
- EXP, limit poziomu i jednorazowe użycie /freelvl po zatwierdzeniu modelu EXP.
- Limity statystyk dopiero po akceptacji propozycji.
- Aktywne miejsca na perki: 2 zwykły gracz, 3 VIP.
- Atomowość zakupów za AURĘ i obsługa braku środków.
- Własność perków, blokada wielokrotnego wystawienia i transfer na rynku.
- Blokowanie stawek gildii, trwałość postępu AURA WAR i pojedyncza wypłata.
- Przypisywanie obrażeń bossowi i ochrona przed podwójną nagrodą.
- Zapis wyniku Lucky Wheel i zużycie dokładnie jednego żetonu na losowanie.
- Uprawnienia VIP i wyposażenie po odrodzeniu.
- Kontrola uprawnień właściciela i zapis działań w dzienniku.

Przy każdym teście zapisujemy środowisko oraz dokładne wersje zależności. Nie oznaczamy testu jako zaliczonego, dopóki faktycznie nie zostanie uruchomiony.
