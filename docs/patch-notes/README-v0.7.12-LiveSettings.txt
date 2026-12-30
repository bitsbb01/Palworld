BITSBB01 WORKSHOP v0.7.12 — LIVE SETTINGS / BUILDING RECOVERY
Incremental update for the installed v0.7.11. NOT a clean full installation.

1. Back up your world save and UE4SS Mods folder. Close Palworld.
2. Extract this archive directly into Pal/Binaries/Win64/ue4ss/Mods.
   Merge existing folders and overwrite these updated Workshop scripts only.
3. Run Prepare-Workshop-v0.7.12.cmd in that Mods folder BEFORE starting Palworld.
   It only moves four hash-verified Workshop JSONs out of their raw-load folders
   and records your prior ON/OFF choices. No saves or other mods are touched.
   If any warnings occur, stop and check which files are conflicting.
   If you skip it, the mod attempts migration automatically and may require
   one extra restart before applying the live values or restoring foundations.
4. Open your world. In the Workshop menu test:
   Pal customization > Progressive Pal loot: existing 738 drop rows.
   Expeditions > Fast expeditions: existing 19 durations (new missions only).
   Base & Building > Advanced building: 10 stations' rapid-build amounts.
   Pal customization > Lucky & progression > Technology points: 1x to 5x.
   Move the slider and click Apply slider selection. The existing point balance
   is not retroactively changed. Native level, fast travel, and boss rewards
   are adjusted only when their scalar settings exist and readback succeeds.
   Test a new level or fast-travel unlock; native readback does not prove award.
   The weapon condition indicator now displays just a compact percentage.

The Free Structures option is disabled: its previous patch removed recipe
material IDs and may have caused the disabled-foundation symptom. Normal
building recipes are restored at the next startup if no other mod overrides them.
Check foundations, walls, roofs, stairs and both building appearance packs.
No changes to textures, Palbox animation, existing save data, work/weight fixes,
or the classic throw. Existing settings are preserved.

Live options are standalone-authority only. ON with "live rows verified" means
the exact native row values were read back, not that every game UI cache has
refreshed. Reopen the relevant crafting/expedition menu if needed. The 3 live
gates retain their old data files disabled and use saved independent choices.
New species, recipes, merchants/world loot, ranch data and tool drop structure
are still restart-only. No global PalSchema hot-reload is enabled.

Offline mock tests passed for safe migration, readback, restoration, external
changes, missing native fields, 1x/2x/3x/5x reward settings. Palworld itself
was not available to run, so all gameplay, HUD alignment and build recovery
need the user's in-game verification. If a crash occurs, restore v0.7.11 and
use the backup; do not remove mods that add saved objects from a live save.
