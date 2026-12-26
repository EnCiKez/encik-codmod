# Konfiguracja

W tym katalogu przechowujemy bezpieczne, opisane przykłady konfiguracji serwera i pluginów.

## MySQL / SQLx
- Przykładowe ustawienia znajdują się w sql.cfg.example.
- Skopiuj plik do lokalnego sql.cfg, wpisz dane dostępowe i załaduj go z server.cfg.
- Lokalny sql.cfg nie może być dodawany do repozytorium.
- Użytkownik MySQL powinien mieć dostęp wyłącznie do bazy COD MOD i tylko wymagane uprawnienia.

Nie zapisujemy tutaj produkcyjnych haseł, danych RCON, kluczy prywatnych ani sekretów serwera. W przykładach stosujemy wartości zastępcze, a lokalne pliki z sekretami przechowujemy poza repozytorium.

Nie wymyślamy wartości liczbowych mechanik. Ustawienie dodajemy dopiero po zatwierdzeniu jego działania i wartości domyślnej w specyfikacji projektu.