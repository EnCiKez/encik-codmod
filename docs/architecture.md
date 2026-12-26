# Technical architecture

## Target stack

- Counter-Strike 1.6 dedicated server.
- AMX Mod X plugin framework.
- Pawn source code compiled to AMXX plugins.
- ReHLDS/ReGameDLL compatibility will be evaluated and version-pinned before deployment.
- Persistent SQL storage is planned for player, economy, guild and event data. The exact database backend and connection approach must be selected before persistence implementation.

## Plugin boundaries

The initial implementation should be split into small, explicit subsystems:

1. `cod_core`: lifecycle, player identity, shared natives/forwards and common validation.
2. `cod_storage`: database access, schema migrations and transaction helpers.
3. `cod_player`: profile, EXP, levels, stats and leaderboards.
4. `cod_classes`: class selection and class abilities.
5. `cod_economy`: AURA ledger, shop, inventory and purchase validation.
6. `cod_perks`: perk definitions, loadout and effects.
7. `cod_guilds`: guild membership, bank, upgrades and AURA WAR.
8. `cod_events`: boss, missions, daily rewards and Lucky Wheel.
9. `cod_vip`: VIP entitlement and benefits.
10. `cod_admin`: owner/admin permissions, tools and audit log.
11. `cod_ui`: menus, HUD, chat messages and presentation helpers.

This is a target decomposition, not a claim that these plugins already exist. Start with the smallest compiling core and add modules incrementally.

## Engineering rules

- Use stable player identifiers (SteamID where available); do not use player slot as a persistent identity.
- Validate connected state and identity before delayed callbacks award anything.
- Avoid blocking database operations in gameplay callbacks.
- Use prepared/escaped SQL values and schema versioning.
- Use transactions for AURA purchases, perk market transfers, guild stake locking/payout and reward claims.
- Make reward handlers idempotent to prevent duplicate payouts.
- Store timestamps in a consistent UTC format.
- Keep configuration separate from source code.
- Do not commit runtime databases, credentials or server-specific secrets.
- Use server-side authoritative values for damage, kills, balances and item ownership.
- Add debug logging and tests for each subsystem.

## Compatibility and build

Before implementation, record exact versions for AMX Mod X, compiler, ReHLDS and ReGameDLL (if used). Compile every plugin against the selected include set. Do not mix incompatible include files or deploy uncompiled Pawn source as a plugin.

## First implementation milestone

Build and test a minimal core that:
- loads on a clean test server,
- reports plugin/version information,
- handles connect, put-in-server and disconnect safely,
- exposes no economy or progression rewards yet,
- logs errors clearly.

Only after this passes should persistent player data and TDM gameplay be added.
