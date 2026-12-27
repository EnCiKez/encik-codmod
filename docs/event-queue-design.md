# Projekt: kolejka zdarzeń zabójstw podczas ładowania profilu

Status: PROJEKT. Nie wdrożony. Logika decyzji jest przetestowana (`tests/logic/test_callbacks.sma`, `COD_EventAction`). Plugin nadal odrzuca zdarzenia bez załadowanego profilu, a przełącznik `cod_aura_kill_rewards` jest domyślnie wyłączony.

## Problem

`Event_DeathMsg` zalicza zabójstwo tylko wtedy, gdy profil zabójcy jest załadowany (`g_bProfileLoaded`). Zabójstwo w czasie ładowania profilu (kilka zapytań SQL po połączeniu) jest tracone. Ten sam problem występuje, gdy zabójca rozłączy się przed załadowaniem profilu. Wymagania: zdarzenie nie może zginąć, nie może trafić do innego gracza, a musi przetrwać rozłączenie, restart i zmianę mapy.

## Kolejka w pamięci (etap 1, bez zmiany schematu)

- Decyzja (`COD_EventAction`):
  - zabójca nie jest połączony → `DROP_NO_OWNER` z logiem (nie ma komu przypisać),
  - profil załadowany → `CREDIT` (od razu),
  - profil nie załadowany, kolejka poniżej limitu → `QUEUE`,
  - kolejka pełna → `DROP_FULL` z logiem.
- Kolejka trzyma wpisy kluczem **authid**, a nie slotem, więc po reconnect na innym slocie wpis trafia do właściwego gracza.
- Flush następuje po `OnProfileLoaded` dla tej samej sesji (`COD_SessionIsCurrent`). Każdy wpis dostaje `operation_id` zbudowany z klucza zgonu (patrz `docs/aura-operation-id-proposal.md`).
- Limit: 16 wpisów na authid. Przekroczenie jest jawnie logowane (`DROP_FULL`).

Ograniczenie etapu 1: kolejka żyje w pamięci, więc restart pluginu lub zmiana mapy kasuje zdarzenia w toku. To nie spełnia wymagania „nie mogą ginąć”. Dlatego etap 1 nie jest pełnym rozwiązaniem.

## Trwała kolejka w bazie (etap 2, wymaga migracji 004 i zgody)

Patrz `docs/proposals/004_aura_outbox.sql` (nieuruchomiona propozycja).

- Zgon jest zapisywany do `cod_aura_outbox` z kluczem `death_key` (unikalnym) i `steamid` zabójcy, zanim zostanie zaksięgowany. Zapis nie wymaga `player_id`.
- Księgowanie odbywa się przy ładowaniu profilu tego SteamID: nieprzetworzone wiersze są przenoszone przez `cod_apply_aura_transaction` z `operation_id = death_key`, a potem oznaczane `applied_at`.
- Rozłączenie: wiersz zostaje w bazie i zostanie zaksięgowany przy następnym połączeniu z tym SteamID.
- Restart i zmiana mapy: nic nie ginie, bo kolejka jest w bazie.
- Równoległość: wiersze jednego SteamID przetwarzane pod `SELECT ... FOR UPDATE`. Podwójne przetworzenie blokuje unikalny `operation_id` (`DUPLICATE` oznacza „już zaksięgowane”).

## Niezmienione zasady

- Wartości nagród, formuły, limity salda i przełącznik `cod_aura_kill_rewards` (domyślnie 0) pozostają bez zmian. Ten projekt nie zmienia, ile AURY się przyznaje, tylko jak nie zgubić zdarzenia, które już zostało uznane.

## Testy

- Logika (wykonane): decyzja `COD_EventAction` dla rozłączonego zabójcy, załadowanego profilu, kolejki poniżej i powyżej limitu oraz pełnej kolejki.
- Logika (do dopisania przy wdrożeniu etapu 1): flush tylko dla bieżącej sesji i dopasowania authid.
- SQL (do dopisania przy etapie 2): ponowne przetworzenie tego samego `death_key` nie daje drugiego zaliczenia; wiersz z `applied_at` nie jest przetwarzany ponownie.
- Serwer CS 1.6: rozłączenie w trakcie ładowania, restart serwera i zmiana mapy. NIE wykonane (wymagają serwera i dostępu do komputera).
