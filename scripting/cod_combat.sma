#include <amxmodx>
#include <cstrike>
#include <hamsandwich>
#include <cod_logic>
#include <cod_classes>
#include <cod_perks>

#define PLUGIN_NAME "COD MOD - Combat Engine"
#define PLUGIN_VERSION "1.0.0"
#define MAX_PLAYERS 32

public plugin_init()
{
    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, "EnCiK");
    RegisterHam(Ham_TraceAttack, "player", "OnTraceAttack");
}

// Jeden hook dla wszystkich klas i perków. Szansa jest losowana tylko raz
// na kwalifikujące się trafienie, a śmierć przechodzi standardową ścieżką CS.
public OnTraceAttack(victim, attacker, Float:damage, Float:direction[3], trace, damagebits)
{
    if (victim < 1 || victim > MAX_PLAYERS || attacker < 1 || attacker > MAX_PLAYERS)
        return HAM_IGNORED;
    if (victim == attacker || !is_user_alive(victim) || !is_user_alive(attacker))
        return HAM_IGNORED;
    if (!(damagebits & (1 << 1))) // DMG_BULLET
        return HAM_IGNORED;
    if (cs_get_user_team(victim) == cs_get_user_team(attacker))
        return HAM_IGNORED;

    new weapon = get_user_weapon(attacker);
    if (weapon != CSW_M4A1 && weapon != CSW_AWP)
        return HAM_IGNORED;

    new classChance = cod_classes_get_kill_chance(attacker, weapon);
    new perkChance = cod_perks_get_kill_chance(attacker, weapon);
    new denominator = COD_BestKillChance(classChance, perkChance);
    if (denominator < 1 || random_num(1, denominator) != 1)
        return HAM_IGNORED;

    // Zapas na pochłonięcie obrażeń przez kevlar. Wartość zależy od aktualnego
    // HP/AP, więc mechanika działa również przy bardzo wysokich pulach HP.
    new health = get_user_health(victim);
    new armor = get_user_armor(victim);
    new Float:lethalDamage = float(health + (armor * 5) + 100);
    SetHamParamFloat(3, lethalDamage);

    return HAM_IGNORED;
}
