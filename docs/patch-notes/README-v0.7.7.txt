BITSBB01 WORKSHOP v0.7.7 — CLASSIC THROW AND AUTO PAL GEAR TEST
Private update for existing v0.7.4, v0.7.5 or v0.7.6 installed with UE4SS
and PalSchema. Includes v0.7.5 terminal fix/default/icon and v0.7.6
blueprint prototype. Not a standalone replacement for the full Workshop.
If your last installed version is v0.7.3, install v0.7.4 first (the
stone/metal building assets and scripts are not duplicated in this ZIP).

INSTALL
1. Close Palworld. Back up your saves and current Mods directory.
2. Extract ZIP contents into Pal/Binaries/Win64/ue4ss/Mods, merge and overwrite.
   Keep the existing Workshop modules, including PalSchema definitions and
   textures. Do not delete them. No external mods, hotkeys or new PAKs.
3. Start a standalone TEST world. This update deliberately resets the saved
   Classic Throwing choice to ON at install, as requested. Subsequent menu
   changes are saved. New Auto-unlock Pal gear defaults ON.
4. ESC > Bitsbb01 Workshop > Pal customization > Classic Throwing.
   Test aim/throw with the normal mapped summon button, release, recall,
   repeat, equip ordinary weapon, walk and then throw. Native fallback
   remains for unsupported contexts; no changes to capture sphere visuals.
5. ESC > Bitsbb01 Workshop > Pal customization > Lucky & progression >
   Auto-unlock Pal gear. It checks the player's actual current level,
   recognizes loaded native single-recipe gear technology rows that match
   the 82 known partner gear IDs, and attempts one eligible free unlock at
   a time. Existing saves catch up from the normal required level. Leave
   the world running for a minute if several unlocks are eligible.
   Technology recipe unlock is not the same as receiving the equipment;
   craft it at the usual station with normal materials. Other tech rows,
   capture history, Pal stats and inventories are not changed.
6. Check the Technology tab and Pal Gear workbench (including a saddle
   for a species whose only captured Pal is an elemental variant). A base
   species catch should not be required IF the native unlock accepts the
   request; unknown native capture gates are not bypassed by save edits.
   If the row remains unavailable, send the UE4SS.log with AUTO PAL GEAR
   lines. Do not assume success from the ON indicator.
7. The native unlock experiment temporarily zeros the matched technology
   row cost, verifies it through the game API, submits a single native
   request only when the native eligibility API permits it, waits for
   readback, then restores the original cost. It pauses on rejection,
   timeout, points mismatch or unsafe context. Original cost is restored
   on switching OFF and map transition. The original recipes already
   learned through the native API remain learned even after turning OFF.
   Avoid manually purchasing gear during the brief pending period.
   No direct manipulation of the save, capture counters or tech points.
   Native row API, variant UI gating and actual save persistence require
   in-game confirmation. If the eligibility API blocks uncaught species,
   the module logs it and does not invent a successful unlock.

LOG REVIEW (UE4SS(6).log, v0.7.3)
- Native throw released 00:52:10, notify observed, ordinary weapon restored
  00:52:11. Returned to title 00:53:03; event loop ended 00:53:09.
- Previous-session crash notice appeared at startup before that throw.
  No throwing-related fatal error appears in this captured run. This does
  not establish what caused an earlier crash.
- The previous version attempted the restore repeatedly over 16 ticks.
  New version enters a dedicated restoring state, polls readback, and
  bounds native operations to one normal restore and at most one fallback
  with a 2-second separation. Fails closed to vanilla if still unresolved.
- Legacy custom sphere shell and held capture visuals remain unchanged.

TESTS: 22 offline Lua scripts passed, including new mocked delayed weapon
restore, failure recovery, level eligibility, zero-cost native readback,
native gate rejection, persistence/toggle, timeout and world cleanup.
The game executable is not available here; this is a private experimental
build. No GitHub uploads, no new game assets or third-party mods included.
