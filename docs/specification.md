# Gameplay specification

This document records approved design decisions. Anything explicitly listed as undecided requires a decision before implementation.

## 1. Identity and core mode

- Project: **COD MOD by EnCiK**
- Game: Counter-Strike 1.6
- Core mode: Team Deathmatch, CT versus TT.
- Continuous combat with automatic respawn.
- Randomized respawn points.
- Team score is based on kills.
- EXP and AURA are awarded for eligible gameplay activity and kill streaks.
- Standard map duration: 30 minutes.
- At map end, players vote to extend by 15 minutes or change map.
- At most one extension per map.
- Players vote among map candidates; avoid frequent map repeats.
- Admins can change the map manually.

## 2. Progression and player profile

- Maximum level: **67,000**.
- 16 starting classes; all are available from the beginning with no level locks.
- A player may select another class at any time; the new class activates on death/respawn.
- Every level gained grants 5 stat points.
- `/freelvl` grants +1,000 levels once per account and 5,000 stat points, subject to the 67,000 level cap.
- The owner can reset eligibility and change the free-level reward.
- Persistent profile fields: nickname, Steam avatar where available, level, EXP, class, guild and guild rank, kills, deaths, headshots, K/D, best kill streak, AURA, bosses defeated, badges/titles when implemented, first join date and time played.
- Commands: `/profil`, `/profil <nick>`, `/toplvl`, `/topkill`, `/topkd`.
- Leaderboards persist across map changes and restarts. Show the player's own rank. Display TOP 10 or TOP 15; exact count remains undecided.
- `/toplvl` sorts by level, then EXP. Prestige is not currently an approved system.

### EXP rewards approved

| Action | Standard player | VIP |
|---|---:|---:|
| Kill | 100 EXP | 150 EXP |
| Headshot bonus | +50 EXP | +75 EXP |
| Assist | 40 EXP | 60 EXP |

VIP values represent +50% for these actions. Mission and event rewards use their own configured rules. Overall level curve and stacking rules remain undecided.

## 3. Classes, stats and combat

- Class theme: internet memes, TikTok trends, Brainrot and Polish humor.
- 16 initial classes are planned; exact final names and abilities are not yet locked.
- Premium classes are separate real-money purchases and distinct from VIP.
- Premium classes may have stronger unique abilities, with practical counters and balance.
- Every class has Double Jump (two jumps).
- Large health pools are part of the design, potentially 15,000+ HP.
- Special instant-kill mechanics may coexist with high HP; exact odds and balance are undecided.
- Stat allocation: 5 points per level. Stat names, caps and formulas remain undecided.
- Weapons and maps may mix classic and custom content.
- Perks are supported.

## 4. AURA economy and shop

- Main gameplay currency: **AURA**.
- AURA sources include kills, assists, activity, missions and events.
- A separate premium currency may be purchased with real money.
- Shop inventory is intended to include perks, crates, random draws, rerolls and special items.
- Economy requires anti-farming controls and currency sinks.
- Prices, drop rates and most reward values remain undecided.

### Perks

- Players can obtain perks from kill drops, the AURA shop and crates.
- Perk trading between players is supported, with confirmation from both sides and anti-fraud checks.
- Duplicate perks are discarded; no duplicate conversion or upgrade system is approved.
- Perk reroll/change is supported.
- Three active perks were approved in the general design, but VIP was also described as having three active perks. The standard-player versus VIP slot count is unresolved. Do not assume standard players have two slots.
- Initial perk count and rarity tiers remain undecided.

### Perk marketplace

- Command: `/rynek`.
- Players list owned perks for AURA; a listed perk is locked in the seller's inventory.
- A perk cannot be listed twice.
- Purchase transfers the perk to the buyer and AURA to the seller atomically.
- Support purchase confirmation, own-listing cancellation, transaction history, search, rarity filters and price/newest sorting.
- A 5% sale fee is removed from circulation.
- Maximum active listings remains undecided.

### Lucky Wheel

- Command: `/wheel`.
- Animation is visible only to the player who is spinning.
- No daily or weekly spin limit.
- A spin consumes one Lucky Wheel token.
- Tokens are purchased for AURA in `/sklep`.
- Unused tokens remain in inventory.
- Server determines and records the result before the animation starts; animation only presents the result.
- Other players do not see the animation. A server-wide announcement may be shown for a JACKPOT SIX SEVEN result.
- Token price and wheel reward table remain undecided.

### Shop items under consideration

Approved shop concept includes random perk, EXP-related items, HP/life boost, damage boost and Lucky Wheel tokens. Additional suggestions such as EXP BOOST, AURA BOOST, crates, perk reroll, LUCK BOOST, stat reset, shield token, DOUBLE DROP, AURA MAGNET and revive token are proposals only until explicitly approved. Durations, stacking, prices and exact effects must be decided first.

## 5. VIP

VIP is a separate purchase from premium classes.

Approved benefits:
- Triple Jump (three jumps); standard classes have Double Jump.
- +10% movement speed.
- HE + 2 Flashbangs + Smoke on every respawn.
- Additional money/currency for kills and a larger headshot reward; exact currency and amounts remain undecided.
- VIP status in scoreboard.
- Join and leave announcements.
- `/vips` lists online VIPs.
- `/vip` explains benefits.
- VIP EXP rewards are specified in section 2.

VIP duration, price and package tiers remain undecided.

