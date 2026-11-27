# 0002 — ProfileStore for player data

**Status:** accepted (Phase 0)

`DataService` uses the vendored ProfileStore (`src/server/Packages/ProfileStore.luau`, MadStudioRoblox/ProfileStore, Apache-2.0) with the template in `src/server/Data/Template.luau` and a migrations hook in `Data/Migrations.luau`.

**Why:** the starter's raw `GetAsync`/`SetAsync` had no session locking (item duplication once trading exists), a shallow template copy, sequential shutdown saves, and kept players in-game after a failed load. ProfileStore fixes all four.

**Notes:**
- Same DataStore name (`PlayerData_v1`), new key prefix (`Player_`). Old starter keys (`user_`) are left untouched.
- Vendored rather than Wally-installed because the Wally binary is Intel-only on Apple Silicon.
- Reconcile only adds missing keys. Bump `SCHEMA_VERSION` and add a step in `Migrations` for any rename or restructure.
