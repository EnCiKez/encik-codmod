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
// Zapisane perki (identyfikatory z perks.json); pusty tekst = wolny slot.
native cod_storage_get_perk(id, slot, key[], len);
native cod_storage_set_perks(id, const perk1[], const perk2[], const perk3[]);