## 6. Guilds and AURA WAR

Guild system:
- Create guild with name, tag and emblem.
- Invitations, member removal and roles: Leader, Deputy, Officer, Member.
- Guild level, EXP, bank, shared missions, statistics and rankings.
- Guild ranking includes wars won, kills, activity and best guild player.
- Guild currencies: AURA and GP (guild points).
- GP sources: wars, shared missions, activity and events.
- GP spends: guild development, emblems, upgrades and extras.

Guild upgrades:
- Health, armor and movement are approved upgrade categories.
- Upgrades apply persistently to members, including during AURA WAR.
- War does not disable, reduce or reset upgrades.
- Exact values, caps and GP costs remain undecided.
- Avoid uncontrolled stacking with classes, perks, stats and VIP.

AURA WAR:
- A guild Leader or Deputy can declare a war or accept a challenge.
- Challenging guild selects a kill target (examples: 100, 250, 500, 1,000) and AURA stake.
- Both guilds must commit an identical stake. Once accepted, both stakes are locked in their guild banks.
- Winner is the first guild to reach the agreed kill target; it receives the entire pooled stake.
- Count kills made by guild members against players on the opposing TDM team, not only against members of the rival guild.
- Friendly-fire kills do not count.
- War has no time limit and persists across map changes, map restarts, server restarts and plugin reloads.
- Persist state and results in the database.
- Target and stake cannot be changed after start.
- Anti-farming protection for repeatedly killing the same players.
- Keep war history, stakes, results and wins.
- Pay out automatically when resolved.
- Show war status and progress in HUD and guild menus.

## 7. Player Boss event

- Admin with a special flag starts the event using `/boss`.
- Command opens a player selection menu; admin may select any player, including themself.
- Short intro: screen darkening, sound effects and announcement.
- Boss has a separate large HP pool; damage is tracked independently of normal player HP.
- During the event, damage between ordinary players is disabled; everyone attacks the boss.
- Track actual damage per participant.
- Award EXP and AURA proportionally to actual damage; final hit and boss defeat grant extra rewards.
- Prevent self-farming, duplicate rewards and repeat claims after disconnect/rejoin.
- Show boss health to all players.
- Return to normal TDM after the event.
- Boss has special abilities: randomly select 3 of these 6 per event:
  1. RAGE MODE: increased damage.
  2. REGENERATION: restores some HP.
  3. GROUND SLAM: knocks back nearby players.
  4. DARKNESS: limits enemy visibility temporarily.
  5. SHIELD: temporarily reduces incoming damage.
  6. FINAL FORM: becomes stronger below a health threshold.
- Exact HP, duration, cooldowns and rewards remain undecided.

## 8. Missions and daily rewards

Missions:
- Daily, weekly and event missions.
- Rewards may include AURA, EXP, perks, crates and special items.
- Command: `/misje`.
- Show progress; automatically grant rewards on completion.

Daily rewards:
- Command: `/daily`.
- Consecutive-day reward progression with a special seventh-day reward.
- Rewards may include AURA, EXP, perks and crates.
- Persist streak and claim state; prevent duplicate claims.

## 9. Kill messages

- Special messages for normal kills, headshots and boss kills.
- Rare random messages and sounds.
- Players can enable or disable these messages.
- Owner can add and manage custom messages.
- Example tone: "BRO IS COOKED", "ALE GO UGOTOWAŁ", "SIX SEVEN MOMENT", "SKILL ISSUE".

## 10. Owner tools

- Command: `/owner`, owner-only.
- Player management: online list, kick/ban/unban, adjust level/EXP/AURA, grant perks, change class, inspect stats and history.
- Admin management: ranks/flags, add admins, permissions and logs.
- Economy: AURA and premium currency, market, fees, prices and transactions.
- Classes/perks: create/edit, enable/disable, tune parameters and odds, premium classes.
- Events: start/end bosses, configure rewards, missions and events.
- Guilds: inspect guilds, banks/GP, wars and disputes.
- Server: map changes, map/server restart, configuration and subsystem toggles.
- Statistics/logs: player counts, rankings, economy, purchases and admin actions.
- Global settings: level/stat caps, EXP, rewards, VIP and shop.
- Emergency lock to disable trading, purchases and exchanges during exploits.
- Test tools approved: GOD MODE, invisibility, custom HP, damage and speed, noclip, instant-kill odds testing and freeze all.
- GOD MODE and invisibility can be toggled independently and automatically turn off when owner leaves.
- Test-mode kills grant no rewards.
- Owner actions must be server-authorized, important actions confirmed and all changes logged. Admins cannot grant themselves owner status.

## 11. Map and server presentation

- Colorful, meme-oriented UI, HUD, effects, animations and easter eggs.
- Example messages: `[67] BRO IS COOKED 💀`, `[GOAT] +1 AURA 🐐`, `[SIX SEVEN] 67 MOMENT 🗿`, `ALE GO UGOTOWAŁ`.

## 12. Implementation constraints

- All economy, inventory, combat reward and admin decisions are validated server-side.
- Persistent features must survive map change and server restart.
- Critical transactions (market, guild stakes, purchases and reward claims) must be atomic and idempotent.
- Never trust client-provided reward amounts, damage totals, currency balances or ownership.
- Log privileged changes and important economy transactions.
- Keep undecided numeric values in configuration or block implementation until approved.
