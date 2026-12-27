# Audyt identyfikacji graczy (SteamID / authid)

Status: audyt. Zasady identyfikacji w kodzie zmieniono tylko tam, gdzie opisano konsekwencje poniżej.

## Źródło formatów

Źródło: ReHLDS `rehlds/engine/sv_main.cpp`, funkcja `SV_GetIDString` (rewizja `REHLDS_REV`, klon z GitHub, sprawdzony w tym audycie). Dodatkowo `SV_GetClientIDString` i `host_cmd.cpp` (status, BOT).

| Wartość zwracana przez silnik | Warunek | Trwała? | Obsługa w MOD |
|---|---|---|---|
| `STEAM_X:Y:Z` | typ STEAM, ma SteamID | tak | akceptowana (profil) |
| `STEAM_ID_LAN` | typ STEAM, `sv_lan != 0` | nie | odrzucana |
| `STEAM_ID_PENDING` | typ STEAM, brak SteamID (jeszcze nieuwierzytelniony) | nie | odrzucana |
| `VALVE_X:Y:Z` | typ VALVE (identyfikator spoza Steam, z sieci Valve) | tak | odrzucana (decyzja, patrz niżej) |
| `VALVE_ID_LAN` / `VALVE_ID_PENDING` | typ VALVE w LAN / przed uwierzytelnieniem | nie | odrzucana |
| `VALVE_ID_LOOPBACK` | klient loopback (host listen-serwera) | nie | odrzucana |
| `HLTV` | typ LOCAL (HLTV) | nie | odrzucana |
| `BOT` | `fakeclient` (host_cmd.cpp: status) | nie | odrzucana |
| `UNKNOWN` | inny typ | nie | odrzucana |

Konsekwencja dla zapisu do bazy: `steamid` w `cod_players` to `VARCHAR(35)`, co mieści każdy poprawny format `STEAM_X:Y:Z` (Z to `uint32`, maks. 10 cyfr).

## Pełny format STEAM (nie tylko prefiks)

Silnik formatuje `"STEAM_%u:%u:%u"` z: instancją (`m_SteamInstanceID`), bitem parzystości (`High32bits`, wartość 0 lub 1) i numerem konta (`Low32bits`, `uint32`). Stąd kanoniczny format:

- `STEAM_` + `X` gdzie X ∈ {0, 1},
- `:` + `Y` gdzie Y ∈ {0, 1},
- `:` + `Z` gdzie Z: 1–10 cyfr, bez wiodącego zera, Z ≠ 0, Z ≤ 4294967295.

Dlaczego kanoniczny: `STEAM_0:1:0123` i `STEAM_0:1:123` to to samo konto. Bez wymuszenia postaci kanonicznej jeden gracz mógłby mieć dwa profile.

Poprzednia reguła akceptowała dowolny prefiks `STEAM_`. Nowa reguła odrzuca niepełne i nieprawidłowe wartości (np. `STEAM_0:1:` i `STEAM_0:1:4294967296`). Zmiana wpływa tylko na identyfikatory spoza formatu silnika, więc nie ma danych produkcyjnych do migracji.

## VALVE_ — czy może być trwałym identyfikatorem?

Technicznie tak: `VALVE_X:Y:Z` jest budowany z numeru konta tak samo jak `STEAM_` i nie zmienia się między połączeniami. Nie został jednak zatwierdzony jako źródło profilu, ponieważ:

1. ten sam człowiek może mieć konto Steam (`STEAM_`) i identyfikator VALVE (`VALVE_`), czyli dwa różne klucze profilu,
2. nie wiemy, jak często serwery spotykają klientów VALVE w praktyce.

Decyzja dla właściciela: (a) zostawić odrzucanie (stan obecny, bezpieczniejszy), albo (b) zaakceptować `VALVE_` jako osobną przestrzeń kluczy z ryzykiem podwójnych profili. Do czasu decyzji kod odrzuca `VALVE_`.

## Odrzucane wartości (test logic)

`STEAM_ID_LAN`, `STEAM_ID_PENDING`, `VALVE_*`, `VALVE_ID_LOOPBACK`, `HLTV`, `BOT`, `UNKNOWN`, pusty łańcuch, małe litery (`steam_0:1:1`), spacja na końcu, dodatkowy segment, zła instancja (`STEAM_2:...`), zły bit (`STEAM_0:2:...`), brak numeru konta, wiodące zero, Z = 0, Z > 4294967295, znaki niecyfrowe.

## Callbacki

Patrz `docs/storage-audit.md` (sekcja „Sesja callbacków”).
