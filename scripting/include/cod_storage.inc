#if defined _cod_storage_included
    #endinput
#endif
#define _cod_storage_included

native cod_storage_is_loaded(id);
native cod_storage_get_aura(id);
native cod_storage_add_aura(id, amount, const reason[]);
native cod_storage_get_selected_class(id);
native cod_storage_set_pending_class(id, classId);
native cod_storage_commit_pending_class(id);
