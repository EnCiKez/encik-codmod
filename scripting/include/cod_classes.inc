#if defined _cod_classes_included
    #endinput
#endif
#define _cod_classes_included

native cod_get_selected_class(id);
native cod_get_active_class(id);
// Maksymalne HP nadane przy ostatnim odrodzeniu.
native cod_classes_get_max_health(id);
native cod_set_selected_class(id, classId);
// Zwraca mianownik 1/X dla aktywnej klasy i broni; 0 oznacza brak efektu.
native cod_classes_get_kill_chance(id, weapon);
// Zwraca łączny procent obrażeń klasowych dla trafienia (broń + hitgroup).
native cod_classes_get_damage_pct(id, weapon, hitgroup);
