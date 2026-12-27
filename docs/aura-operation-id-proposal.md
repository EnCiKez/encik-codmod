# Propozycja: trwały, idempotentny operation_id dla transakcji AURA

Status: PROPOZYCJA. Nie wdrożona. Migracja: `docs/proposals/004_aura_outbox.sql`, nieuruchomiona. Wymaga zgody właściciela, bo zmienia schemat i sposób zaliczania (produkcyjny schemat bez zmian).

## Problem (stan obecny, commit 4e32cef)

`operation_id` = `cod-<player_id>-<systime>-<licznik>`, gdzie licznik jest w pamięci pluginu.

1. **Unikalność:** dwa zdarzenia tego samego gracza w tej samej sekundzie po restarcie licznika dają ten sam identyfikator. Procedura zwraca `DUPLICATE` i drugie zaliczenie znika bez śladu.
2. **Trwałość:** po restarcie serwera licznik startuje od zera, więc klucze się powtarzają.
3. **Ponowienia po błędzie SQL:** kod nie ponawia zapytań, więc nie ma podwójnego zaliczenia dziś. Każde przyszłe ponowienie musi użyć tego samego klucza, a obecny klucz tego nie gwarantuje (zależy od czasu i licznika).
4. **Transakcje równoległe:** procedura blokuje wiersz portfela (`FOR UPDATE`), więc dwa równoległe zapisy tego samego gracza są szeregowane. Klucze muszą być jednak unikalne między równoległymi wywołaniami z różnych instancji serwera.
5. **Odzyskiwanie niedokończonych operacji:** jeśli serwer padnie po zatwierdzeniu transakcji, a przed zapisaniem informacji o niej, nie wiadomo, czy zaksięgowano. Obecny kod tego nie rozstrzyga.

## Propozycja

### Identyfikator instancji (trwały po restarcie)

- Tabela `cod_server_instances` (`instance_id` AUTO_INCREMENT). Każdy start pluginu wstawia wiersz i zapamiętuje `instance_id`.
- Restart daje nowy `instance_id`, więc klucze z poprzedniej instancji nie kolidują z nowymi.

### Klucz zgonu (deterministyczny)

- `death_key = <instance_id>:<death_seq>`, gdzie `death_seq` rośnie w obrębie instancji.
- `operation_id` dla zabójstwa: `kill:<death_key>:<killer_player_id>` (ta sama reguła dla headshotu z innym prefiksem).
- Ponowienie tej samej operacji zawsze używa tego samego klucza, więc `DUPLICATE` oznacza „już zaksięgowane”, a nie błąd.
- Długość: najdłuższy klucz to kilkadziesiąt znaków, mieści się w `VARCHAR(64)`.

### Outbox (nieutracalność)

- `cod_aura_outbox` z unikalnym `death_key`, `steamid`, `amount`, `reason`, `applied_at` (NULL dopóki nie zaksięgowane).
- Zapis wiersza przed próbą księgowania. Restart nie kasuje wierszy.

### Ponowienia

- Ponawiamy tylko błędy przejściowe: blokada (`1213` deadlock, `1205` lock wait timeout), z ograniczoną liczbą prób i rosnącą przerwą.
- Inne błędy zostawiają wiersz nieprzetworzony i są logowane. Nie ponawiamy w pętli.
- Ponowienie tego samego `operation_id` jest bezpieczne dzięki `DUPLICATE`.

### Odzyskiwanie

- Po restarcie lub przy ładowaniu profilu nieprzetworzone wiersze (`applied_at IS NULL`) danego SteamID są przetwarzane ponownie.
- Jeśli transakcja zaksięgowała się, a znacznik nie został zapisany, ponowne wywołanie zwraca `DUPLICATE`, a wiersz zostaje oznaczony jako zaksięgowany. Efekt jest dokładnie jeden.

## Czego nie zmieniamy

- Wartości nagród, formuły, limity salda (2 147 483 647 w MVP), przełącznik `cod_aura_kill_rewards` (domyślnie 0).
- Procedura `cod_apply_aura_transaction` w migracji 002 nie jest modyfikowana przez propozycję.

## Testy wymagane przed wdrożeniem

- Logika (częściowo wykonane): budowanie klucza i decyzje w `test_callbacks.sma`. Format klucza zostanie dopisany po wdrożeniu generatora.
- SQL (do wykonania po zgodzie, w CI na bazie testowej, nie na produkcji): podwójne `CALL` z tym samym kluczem zwraca `DUPLICATE`; wiersz outboxu nie jest przetwarzany po `applied_at`; dwie instancje z różnymi `instance_id` nie kolidują.
- Serwer CS 1.6: restart pluginu w trakcie rundy. Nie wykonane.
