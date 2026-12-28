// PLIK GENEROWANY przez tools/gen_perks.py z configs/perks.json. Nie edytowac recznie.
#if defined _cod_perks_data_included
    #endinput
#endif
#define _cod_perks_data_included

#define PERK_COUNT 16

#define EFFECT_DAMAGE_PCT 0
#define EFFECT_HEADSHOT_DAMAGE_PCT 1
#define EFFECT_LOW_HP_DAMAGE_PCT 2
#define EFFECT_LAST_BULLET_DAMAGE_PCT 3
#define EFFECT_REVENGE_DAMAGE_PCT 4
#define EFFECT_LOW_TARGET_DAMAGE_PCT 5
#define EFFECT_HEALTH_PCT 6
#define EFFECT_DAMAGE_REDUCTION_PCT 7
#define EFFECT_EXPLOSION_REDUCTION_PCT 8
#define EFFECT_RESPAWN_HEALTH_PCT 9
#define EFFECT_SPEED_PCT 10
#define EFFECT_EXTRA_JUMP 11
#define EFFECT_INSTANT_KILL_CHANCE 12
#define EFFECT_GRENADE_DAMAGE_PCT 13

stock const g_szPerkIds[PERK_COUNT][48] = {
    "glass_cannon",
    "head_hunter",
    "executioner",
    "last_bullet",
    "revenge",
    "finisher",
    "iron_skin",
    "stubborn",
    "blast_padding",
    "phoenix",
    "quick_feet",
    "lightweight",
    "double_jump_plus",
    "m4a1_execution",
    "awp_execution",
    "grenadier"
};

stock const g_szPerkNames[PERK_COUNT][32] = {
    "GLASS CANNON",
    "HEAD HUNTER",
    "EXECUTIONER",
    "LAST BULLET",
    "REVENGE ARC",
    "FINISHER",
    "IRON SKIN",
    "STUBBORN",
    "BLAST PADDING",
    "PHOENIX",
    "QUICK FEET",
    "LIGHTWEIGHT",
    "EXTRA BOUNCE",
    "VETERAN INSTINCT",
    "AWP EXECUTION",
    "GRENADIER"
};

stock const g_iPerkEffect[PERK_COUNT] = { EFFECT_DAMAGE_PCT, EFFECT_HEADSHOT_DAMAGE_PCT, EFFECT_LOW_HP_DAMAGE_PCT, EFFECT_LAST_BULLET_DAMAGE_PCT, EFFECT_REVENGE_DAMAGE_PCT, EFFECT_LOW_TARGET_DAMAGE_PCT, EFFECT_HEALTH_PCT, EFFECT_DAMAGE_REDUCTION_PCT, EFFECT_EXPLOSION_REDUCTION_PCT, EFFECT_RESPAWN_HEALTH_PCT, EFFECT_SPEED_PCT, EFFECT_SPEED_PCT, EFFECT_EXTRA_JUMP, EFFECT_INSTANT_KILL_CHANCE, EFFECT_INSTANT_KILL_CHANCE, EFFECT_GRENADE_DAMAGE_PCT };
stock const g_iPerkValue[PERK_COUNT] = { 6, 10, 12, 15, 10, 8, 8, 4, 15, 8, 4, 6, 1, 14, 10, 8 };
stock const g_iPerkHpPenalty[PERK_COUNT] = { 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0 };
stock const g_iPerkWeapon[PERK_COUNT] = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, CSW_M4A1, CSW_AWP, 0 };
