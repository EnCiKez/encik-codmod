# Propozycja: trwały, idempotentny operation_id dla transakcji AURA

Status: PROPOZYCJA. Nie wdrożona. Wymaga zatwierdzenia właściciela, ponieważ zmienia schemat bazy (migracja 004) i sposób zaliczania.

## Problem

Obecny `operation_id` = `cod-<player_id>-<systime>-<licznik>` (cod_storage.sma) ma dwie wady:
- licznik w pamięci zeruje się po restarcie serwera,
- dwa zdarzenia tego samego gracza w tej samej sekundzie mogą dostać ten sam identyfikator. Procedura zwróci `DUPLICATE` i zaliczenie zostanie po cichu odrzucone.

## Propozycja

1. Tabela `cod_server_sessions` (AUTO_INCREMENT). Każdy start pluginu pobiera nowy `session_id` przed pierwszą transakcją.
2. Klucz zdarzenia deterministyczny: `kill:<session_id>:<death_seq>:<killer_player_id>`, gdzie `death_seq` rośnie w obrębie sesji. Ten sam zgon zawsze daje ten sam klucz, także przy ponowieniu.
3. Tabela `cod_aura_outbox` z unikalnym `operation_id`. Zapis do outboxu następuje przed próbą transakcji, a ponowienie odczytuje ten sam wiersz.
4. Procedura `cod_apply_aura_transaction` pozostaje bez zmian w logice, a `DUPLICATE` oznacza już zaksięgowaną operację (bezpieczne ponowienie).

## Czego nie zmieniamy

- Wartości nagród, formuły i limity salda pozostają bez zmian.
- Przełącznik `cod_aura_kill_rewards` pozostaje domyślnie wyłączony.

## Testy wymagane przed wdrożeniem

- SQL (job `test-database`): ponowienie tego samego klucza zwraca `DUPLICATE`, nowa sesja nie koliduje ze starą.
- Logic: generowanie klucza z tym samym `death_seq` daje identyczny wynik.
- Serwer CS 1.6: restart pluginu w trakcie rundy. Odłożone do czasu dostępu do serwera.
