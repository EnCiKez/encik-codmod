#if defined _cod_classes_included
    #endinput
#endif
#define _cod_classes_included

// Klasa wybrana w menu (zmiana zacznie obowiązywać po respawnie). -1 dla nieprawidłowego gracza.
native cod_get_selected_class(id);

// Klasa aktywna, czyli ta, której efekty działają w tej chwili. -1 dla nieprawidłowego gracza.
native cod_get_active_class(id);

// Ustawia klasę wybraną. Zwraca 1 przy sukcesie, 0 dla nieprawidłowej klasy lub gracza.
native cod_set_selected_class(id, classId);
