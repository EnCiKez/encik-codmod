#if defined _cod_perks_included
    #endinput
#endif
#define _cod_perks_included

#include <cod_perks_data>

// Zwraca mianownik 1/X dla aktywnego perku i broni; 0 oznacza brak efektu.
native cod_perks_get_kill_chance(id, weapon);
// Suma wartosci aktywnych perkow o danym efekcie (EFFECT_*).
native cod_perks_get_effect(id, effect);
// Suma kar do maksymalnego HP z aktywnych perkow.
native cod_perks_get_hp_penalty(id);
// Wywolywane przez cod_classes przy odrodzeniu: aktywuje wybrane perki.
native cod_perks_on_spawn(id);
// Czy atakujacy ma premie "zemsta" przeciwko ofierze.
native cod_perks_is_nemesis(attacker, victim);
