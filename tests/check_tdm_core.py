#!/usr/bin/env python3
"""Static regression checks for the continuous TDM lifecycle."""
from pathlib import Path
import re
import sys
source = (Path(__file__).resolve().parent.parent / "scripting" / "cod_core.sma").read_text(encoding="utf-8")
errors = []
def require(pattern, message):
    if not re.search(pattern, source, re.S):
        errors.append(message)
def forbid(pattern, message):
    if re.search(pattern, source, re.S):
        errors.append(message)
require(r'get_cvar_pointer\("mp_round_infinite"\)', "missing mp_round_infinite lookup")
require(r'set_pcvar_num\(g_pRoundInfinite,\s*1\)', "mp_round_infinite must be enabled")
require(r'bool:CanRespawnNow\(\)\s*\{\s*return\s*!g_bMapEnding;\s*\}', "respawn must remain enabled for the whole map")
require(r'public OnPlayerKilled[\s\S]*?if\s*\(CanRespawnNow\(\)\)[\s\S]*?set_task\(RESPAWN_DELAY', "death must schedule TDM respawn")
require(r'public TaskRespawn[\s\S]*?!CanRespawnNow\(\)', "respawn task must stop during plugin/map shutdown")
forbid(r'Round_End|OnRoundEnd|g_bRoundEnded', "round-end event must not disable TDM respawns")
require(r'public plugin_end\(\)[\s\S]*?g_bMapEnding\s*=\s*true', "plugin shutdown must stop pending respawns")
if errors:
    print("TDM lifecycle checks failed:")
    for error in errors: print(f"- {error}")
    sys.exit(1)
print("TDM lifecycle checks passed.")
