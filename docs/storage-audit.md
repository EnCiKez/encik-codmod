# Audyt cod_storage.sma (AURA, tożsamość, zapisy SQL)

Zakres: identyfikacja gracza, callbacki SQL, rozłączenie w trakcie zapytania, reconnect na tym samym slocie, błędy transakcji, ryzyko podwójnego zaliczenia.

## Ustalenia

1. Identyfikacja: profil ładowany tylko dla trwałego SteamID (`COD_IsPersistentSteamId`). LAN, BOT, HLTV i PENDING nie tworzą profilu. Naprawiono wcześniejsze porównania PENDING.
2. Callbacki SQL identyfikują gracza przez userid. Odpowiedź dla nieaktualnego połączenia jest ignorowana, więc reconnect na tym samym slocie nie przypisuje wyniku nowemu graczowi.
3. Zdarzenia przychodzące podczas ładowania profilu nie są zaliczane. To znana luka, do zamknięcia osobno.
4. Kolejka oczekujących transakcji jest w pamięci. Restart pluginu lub mapy ją kasuje.
5. Brak ścieżki ponowienia po błędzie w kodzie pluginu, więc podwójne zaliczenie przez retry nie występuje dziś. Ryzyko pojawia się przy ponowieniach dodanych później.
6. `operation_id` = `cod-<player_id>-<systime>-<licznik>`. Licznik zeruje się po restarcie. Kolizja w tej samej sekundzie spowoduje odpowiedź `DUPLICATE` i cichą utratę zaliczenia.
7. Odczyt salda do komórki ze znakiem 32-bit może się przepełnić przy dużych wartościach. Limit MVP to 2 147 483 647.

## Zalecenia

- Trwały, idempotentny `operation_id` (proposal w docs/aura-operation-id-proposal.md, do zatwierdzenia). Nie wdrażany bez zgody właściciela.
- Brak zmian w regułach ekonomii w tym audycie.
