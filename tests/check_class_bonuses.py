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
COMBAT_PATH = ROOT / "scripting" / "cod_combat.sma"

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


DOC_PATH = ROOT / "docs" / "class-bonus-status.md"
PROPOSALS_PATH = ROOT / "docs" / "class-bonus-proposals.md"


def strip_pawn_comments(source):
    """Usuwa komentarze // i /* */, żeby sprawdzać tylko kod wykonywany przez plugin."""
    source = re.sub(r"/\*.*?\*/", "", source, flags=re.S)
    return re.sub(r"//[^\n]*", "", source)


def check_consistency(data, source, combat_source, errors):
    """Kontrole spójności: JSON, klasy, centralny silnik walki i fundament klas."""
    code = strip_pawn_comments(source)
    combat_code = strip_pawn_comments(combat_source)

    # 1. Każdy bonus z JSON jest sklasyfikowany jako wdrożony albo niewdrożony (żadnego pominięcia).
    json_keys = {key for cls in data["classes"] + data.get("premium_classes", [])
                 for key in cls.get("bonuses", {})}
    classified = set(IMPLEMENTED) | NOT_IMPLEMENTED
    for key in sorted(json_keys - classified):
        errors.append(f"bonus {key!r} z JSON nie jest sklasyfikowany")
    for key in sorted(classified - json_keys):
        errors.append(f"bonus {key!r} w tabeli klasyfikacji nie występuje w JSON")

    # 2. Niewdrożone bonusy nie mają żadnego wpisu wykonywalnego w kodzie pluginu.
    for key in sorted(NOT_IMPLEMENTED):
        if re.search(r"\b" + re.escape(key) + r"\b", code):
            errors.append(f"bonus {key!r} jest oznaczony jako niewdrożony, ale występuje w kodzie")

    # 3. Wdrożone bonusy mają tabelę w kodzie (także w strukturze IMPLEMENTED).
    for key, table in IMPLEMENTED.items():
        if not re.search(r"new\s+(?:const\s+)?" + re.escape(table) + r"\b", code):
            errors.append(f"bonus {key!r} deklaruje tabelę {table}, której brak w kodzie")

    # 4. Dokumentacja opisuje każdy wpis i każdy status.
    if DOC_PATH.exists():
        doc = DOC_PATH.read_text(encoding="utf-8")
        rows = re.findall(r"^\| \d+ \|", doc, flags=re.M)
        total = sum(len(cls.get("bonuses", {})) for cls in data["classes"] + data.get("premium_classes", []))
        if len(rows) != total:
            errors.append(f"docs/class-bonus-status.md: {len(rows)} wierszy tabeli, a JSON ma {total} wpisów")
        for key in sorted(json_keys):
            if f"`{key}`" not in doc:
                errors.append(f"docs/class-bonus-status.md nie opisuje bonusu {key!r}")
    else:
        errors.append("brak docs/class-bonus-status.md")

    # 5. Fundament klas: wybór, aktywacja po respawnie, Double Jump, reset przy połączeniu.
    must = {
        "GOAT zablokowany do wyboru": r"classId\s*>=\s*PREMIUM_GOAT",
        "aktywna klasa z wybranej dopiero przy spawnie": r"g_iActiveClass\[id\]\s*=\s*g_iSelectedClass\[id\]",
        "Double Jump dla każdej klasy przy spawnie": r"cod_set_extra_jumps\(id,\s*1 \+ cod_perks_get_effect\(id, EFFECT_EXTRA_JUMP\)\)",
        "strip broni przy spawnie": r"strip_user_weapons\(id\)",
        "HP z tabeli klasy przy spawnie": r"g_iClassHealthPct\[classId\][\s\S]*?COD_HealthForPct\(COD_CapHealthPct\(healthPct\)\)[\s\S]*?set_user_health\(id,\s*g_iMaxHealth\[id\]\)",
        "reset klasy przy połączeniu": r"public client_putinserver\(id\)[\s\S]*?g_iActiveClass\[id\]\s*=\s*0",
        "reset klasy przy rozłączeniu": r"public client_disconnected\(id\)[\s\S]*?g_iActiveClass\[id\]\s*=\s*0",
        "reset prędkości przy spawnie": r"g_flSpeedApplied\[id\]\s*=\s*0\.0;\s*g_flSpeedBase\[id\]\s*=\s*0\.0;",
        "nóż bez headshota": r"COD_HeadshotBonusApplies\(hitgroup,\s*knife\)",
    }
    for label, pattern in must.items():
        if not re.search(pattern, code):
            errors.append(f"fundament klas: brak {label}")

    # Hook pociskowy jest celowo scentralizowany w cod_combat.sma, a nie w klasach.
    if not re.search(r"public OnTraceAttack[\s\S]*?COD_IsBulletDamage", combat_code):
        errors.append("fundament walki: brak centralnego hooka pociskowego w cod_combat.sma")

    # 6. Każda klasa z bronią ma nazwę broni zaczynającą się od weapon_ (lub pusty slot premium).
    for cls in data["classes"]:
        weapon = cls.get("weapon", "")
        if not weapon.startswith("weapon_"):
            errors.append(f"klasa {cls['name']}: nieprawidłowa nazwa broni {weapon!r}")


def main():
    data = json.loads(JSON_PATH.read_text(encoding="utf-8"))
    source = PAWN_PATH.read_text(encoding="utf-8")
    combat_source = COMBAT_PATH.read_text(encoding="utf-8")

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

    check_consistency(data, source, combat_source, errors)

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
