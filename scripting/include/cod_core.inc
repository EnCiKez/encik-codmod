#if defined _cod_core_included
    #endinput
#endif
#define _cod_core_included

// Liczba dodatkowych skoków w powietrzu dla gracza.
// 0 = jeden skok (brak Double Jump), 1 = Double Jump, 2 = Triple Jump (VIP).
native cod_set_extra_jumps(id, count);
