#!/usr/bin/env python3
"""Static regression checks for persistent class selection and respawn activation."""
from pathlib import Path
import re
import sys
ROOT = Path(__file__).resolve().parent.parent
storage = (ROOT / "scripting/cod_storage.sma").read_text(encoding="utf-8")
classes = (ROOT / "scripting/cod_classes.sma").read_text(encoding="utf-8")
migration = (ROOT / "data/migrations/003_classes_perks_inventory.sql").read_text(encoding="utf-8")
include = (ROOT / "scripting/include/cod_storage.inc").read_text(encoding="utf-8")
errors = []
def require(source, pattern, message):
    if not re.search(pattern, source, re.S):
        errors.append(message)
require(migration, r"active_class_id\s+VARCHAR\(40\).*?pending_class_id\s+VARCHAR\(40\)\s+NULL", "loadout schema must store active and pending class")
require(storage, r"INSERT IGNORE INTO cod_player_loadouts \(player_id\)", "profile creation must ensure loadout row")
require(storage, r"SELECT p\.player_id, w\.aura, l\.active_class_id, l\.pending_class_id", "profile load must fetch both class states")
require(storage, r"SQL_IsNull\(query,\s*3\)", "NULL pending class must be handled")
require(storage, r"public Native_SetPendingClass[\s\S]*?UPDATE cod_player_loadouts SET pending_class_id", "class choice must persist as pending")
require(storage, r"public Native_CommitPendingClass[\s\S]*?active_class_id = pending_class_id, pending_class_id = NULL", "spawn must promote pending class")
require(storage, r"GetSessionSlot\(data\)", "callbacks must validate session")
require(include, r"native cod_storage_get_selected_class\(id\)", "storage API selected-class native missing")
require(include, r"native cod_storage_set_pending_class\(id,\s*classId\)", "storage API pending-class native missing")
require(include, r"native cod_storage_commit_pending_class\(id\)", "storage API commit native missing")
require(classes, r"#include <cod_storage>", "class plugin must include storage API")
require(classes, r"cod_storage_set_pending_class\(id,\s*classId\)", "selection must persist")
require(classes, r"cod_storage_get_selected_class\(id\)", "spawn must restore selected class")
require(classes, r"cod_storage_commit_pending_class\(id\)", "spawn must commit pending class")
require(classes, r"g_iActiveClass\[id\]\s*=\s*g_iSelectedClass\[id\]", "class activates on respawn")
if errors:
    print("Class persistence checks failed:")
    for item in errors: print("- " + item)
    sys.exit(1)
print("Class persistence checks passed.")
