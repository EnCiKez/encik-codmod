# Audyt fundamentu klas

Zakres: wybór klasy, aktywacja po respawnie, broń, HP, obrażenia, prędkość, Double Jump, rozłączenie, ponowne połączenie, śmierć i zmiana klasy.

Metoda: analiza kodu `scripting/cod_classes.sma` i `scripting/cod_core.sma` oraz automatyczna kontrola w `tests/check_class_bonuses.py` (sekcja „fundament klas”). Kontrola sprawdza obecność zabezpieczeń w kodzie, nie ich działanie w grze.

## Etykiety wyników

- **Runner Pawn** — test wykonywany przez `tests/run_logic_tests.sh` w CI (czysta logika).
- **Kompilacja** — pluginy kompilują się kompilatorem AMX Mod X 1.10 w CI.
- **Kontrola statyczna** — wykrywa brak zabezpieczenia w kodzie (`check_class_bonuses.py`), nie potwierdza działania.
- **Wymaga serwera CS 1.6** — nie wykonane; odłożone do dostępu do komputera.

## Wybór klasy

| Obszar | Stan | Dowód |
|---|---|---|
| GOAT nie może być wybrany | OK | Kontrola statyczna; `SetSelectedClass` odrzuca `classId >= PREMIUM_GOAT` |
| Klasy 0–15 są dostępne od początku | OK | Menu wyświetla 16 klas startowych; kontrola liczby klas w JSON |
| Ujemny lub zbyt duży numer klasy | OK | `SetSelectedClass` odrzuca wartości poza zakresem (kontrola statyczna) |
| Natywy `cod_set_selected_class` z nieprawidłowym graczem | OK | `NativeSetSelectedClass` sprawdza zakres i `is_user_connected` |

## Aktywacja po respawnie

| Obszar | Stan | Dowód |
|---|---|---|
| Zmiana klasy w menu nie zmienia klasy aktywnej | OK | Oddzielne `g_iSelectedClass` i `g_iActiveClass`; kontrola statyczna |
| Klasa aktywna ustawiana tylko w `OnPlayerSpawn` | OK | `g_iActiveClass[id] = g_iSelectedClass[id]` w `OnPlayerSpawn` |
| Spawn martwego gracza nie aktywuje klasy | OK | `OnPlayerSpawn` zaczyna od `is_user_alive` |

## Broń, HP, prędkość, Double Jump

| Obszar | Stan | Dowód |
|---|---|---|
| Broń klasy po respawnie, poprzednia broń usuwana | OK w kodzie | `strip_user_weapons` + `give_item`; zgodność nazw z JSON sprawdza kontrola |
| HP z tabeli klasy przy spawnie | Wymaga serwera | `set_user_health(COD_HealthForPct)`; formuła w testach runnera |
| Prędkość bez kumulacji i reset przy spawnie | OK logika / wymaga serwera | Testy `COD_ComputeMaxSpeed` w runnerze; reset w `OnPlayerSpawn` |
| Double Jump dla każdej klasy | OK w kodzie | `cod_set_extra_jumps(id, 1)` przy spawnie; logika `COD_CanExtraJump` w runnerze |
| Licznik skoków zerowany na ziemi i przy spawnie | OK w kodzie | `OnPlayerPreThink` (core) i `OnPlayerSpawn` (core) |

Zależność: `cod_classes.amxx` wywołuje natyw z `cod_core.amxx`, więc core musi być załadowany pierwszy (`scripting/README.md`).

## Rozłączenie, ponowne połączenie, śmierć, zmiana klasy

| Scenariusz | Stan w kodzie | Uwagi |
|---|---|---|
| Rozłączenie | Czyszczone: klasa wybrana, aktywna, prędkość, skoki, zadania odrodzenia i przydziału | Kontrola statyczna sprawdza reset klasy przy `client_disconnected` |
| Ponowne połączenie na tym samym slocie | Czyszczone przy `client_putinserver` i przy rozłączeniu | Brak przeniesienia stanu między sesjami (zgodne z tym, że klasy nie są jeszcze zapisywane) |
| Śmierć | Aktywna klasa zostaje do następnego spawnu; obrażenia ignorują martwych atakujących (`is_user_alive`) | Zmiana klasy po śmierci działa od następnego respawnu |
| Zmiana klasy w trakcie życia | Tylko `g_iSelectedClass`; efekty działają dalej do respawnu | Zgodne z wymaganiem |
| Odrodzenie po zmianie klasy | Nowa klasa aktywowana w `OnPlayerSpawn` | Prędkość i skoki resetowane |

## Znalezione problemy

Podczas audytu nie znaleziono nowych błędów w kodzie fundamentu poza tymi już poprawionymi:

- Nóż dostawał bonus headshota (poprawione w `0e8870b`).
- Flaga headshota była błędna przy śrucie (poprawione w `0bf30c1`).

Do rozstrzygnięcia (bez zmian w kodzie):

- `g_iActiveClass` nie jest zerowane przy śmierci. Jest to nieszkodliwe, bo wszystkie ścieżki obrażeń i prędkości sprawdzają, czy gracz żyje, ale warto to wiedzieć przy dalszych zmianach.
- Menu wyboru klasy ma polskie znaki zapisane bez diakrytyki (`klase`, `wybierz klase`). To tylko kosmetyka.
- Perk Meme Armor (`cod_perks.sma`) dodaje HP po respawnie. Nie został przeanalizowany pod kątem kumulacji z bonusami klasowymi; to zadanie na etap perków.

## Czego ten audyt nie potwierdza

- Działanie w grze: HP, prędkość, skoki, obrażenia i broń wymagają serwera CS 1.6.
- Zachowanie `OnTraceAttack` i `OnTakeDamage` z silnikiem (wyniki analizy źródeł ReGameDLL, nie testu).
