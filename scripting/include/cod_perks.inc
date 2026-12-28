#if defined _cod_perks_included
    #endinput
#endif
#define _cod_perks_included

// Zwraca mianownik 1/X dla aktywnego perku i broni; 0 oznacza brak efektu.
native cod_perks_get_kill_chance(id, weapon);
