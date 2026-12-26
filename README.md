# COD MOD by EnCiK

Custom Counter-Strike 1.6 modification built with AMX Mod X and Pawn.

## Project status

**Phase:** specification and foundation  
**Game:** Counter-Strike 1.6  
**Core mode:** Team Deathmatch (CT vs TT)  
**Maximum level:** 67,000  
**Primary currency:** AURA

This repository is the source of truth for the mod's code, configuration, tests and technical documentation. Features marked as undecided must not be implemented with invented values.

## Planned systems

- Team Deathmatch, automatic respawn and map voting
- 16 starting classes, progression, EXP and player statistics
- AURA economy, shop, perk inventory, crates and Lucky Wheel
- VIP and premium classes
- Guilds, guild upgrades and persistent AURA WAR
- Player Boss events, missions and daily rewards
- Profiles, leaderboards, kill messages and owner tools
- Persistent storage, audit logs and anti-exploit protections

## Repository layout

- `docs/` - approved gameplay specification and technical decisions
- `scripting/` - AMX Mod X Pawn source code
- `configs/` - server and plugin configuration templates
- `data/` - documentation for persistent data; live databases are not committed
- `tests/` - test plans and automated checks

## Development rules

1. Implement one subsystem at a time.
2. Keep gameplay decisions in `docs/specification.md`.
3. Do not silently change approved mechanics.
4. Persist player and guild progress across map changes and server restarts.
5. Validate all rewards, purchases, trades and admin actions server-side.
6. Never commit passwords, RCON credentials, Steam account secrets or live database files.
7. Test each plugin before enabling it on a live server.

## Build environment

The target is AMX Mod X with Pawn for Counter-Strike 1.6. Exact AMX Mod X, ReHLDS/ReGameDLL and compiler versions will be pinned in the implementation setup before the first production build.

## Status

No game server installation or gameplay plugin has been deployed by this initial scaffold.
