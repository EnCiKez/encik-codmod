#include <amxmodx>
#include <fun>
#include <cstrike>
#include <hamsandwich>
#include <fakemeta>
#include <cod_logic>
#include <cod_classes>
#include <cod_perks>

#define PLUGIN_NAME "COD MOD - Combat Engine"
#define PLUGIN_VERSION "1.1.0"
#define MAX_PLAYERS 32

public plugin_init()
{
    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, "EnCiK");
    // Jedyny hook pociskowy w projekcie: bonusy klas, headshoty i efekty 1/X.
    RegisterHam(Ham_TraceAttack, "player", "OnTraceAttack");
}

// Jedno miejsce rozlicza wszystkie pociskowe efekty.
// Najpierw skaluje zwykłe obrażenia, a jeśli 1/X zadziała, nadpisuje je
// wartością śmiertelną. Silnik nadal kończy standardową ścieżkę obrażeń i kill credit.
public OnTraceAttack(victim, attacker, Float:damage, Float:direction[3], trace, damagebits)
{
    if (victim < 1 || victim > MAX_PLAYERS || attacker < 1 || attacker > MAX_PLAYERS)
        return HAM_IGNORED;
    if (victim == attacker || !is_user_alive(victim) || !is_user_alive(attacker))
        return HAM_IGNORED;
    if (!COD_IsBulletDamage(damagebits))
        return HAM_IGNORED;

    new hitgroup = get_tr2(trace, TR_iHitgroup);
    new weapon = get_user_weapon(attacker);

    // Bonusy klasowe i headshotowe są liczone raz, na pojedynczym trafieniu.
    new damagePct = cod_classes_get_damage_pct(attacker, weapon, hitgroup);
    if (damagePct != 0)
        SetHamParamFloat(3, COD_ScaleDamage(damage, damagePct));

    // Efekt 1/X jest ograniczony do broni z aktywną konfiguracją.
    // Drużyna musi być prawidłowa i przeciwna; trafienia sojusznicze nie losują efektu.
    if (weapon != CSW_M4A1 && weapon != CSW_AWP)
        return HAM_IGNORED;
    new CsTeams:attackerTeam = cs_get_user_team(attacker);
    if ((attackerTeam != CS_TEAM_T && attackerTeam != CS_TEAM_CT)
        || attackerTeam == cs_get_user_team(victim))
        return HAM_IGNORED;

    new classChance = cod_classes_get_kill_chance(attacker, weapon);
    new perkChance = cod_perks_get_kill_chance(attacker, weapon);
    new denominator = COD_BestKillChance(classChance, perkChance);
    if (denominator < 1 || random_num(1, denominator) != 1)
        return HAM_IGNORED;

    // Liczymy w Float, aby uniknąć przepełnienia przy dużych pulach HP.
    // Zapas pokrywa pochłanianie obrażeń przez kevlar; próg skaluje się z HP/AP.
    new Float:lethalDamage = float(get_user_health(victim))
        + (float(get_user_armor(victim)) * 5.0) + 100.0;
    SetHamParamFloat(3, lethalDamage);

    return HAM_IGNORED;
}
