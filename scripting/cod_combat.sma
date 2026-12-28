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
#define DMG_EXPLOSIVE ((1 << 6) | (1 << 24))   // DMG_BLAST | DMG_HEGRENADE
#define DMG_HE (1 << 24)

public plugin_init()
{
    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, "EnCiK");
    // Jedyny hook pociskowy w projekcie: bonusy klas, headshoty i efekty 1/X.
    RegisterHam(Ham_TraceAttack, "player", "OnTraceAttack");
    // Obrażenia niepociskowe (granat, upadek).
    RegisterHam(Ham_TakeDamage, "player", "OnTakeDamage");
}

// Premie perkow zalezne od ofiary i broni (bez headshota).
PerkOffencePct(attacker, victim)
{
    new pct = cod_perks_get_effect(attacker, EFFECT_DAMAGE_PCT);
    new health = get_user_health(victim);
    new maxHealth = cod_classes_get_max_health(victim);

    if (COD_IsBelowHpPct(health, maxHealth, 30))
        pct += cod_perks_get_effect(attacker, EFFECT_LOW_HP_DAMAGE_PCT);
    if (COD_IsBelowHpPct(health, maxHealth, 20))
        pct += cod_perks_get_effect(attacker, EFFECT_LOW_TARGET_DAMAGE_PCT);
    if (cod_perks_is_nemesis(attacker, victim))
        pct += cod_perks_get_effect(attacker, EFFECT_REVENGE_DAMAGE_PCT);
    return pct;
}

public OnTakeDamage(victim, inflictor, attacker, Float:damage, damagebits)
{
    if (COD_IsBulletDamage(damagebits) || victim < 1 || victim > MAX_PLAYERS || !is_user_alive(victim))
        return HAM_IGNORED;

    new offence = 0;
    if (attacker >= 1 && attacker <= MAX_PLAYERS && attacker != victim && is_user_alive(attacker))
    {
        new bool:grenade = (damagebits & DMG_HE) != 0;
        offence = cod_classes_get_damage_pct(attacker, grenade ? CSW_HEGRENADE : CSW_KNIFE, 0)
            + PerkOffencePct(attacker, victim);
        if (grenade)
            offence += cod_perks_get_effect(attacker, EFFECT_GRENADE_DAMAGE_PCT);
        offence = COD_CapDamagePct(offence, false);
    }

    new reduction = cod_perks_get_effect(victim, EFFECT_DAMAGE_REDUCTION_PCT);
    if (damagebits & DMG_EXPLOSIVE)
        reduction += cod_perks_get_effect(victim, EFFECT_EXPLOSION_REDUCTION_PCT);
    reduction = COD_CapReductionPct(reduction);

    if (offence != 0 || reduction != 0)
        SetHamParamFloat(4, COD_ScaleDamage(COD_ScaleDamage(damage, offence), -reduction));
    return HAM_IGNORED;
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

    // Bonusy klas i perkow sumuja sie addytywnie, potem obowiazuje globalny limit.
    new clip, ammo;
    get_user_weapon(attacker, clip, ammo);
    new bool:headshot = COD_HeadshotBonusApplies(hitgroup, weapon == CSW_KNIFE);

    new offence = cod_classes_get_damage_pct(attacker, weapon, hitgroup)
        + PerkOffencePct(attacker, victim);
    if (headshot)
        offence += cod_perks_get_effect(attacker, EFFECT_HEADSHOT_DAMAGE_PCT);
    if (clip == 0 && weapon != CSW_KNIFE)
        offence += cod_perks_get_effect(attacker, EFFECT_LAST_BULLET_DAMAGE_PCT);
    offence = COD_CapDamagePct(offence, headshot);

    new reduction = COD_CapReductionPct(cod_perks_get_effect(victim, EFFECT_DAMAGE_REDUCTION_PCT));
    if (offence != 0 || reduction != 0)
        SetHamParamFloat(3, COD_ScaleDamage(COD_ScaleDamage(damage, offence), -reduction));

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
