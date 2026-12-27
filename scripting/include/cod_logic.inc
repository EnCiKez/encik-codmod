#if defined _cod_logic_included
    #endinput
#endif
#define _cod_logic_included

// Czysta logika bez natywów AMXX, dzięki temu da się ją testować poza serwerem
// (patrz tests/logic/test_cod_logic.sma).

#include <float>

#define COD_BASE_HEALTH 100
#define COD_BASE_ARMOR 100          // 100 bazowych AP; bonus armor_pct nie jest jeszcze wdrożony
#define COD_IN_JUMP (1 << 1)
#define COD_FL_ONGROUND (1 << 9)
#define COD_JUMP_VELOCITY 268.3
#define COD_DMG_BULLET (1 << 1)
#define COD_HITGROUP_HEAD 1         // HIT_HEAD z amxconst.inc

// Bonus headshota działa tylko dla broni palnej: nóż też wywołuje TraceAttack z DMG_BULLET,
// ale trafienie nożem w głowę nie jest headshotem w rozumieniu bonusu.
stock bool:COD_HeadshotBonusApplies(hitgroup, bool:knife)
{
    return hitgroup == COD_HITGROUP_HEAD && !knife;
}

// Obrażenia pociskowe przychodzą przez TraceAttack (per trafienie, także dla śrutu).
stock bool:COD_IsBulletDamage(damagebits)
{
    return (damagebits & COD_DMG_BULLET) != 0;
}

// Porównanie liczb zmiennoprzecinkowych z tolerancją.
stock bool:COD_FEqual(Float:a, Float:b)
{
    return floatabs(a - b) < 0.0001;
}

// HP po klasie: bazowe HP + procent bonusu.
stock COD_HealthForPct(pct)
{
    return COD_BASE_HEALTH + (COD_BASE_HEALTH * pct) / 100;
}

// Obrażenia po bonusie procentowym. Zawsze liczone od wartości przekazanej przez silnik.
stock Float:COD_ScaleDamage(Float:damage, pct)
{
    return damage * (float(100 + pct) / 100.0);
}

// Łączny procent obrażeń: bonus klasowy + bonus za headshot (tylko przy trafieniu w głowę)
// + bonus za broń (tylko przy AWP). Sumowany addytywnie, bez składania bonusów z sobą,
// więc kilka bonusów nie daje wykładniczego wzrostu.
stock COD_DamagePctTotal(basePct, headshotPct, weaponPct, bool:headshot, bool:awp)
{
    new total = basePct;

    if (headshot)
    {
        total += headshotPct;
    }

    if (awp)
    {
        total += weaponPct;
    }

    return total;
}

// Prędkość po bonusie procentowym, idempotentna.
// current       - prędkość odczytana z silnika po ResetMaxSpeed
// lastApplied   - wartość, którą plugin ustawił poprzednim razem (0.0 jeśli brak)
// storedBase    - bazowa prędkość zapamiętana poprzednio; aktualizowana przez funkcję
// Jeśli silnik nie zresetował prędkości (current == lastApplied), używamy zapamiętanej bazy,
// więc bonus nie składa się z samego siebie przy kolejnych wywołaniach.
stock Float:COD_ComputeMaxSpeed(Float:current, Float:lastApplied, &Float:storedBase, pct)
{
    if (lastApplied <= 0.0 || !COD_FEqual(current, lastApplied))
    {
        storedBase = current;
    }

    return storedBase * (float(100 + pct) / 100.0);
}

// Czy wykonać dodatkowy skok w powietrzu (Double Jump / Triple Jump).
stock bool:COD_CanExtraJump(jumpsUsed, extraJumps, flags, buttons, oldButtons)
{
    if (flags & COD_FL_ONGROUND)
    {
        return false;
    }

    if (jumpsUsed >= extraJumps)
    {
        return false;
    }

    // Tylko nowe wciśnięcie, nie przytrzymanie spacji.
    return (buttons & COD_IN_JUMP) && !(oldButtons & COD_IN_JUMP);
}
