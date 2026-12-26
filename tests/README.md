# Test plan

Every subsystem must have repeatable tests before it is enabled on a live server.

Initial test categories:
- Plugin load/unload and clean disconnect handling
- Player identity and reconnect behavior
- EXP/level cap and one-time `/freelvl`
- AURA purchase atomicity and insufficient-balance handling
- Perk ownership, duplicate listing prevention and market transfer
- Guild bank stake locking, persistent AURA WAR progress and single payout
- Boss damage attribution and duplicate reward prevention
- Lucky Wheel result persistence and one-token-per-spin behavior
- VIP entitlement and respawn equipment
- Owner permission checks and audit logging

Record test environment and exact dependency versions when implementation begins. No tests are claimed as passing until they have actually been run.
