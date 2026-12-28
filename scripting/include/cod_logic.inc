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

// Porównanie dwóch identyfikatorów znak po znaku (bez rozróżniania zakończenia łańcucha).
stock bool:COD_SameAuthId(const a[], const b[])
{
    new i = 0;
    while (i < 64 && a[i] == b[i])
    {
        if (a[i] == 0)
        {
            return true;
        }
        i++;
    }
    return false;
}

stock bool:COD_IsDigitCell(c)
{
    return c >= '0' && c <= '9';
}

// Kanoniczny SteamID wypisywany przez silnik ReHLDS (SV_GetIDString): "STEAM_X:Y:Z".
//   X ∈ {0,1}, Y ∈ {0,1}, Z: 1-10 cyfr, bez wiodącego zera, 1 ≤ Z ≤ 4294967295.
// Wartości LAN/PENDING, VALVE_*, HLTV, BOT i UNKNOWN nie przechodzą walidacji.
stock bool:COD_IsValidSteam2Id(const authid[])
{
    if (authid[0] != 'S' || authid[1] != 'T' || authid[2] != 'E' || authid[3] != 'A'
        || authid[4] != 'M' || authid[5] != '_')
    {
        return false;
    }
    if (authid[6] != '0' && authid[6] != '1')
    {
        return false;
    }
    if (authid[7] != ':')
    {
        return false;
    }
    if (authid[8] != '0' && authid[8] != '1')
    {
        return false;
    }
    if (authid[9] != ':')
    {
        return false;
    }

    new len = 0;
    while (authid[10 + len] != 0)
    {
        if (len >= 10 || !COD_IsDigitCell(authid[10 + len]))
        {
            return false;
        }
        len++;
    }

    if (len == 0)
    {
        return false;
    }
    // Wiodące zero albo Z = 0 (konto nie istnieje).
    if (authid[10] == '0')
    {
        return false;
    }
    if (len == 10)
    {
        // 4294967295 = 429496729 * 10 + 5. Porównujemy bez przepełnienia 32-bit.
        new head = 0;
        for (new i = 0; i < 9; i++)
        {
            head = head * 10 + (authid[10 + i] - '0');
        }
        new last = authid[19] - '0';
        if (head > 429496729 || (head == 429496729 && last > 5))
        {
            return false;
        }
    }
    return true;
}

// Trwały profil wymaga pełnego, kanonicznego SteamID.
stock bool:COD_IsPersistentSteamId(const authid[])
{
    return COD_IsValidSteam2Id(authid);
}

// Callback SQL może zaksięgować wynik tylko wtedy, gdy slot nadal należy do tej samej sesji
// (ten sam identyfikator sesji, połączony, ten sam authid jak przy zapytaniu).
stock bool:COD_SessionIsCurrent(storedSession, callbackSession, bool:connected, bool:sameAuth)
{
    return storedSession > 0 && storedSession == callbackSession && connected && sameAuth;
}

// Kolejny identyfikator sesji (globalny, rośnie w obrębie działania pluginu).
stock COD_NextSession(current)
{
    if (current >= 2147483646)
    {
        return 1;
    }
    return current + 1;
}

#define COD_EVT_CREDIT 1
#define COD_EVT_QUEUE 2
#define COD_EVT_DROP_NO_OWNER 3
#define COD_EVT_DROP_FULL 4

// Decyzja dla zabójstwa: zaksięgować od razu, odłożyć do kolejki profilu czy odrzucić (z logiem).
stock COD_EventAction(bool:connected, bool:profileLoaded, queueCount, queueMax)
{
    if (!connected)
    {
        return COD_EVT_DROP_NO_OWNER;
    }
    if (profileLoaded)
    {
        return COD_EVT_CREDIT;
    }
    if (queueCount >= queueMax)
    {
        return COD_EVT_DROP_FULL;
    }
    return COD_EVT_QUEUE;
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

#define COD_DAMAGE_BONUS_CAP_PCT 25
#define COD_HEADSHOT_BONUS_CAP_PCT 30
#define COD_REDUCTION_CAP_PCT 25
#define COD_HEALTH_BONUS_CAP_PCT 20
#define COD_SPEED_CAP_PCT 12

// Globalne limity z docs/class-perk-balance-v1.md (suma klas i perkow).
stock COD_CapDamagePct(total, bool:headshot)
{
    new cap = headshot ? COD_HEADSHOT_BONUS_CAP_PCT : COD_DAMAGE_BONUS_CAP_PCT;
    if (total > cap) return cap;
    return total < -100 ? -100 : total;
}

stock COD_CapReductionPct(total)
{
    if (total > COD_REDUCTION_CAP_PCT) return COD_REDUCTION_CAP_PCT;
    return total < 0 ? 0 : total;
}

stock COD_CapHealthPct(total)
{
    return total > COD_HEALTH_BONUS_CAP_PCT ? COD_HEALTH_BONUS_CAP_PCT : total;
}

stock COD_CapSpeedPct(total)
{
    return total > COD_SPEED_CAP_PCT ? COD_SPEED_CAP_PCT : total;
}

// Aktywne sloty perkow: 2 dla gracza, 3 dla VIP.
stock COD_PerkSlots(bool:vip)
{
    return vip ? 3 : 2;
}

// Procent HP ofiary wzgledem jej maksimum (bez dzielenia, bez bledow zaokraglen).
stock bool:COD_IsBelowHpPct(health, maxHealth, pct)
{
    return maxHealth > 0 && health * 100 < maxHealth * pct;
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

    // Limit jest egzekwowany centralnie na ścieżce obrażeń klas.
    // Headshot ma osobny, nieco wyższy pułap; premie nadal sumują się addytywnie.
    return COD_CapDamagePct(total, headshot);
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

// Wspólna reguła 1/X: mniejszy mianownik oznacza większą szansę.
// Efekty klasy i perku nie wykonują dwóch niezależnych rzutów dla jednego trafienia.
stock COD_BestKillChance(classDenominator, perkDenominator)
{
    if (classDenominator < 1) return perkDenominator >= 1 ? perkDenominator : 0;
    if (perkDenominator < 1) return classDenominator;
    return classDenominator < perkDenominator ? classDenominator : perkDenominator;
}

stock bool:COD_KillChanceTriggered(denominator, roll)
{
    return denominator >= 1 && roll >= 1 && roll <= denominator && roll == 1;
}
