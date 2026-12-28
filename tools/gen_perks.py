#!/usr/bin/env python3
"""Generuje scripting/include/cod_perks_data.inc z configs/perks.json.

Do menu trafiaja tylko perki z jednoznaczna mechanika, wymienione w IMPLEMENTED.
Uzycie: gen_perks.py          zapisuje plik
        gen_perks.py --check  konczy sie kodem 1, gdy plik jest nieaktualny
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "scripting" / "include" / "cod_perks_data.inc"

IMPLEMENTED = [
    "glass_cannon", "head_hunter", "executioner", "last_bullet", "revenge", "finisher",
    "iron_skin", "stubborn", "blast_padding", "phoenix", "quick_feet", "lightweight",
    "double_jump_plus", "m4a1_execution", "awp_execution", "grenadier",
]
EFFECTS = [
    "damage_pct", "headshot_damage_pct", "low_hp_damage_pct", "last_bullet_damage_pct",
    "revenge_damage_pct", "low_target_damage_pct", "health_pct", "damage_reduction_pct",
    "explosion_reduction_pct", "respawn_health_pct", "speed_pct", "extra_jump",
    "instant_kill_chance", "grenade_damage_pct",
]
# Kary HP zapisane w perks.json tylko w opisie perku.
HP_PENALTY = {"glass_cannon": 4, "lightweight": 5}
WEAPONS = {"": "0", "weapon_m4a1": "CSW_M4A1", "weapon_awp": "CSW_AWP"}


def render():
    perks = {p["id"]: p for p in json.loads((ROOT / "configs/perks.json").read_text(encoding="utf-8"))["perks"]}
    chosen = [perks[i] for i in IMPLEMENTED]

    def table(name, values):
        return f"stock const {name}[PERK_COUNT] = {{ {', '.join(values)} }};"

    lines = [
        "// PLIK GENEROWANY przez tools/gen_perks.py z configs/perks.json. Nie edytowac recznie.",
        "#if defined _cod_perks_data_included", "    #endinput", "#endif",
        "#define _cod_perks_data_included", "",
        f"#define PERK_COUNT {len(chosen)}", "",
    ]
    lines += [f"#define EFFECT_{name.upper()} {index}" for index, name in enumerate(EFFECTS)]
    for name, key, size in (("g_szPerkIds", "id", 48), ("g_szPerkNames", "name", 32)):
        lines += ["", f"stock const {name}[PERK_COUNT][{size}] = {{"]
        lines += [f'    "{p[key]}",' for p in chosen[:-1]] + [f'    "{chosen[-1][key]}"', "};"]
    lines += [
        "",
        table("g_iPerkEffect", ["EFFECT_" + p["effect"]["type"].upper() for p in chosen]),
        table("g_iPerkValue", [str(p["effect"]["value"]) for p in chosen]),
        table("g_iPerkHpPenalty", [str(HP_PENALTY.get(p["id"], 0)) for p in chosen]),
        table("g_iPerkWeapon", [WEAPONS[p["effect"].get("weapon", "")] for p in chosen]),
        "",
    ]
    return "\n".join(lines)


def main():
    content = render()
    if "--check" in sys.argv:
        if not OUT.exists() or OUT.read_text(encoding="utf-8") != content:
            print("FAIL: cod_perks_data.inc jest nieaktualny, uruchom tools/gen_perks.py")
            return 1
        print(f"OK: cod_perks_data.inc zgodny z perks.json ({len(IMPLEMENTED)} perkow)")
        return 0
    OUT.write_text(content, encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
