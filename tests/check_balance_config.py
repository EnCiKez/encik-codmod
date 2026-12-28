#!/usr/bin/env python3
"""Waliduje bazowy profil balansu klas i perkow COD MOD by EnCiK."""
import json
import subprocess
import sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
CLASSES = json.loads((ROOT / "configs/classes.json").read_text(encoding="utf-8"))
PERKS = json.loads((ROOT / "configs/perks.json").read_text(encoding="utf-8"))
EXPECTED_CAPS = {
    "damage_pct": 25,
    "headshot_damage_pct": 30,
    "speed_pct": 12,
    "bonus_health_pct": 20,
    "damage_reduction_pct": 25,
    "reload_pct": 20,
    "critical_chance_pct": 10,
    "lifesteal_pct": 5,
    "aura_bonus_pct": 25,
    "drop_chance_pct": 10,
    "fire_rate_pct": 10
}
def main():
    errors = []
    generator = ROOT / "tools" / "gen_perks.py"
    if subprocess.run([sys.executable, str(generator), "--check"]).returncode != 0:
        errors.append("cod_perks_data.inc niezgodny z perks.json")
    if len(CLASSES["classes"]) != 16: errors.append("Katalog musi zawierac 16 klas startowych.")
    ids = [p["id"] for p in PERKS["perks"]]
    if len(ids) != 60: errors.append(f"Oczekiwano 60 perkow, jest {len(ids)}.")
    if len(ids) != len(set(ids)): errors.append("Identyfikatory perkow nie sa unikalne.")
    goat = next((c for c in CLASSES.get("premium_classes", []) if c["id"] == "goat"), None)
    if not goat or goat["bonuses"] != {"damage_pct": 10, "health_pct": 10, "headshot_damage_pct": 5}:
        errors.append("GOAT nie odpowiada profilowi TDM v1.")
    sigma = next((c for c in CLASSES["classes"] if c["id"] == "sigma_male"), {})
    six_seven = next((c for c in CLASSES["classes"] if c["id"] == "six_seven"), {})
    if sigma.get("effects", {}).get("instant_kill_chance") != {"denominator": 15, "weapon": "weapon_awp"}:
        errors.append("SIGMA MALE musi miec AWP 1/15.")
    if six_seven.get("effects", {}).get("instant_kill_chance") != {"denominator": 20, "weapon": "weapon_m4a1"}:
        errors.append("SIX SEVEN musi miec M4A1 1/20.")
    combat_source = (ROOT / "scripting/cod_combat.sma").read_text(encoding="utf-8")
    classes_source = (ROOT / "scripting/cod_classes.sma").read_text(encoding="utf-8")
    classes_api = (ROOT / "scripting/include/cod_classes.inc").read_text(encoding="utf-8")
    if combat_source.count('RegisterHam(Ham_TraceAttack') != 1:
        errors.append("Silnik walki musi rejestrowac dokladnie jeden hook Ham_TraceAttack.")
    if 'RegisterHam(Ham_TraceAttack' in classes_source or 'public OnTraceAttack(' in classes_source:
        errors.append("cod_classes nie moze dublowac hooka pociskowego silnika walki.")
    if 'cod_classes_get_damage_pct' not in combat_source or 'cod_classes_get_damage_pct' not in classes_api:
        errors.append("Silnik walki musi pobierac bonus obrazen klas przez natyw.")
    if 'float(get_user_health(victim))' not in combat_source or 'float(get_user_armor(victim))' not in combat_source:
        errors.append("Instant kill musi obliczac prog obrazen w Float dla wysokiego HP/AP.")
    profile = PERKS.get("balance_profile", {})
    if profile.get("id") != "encik_tdm_v1": errors.append("Brak profilu encik_tdm_v1.")
    if profile.get("status") != "target_caps_not_yet_enforced_by_runtime": errors.append("Nieprawidlowy status limitow runtime.")
    if profile.get("stacking") != "additive": errors.append("Bonusy musza byc sumowane addytywnie.")
    if profile.get("caps") != EXPECTED_CAPS: errors.append("Limity nie zgadzaja sie z TDM v1.")
    effects = [p.get("effect", {}).get("type") for p in PERKS["perks"]]
    if effects.count("instant_kill_chance") < 2: errors.append("Brak co najmniej dwoch perkow z mechanika 1/X.")
    for p in PERKS["perks"]:
        effect = p.get("effect", {})
        if effect.get("type") == "instant_kill_chance":
            if effect.get("weapon") not in {"weapon_m4a1", "weapon_awp"}: errors.append(f"Nieobslugiwana bron efektu 1/X: {p['id']}.")
            if not isinstance(effect.get("value"), int) or not 1 <= effect["value"] <= 100: errors.append(f"Nieprawidlowy mianownik 1/X: {p['id']}.")
        if "boss" in p["id"].lower() or "boss" in effect.get("type", "").lower(): errors.append(f"Pozostala mechanika bossa: {p['id']}.")
        if not isinstance(p.get("effect", {}).get("value"), (int, float)): errors.append(f"Nieprawidlowa wartosc: {p['id']}.")
        if p.get("duplicate_policy") != "discard": errors.append(f"Niezgodna polityka duplikatow: {p['id']}.")
    if errors:
        print("FAIL: bledy konfiguracji balansu:")
        for e in errors: print(" - " + e)
        return 1
    print("OK: 16 klas, 60 unikalnych perkow, GOAT i profil balansu TDM v1.")
    print("OK: mechaniki 1/X sa skonfigurowane; runtime musi jeszcze egzekwowac ich aktywacje.")
    print("UWAGA: limity sa specyfikacja docelowa; runtime musi je jeszcze egzekwowac.")
    return 0
if __name__ == "__main__": raise SystemExit(main())
