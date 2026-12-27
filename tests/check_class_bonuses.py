#!/usr/bin/env python3
"""Sprawdza zgodność tabel bonusów w scripting/cod_classes.sma z configs/classes.json.

Test wymusza uczciwość deklaracji: każdy bonus z JSON musi być albo wdrożony
w kodzie (wartość w tabeli Pawn), albo jawnie wymieniony jako niewdrożony.
Nie pozwala oznaczyć bonusu jako działającego, jeśli tabela go nie obsługuje.
"""

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
JSON_PATH = ROOT / "configs" / "classes.json"
PAWN_PATH = ROOT / "scripting" / "cod_classes.sma"

# Bonusy wdrożone w kodzie: klucz JSON -> nazwa tabeli Pawn.
IMPLEMENTED = {
    "health_pct": "g_iClassHealthPct",
    "damage_pct": "g_iClassDamagePct",
    "speed_pct": "g_iClassSpeedPct",
    "headshot_damage_pct": "g_iClassHeadshotDmgPct",
    "weapon_damage_pct": "g_iClassWeaponDmgPct",
}

# Bonusy z JSON, które kod jeszcze nie obsługuje. Nie wolno ich oznaczać jako wdrożone.
NOT_IMPLEMENTED = {
    "armor_pct",  # zasada: 100 bazowych AP + procent; wdrożenie wstrzymane
    "damage_close_pct",
    "aura_kill_pct",
    "reload_pct",
    "scope_speed_pct",
    "headshot_aura_pct",
    "recoil_pct",
    "critical_chance_pct",
    "critical_damage_pct",
    "accuracy_pct",
    "assist_aura_pct",
    "armor_penetration_pct",
}

# Kolejność klas w Pawn musi odpowiadać JSON (plus GOAT na końcu).
CLASS_COUNT = 17


def parse_pawn_array(source, name):
    pattern = re.compile(
        r"new\s+(?:const\s+)?" + re.escape(name) + r"(?:\[[^\]]*\]\s*)+=\s*\{(.*?)\};",
        re.S,
    )
    match = pattern.search(source)
    if not match:
        raise SystemExit(f"Nie znaleziono tablicy {name} w {PAWN_PATH.name}")
    body = match.group(1)
    strings = re.findall(r'"([^"]*)"', body)
    if strings:
        return strings
    numbers = re.findall(r"-?\d+", body)
    return [int(n) for n in numbers]


def main():
    data = json.loads(JSON_PATH.read_text(encoding="utf-8"))
    source = PAWN_PATH.read_text(encoding="utf-8")

    classes = list(data["classes"]) + list(data.get("premium_classes", []))
    if len(classes) != CLASS_COUNT:
        raise SystemExit(f"Oczekiwano {CLASS_COUNT} klas w JSON, jest {len(classes)}")

    names = parse_pawn_array(source, "g_szClassNames")
    weapons = parse_pawn_array(source, "g_szClassWeapons")
    tables = {key: parse_pawn_array(source, table) for key, table in IMPLEMENTED.items()}

    errors = []

    for index, cls in enumerate(classes):
        label = cls["name"]

        if names[index] != label:
            errors.append(f"[{index}] nazwa: Pawn={names[index]!r}, JSON={label!r}")

        json_weapon = cls.get("weapon", "")
        if weapons[index] != json_weapon:
            errors.append(f"[{index}] broń: Pawn={weapons[index]!r}, JSON={json_weapon!r}")

        bonuses = cls.get("bonuses", {})

        for key in bonuses:
            if key not in IMPLEMENTED and key not in NOT_IMPLEMENTED:
                errors.append(f"[{label}] nieznany bonus {key!r}: dodaj go do IMPLEMENTED lub NOT_IMPLEMENTED")

        for key, table_name in IMPLEMENTED.items():
            expected = bonuses.get(key, 0)
            actual = tables[key][index]
            if actual != expected:
                errors.append(f"[{label}] {key}: tabela {table_name}={actual}, JSON={expected}")

    if errors:
        print("FAIL: niezgodności między JSON a kodem:")
        for line in errors:
            print("  - " + line)
        return 1

    implemented_count = sum(
        1 for cls in classes for key in cls.get("bonuses", {}) if key in IMPLEMENTED
    )
    not_implemented_count = sum(
        1 for cls in classes for key in cls.get("bonuses", {}) if key in NOT_IMPLEMENTED
    )
    print(
        f"OK: {len(classes)} klas zgodnych z JSON; "
        f"wdrożonych wpisów bonusów: {implemented_count}, niewdrożonych: {not_implemented_count}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
