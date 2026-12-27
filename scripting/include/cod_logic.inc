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

// Nagrody AURA za zabójstwo i headshot. TYMCZASOWE, niezatwierdzone wartości przeniesione
// z cod_storage.sma. Naliczanie jest domyślnie wyłączone (cvar cod_aura_kill_rewards 0).
#define COD_TEMP_AURA_KILL 1
#define COD_TEMP_AURA_HEADSHOT 2

// Ile AURA przyznać za zdarzenie śmierci. Zero, jeśli przełącznik jest wyłączony
// albo zdarzenie nie jest prawidłowym zabójstwem (np. samobójstwo, zabójca offline).
// Nie dotyczy operacji ręcznych (Native_AddAura), które mają własną ścieżkę.
stock COD_AuraRewardForDeath(bool:rewardsEnabled, bool:headshot, bool:validKill)
{
    if (!rewardsEnabled || !validKill)
    {
        return 0;
    }

    return headshot ? COD_TEMP_AURA_HEADSHOT : COD_TEMP_AURA_KILL;
}

// Czy tekst zaczyna się od prefiksu (bez funkcji łańcuchowych, żeby działało w testach).
stock bool:COD_StartsWith(const text[], const prefix[])
{
    new i = 0;
    while (prefix[i] != 0)
    {
        if (text[i] != prefix[i])
        {
            return false;
        }
        i++;
    }
    return true;
}

// Czy SteamID nadaje się do trwałego profilu. Odrzucamy identyfikatory, które nie są unikalne
// (LAN, boty, HLTV) i tymczasowe (PENDING), bo wiele osób dzieliłoby wtedy jeden profil.
stock bool:COD_IsPersistentSteamId(const authid[])
{
    // Prefiksy budowane znak po znaku: literały tekstowe i inicjalizatory tablic
    // są pakowane inaczej przez pawncc i amxxpc.
    new prefixLan[10];
    prefixLan[0] = 'S';
    prefixLan[1] = 'T';
    prefixLan[2] = 'E';
    prefixLan[3] = 'A';
    prefixLan[4] = 'M';
    prefixLan[5] = '_';
    prefixLan[6] = 'I';
    prefixLan[7] = 'D';
    prefixLan[8] = '_';
    prefixLan[9] = 0;
    new prefixBot[4];
    prefixBot[0] = 'B';
    prefixBot[1] = 'O';
    prefixBot[2] = 'T';
    prefixBot[3] = 0;
    new prefixHltv[5];
    prefixHltv[0] = 'H';
    prefixHltv[1] = 'L';
    prefixHltv[2] = 'T';
    prefixHltv[3] = 'V';
    prefixHltv[4] = 0;
    new prefixSteam[7];
    prefixSteam[0] = 'S';
    prefixSteam[1] = 'T';
    prefixSteam[2] = 'E';
    prefixSteam[3] = 'A';
    prefixSteam[4] = 'M';
    prefixSteam[5] = '_';
    prefixSteam[6] = 0;

    if (authid[0] == 0)
    {
        return false;
    }

    if (COD_StartsWith(authid, prefixLan))
    {
        return false;
    }

    if (COD_StartsWith(authid, prefixBot) || COD_StartsWith(authid, prefixHltv))
    {
        return false;
    }

    return COD_StartsWith(authid, prefixSteam);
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
