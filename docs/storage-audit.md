# Audyt cod_storage.sma (AURA, tożsamość, zapisy SQL)

Zakres: identyfikacja gracza, callbacki SQL, rozłączenie w trakcie zapytania, reconnect na tym samym slocie, błędy transakcji, ryzyko podwójnego zaliczenia i przypisania salda.

## Stan przed zmianą (commit 4e32cef)

1. Callbacki identyfikowały gracza tylko przez `userid`. Brak sprawdzenia sesji ani authid.
2. `OnWalletEnsured` i `OnPlayerEnsured` odczytywały authid ponownie z gracza w chwili callbacku, a nie z zapytania.
3. Zdarzenia podczas ładowania profilu są tracone (opisane w `docs/event-queue-design.md`).
4. Kolejka transakcji jest w pamięci i zostaje wyczyszczona przy zakończeniu pluginu lub zmianie mapy.
5. `operation_id` = `cod-<player_id>-<systime>-<licznik>`: licznik zeruje się po restarcie, a kolizja w tej samej sekundzie daje `DUPLICATE` i cichą utratę zaliczenia (szczegóły: `docs/aura-operation-id-proposal.md`).
6. Odczyt salda do komórki 32-bit ze znakiem: przepełnienie przy dużych wartościach (limit MVP 2 147 483 647).

## Sesja callbacków (zmiana w tym commicie)

- Każdy slot dostaje identyfikator sesji (`g_iSession`, globalny licznik `g_iSessionCounter` przez `COD_NextSession`) oraz zapisany authid (`g_sSessionAuth`). Sesja powstaje w `EnsureSession` (przy autoryzacji lub przy ładowaniu profilu).
- Każdy callback dostaje w `data` parę `userid, sesja`. `GetSessionSlot` zwraca slot tylko wtedy, gdy `COD_SessionIsCurrent` potwierdza: ta sama sesja, gracz połączony i ten sam authid. W przeciwnym razie zwraca 0 i callback nic nie zmienia.
- Dalsze zapytania budowane są z `g_sSessionAuth`, a nie z ponownego odczytu gracza.
- `OnAuraTransaction` dla nieaktualnej sesji zapisuje tylko wpis do logu. Saldo w bazie zapisane jest przy `player_id` z chwili kolejkowania, więc nie trafia do innego gracza.
- `ResetPlayerData` kasuje sesję przy rozłączeniu, więc późny callback starego połączenia nie trafia do nowego połączenia na tym samym slocie.

## Scenariusze (pokryte logiką w `test_callbacks.sma`, połączenie z pluginem wymaga serwera)

| Scenariusz | Oczekiwane zachowanie | Pokrycie |
|---|---|---|
| Rozłączenie po `OnPlayerEnsured` | kolejny etap nie startuje | `COD_SessionIsCurrent(0, …)` odrzuca |
| Rozłączenie po `OnWalletEnsured` | `OnProfileLoaded` nic nie zapisuje | `COD_SessionIsCurrent(0, …)` |
| Rozłączenie w trakcie `OnProfileLoaded` | brak zapisu `g_iPlayerId` | j.w. |
| Reconnect na tym samym slocie | stary callback odrzucony, nowa sesja ładuje profil | `COD_SessionIsCurrent(8, 7, …)` |
| Stary userid | odrzucony | `COD_SessionIsCurrent(5, 6, …)` |
| Inny gracz w slocie (ta sama sesja, inny authid) | odrzucony | `COD_SessionIsCurrent(…, false)` |
| Błąd SQL w etapie | ładowanie zakończone, flaga ładowania zdjęta tylko dla bieżącej sesji | logika w pluginie, bez testu jednostkowego |
| Ponowienie zapytania | nie zaimplementowane; ponowienie wymaga `operation_id` (propozycja) | — |

## Znane ograniczenia

- Warstwa natywów (`GetSessionSlot`, callbacki, `get_user_*`) nie jest testowana jednostkowo. Testy obejmują logikę decyzji. Pełne zachowanie wymaga serwera CS 1.6 i bazy, które nie były dostępne podczas tego audytu.
- Kompilacja pluginu lokalnie nie jest możliwa (nagłówki AMXX wymagają kompilatora AMXX). Sprawdza ją job `compile` w CI.
