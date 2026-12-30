BITSBB01 WORKSHOP v0.7.2 — PHASE 2 STABILITY PATCH
Target: Steam Palworld v1.1.0.106683, UE4SS and PalSchema
IMPORTANT: This is a SMALL UPDATE for the confirmed working
Bitsbb01Workshop-v0.6.4-Cinematic-Battles-Complete. It is not a standalone
installation. It includes the unchanged v0.6.6 Crusher and skill fruit
modules that you tested; no v0.6.5/0.6.6/0.7.0 sphere additions.

INSTALL:
1. Close Palworld and back up the save and existing Workshop folders.
2. Keep your current v0.6.4 complete install, UE4SS, PalSchema, Crusher
   and fruit modules. If another release is currently installed, reinstall
   the confirmed 0.6.4 baseline first. Keep the variant definitions for
   captured Pals. Do not remove other unrelated mods.
3. Extract THIS ZIP into Pal/Binaries/Win64/ue4ss/Mods and overwrite
   the files. If you previously copied experimental phase 2 folders,
   remove only the OLD Bitsbb01RapidConstruction and Bitsbb01FreeStructures
   folders under PalSchema/mods before extracting, to avoid mixed versions.
   Do not copy sphere files from the 0.6.5/0.6.6/0.7.0 releases.
4. Load a backed-up single-player world. No new building setting activates
   during initial loading; classic summon throwing is temporarily set OFF
   by the supplied preference (normal native summon remains). This is a
   deliberate crash-isolation step, not a permanent feature removal.
5. Check ESC > Bitsbb01 Workshop. Look for version "v0.7.2 Workshop ready"
   in UE4SS.log. Test normal summon / return before enabling classic
   throwing again. If it crashes, send the log from THAT crashed session
   plus Saved/Crashes crash-context XML if available. Latest log included
   v0.6.4, repeated classic readiness and title transition, not a fatal stack.

PAL CUSTOMIZATION:
- Elemental wild forms defaults ON and rate defaults 75%; this patch
  explicitly updates those two preference files. Keep species-wide shuffle
  OFF (otherwise wild variants are intentionally held pending restart).
- A random shuffled bag per base species uses all 8 alternate forms before
  recycling them; avoids adjacent equal alternate choices. Roughly 75% of
  eligible spawner entries are variant and 25% original. A single native
  spawner entry can still spawn a group with identical forms, and existing
  spawned/captured Pals aren't converted. No unsafe live per-Pal ID writes.
- Captured variants, all 1,624 definitions/icons and cinematic artwork
  remain as in v0.6.4; no asset files are replaced.
- Skill fruit sources retained unchanged; new fruit collection not yet
  confirmed in game. Crusher recipes retained unchanged and user-confirmed.
- Classic Throwing is still an in-game toggle. Leave OFF until ordinary
  summon tests pass. No changes to sphere appearances, tier data, skins,
  native sphere module or classic-throw code.

BASE & BUILDING:
- Advanced building: Rapid build (10 listed workstations/objects) reduces
  RequiredBuildWorkAmount to 1. Free structures (20 wood/stone/metal/glass
  foundation, wall, roof, stair and door rows) clears four material slots.
  Both OFF on install, select on menu and restart ONCE for either/both
  PalSchema changes. Only those rows are touched, no placement/unlock,
  support/collision bypass or automatic blueprint placement.
- Radius 1x–5x: select slider then click Apply slider selection. Native
  property readback on local authoritative standalone world only (not
  level progression). Test border and work range; UI border/pathing may
  still be vanilla. 1x restores leased values. Resets at map transition.
- Automatic base doors: toggle opening/closing; 2/3/5/10 sec delay.
  Only approached, identified, unlocked, same-guild doors/gates in
  standalone context. Starts OFF, disarms on map transitions.
- Ranch, beds and tools / Pal recovery & work: beds 1x/2x/3x/5x.
  Verified bed component fields only. Session selection, off at startup.
- Palbox revive: click once for 2.5-minute timer; click again to restore.
  Requires verified PalBoxReviveTime with a 10-minute native value; logs
  readback or refusal. Newly incapacitated/stored Pals should be tested;
  existing countdowns may not change. Starts vanilla each launch.
- Pal work speed 2x: optional native world-settings preset. Select ON,
  restart, open World Settings, verify Work Speed = 2.0 and confirm native
  settings before playing. If the native row isn't recognized, set Work
  Speed manually to 2.0 in that same game menu. The preset doesn't rewrite
  save files itself. Turning OFF disables automatic UI preset; manually
  restore 1.0 in the world settings if desired.
- Weight .001 / gather max 5: separately optional title settings UI range
  expansion, requires restart and native World Settings confirmation.
  Native row and function signatures are checked; no changes on mismatch.
- Base Terminal: manually enable all-loaded replacement; starts Original.
  Exact stock mesh and component owner must be verified. No distance cutoff
  for identified loaded Palboxes; unloaded/streamed out boxes cannot be
  modified. New loaded targets are attempted gradually; native interaction,
  collision and save identity untouched. Original button restores the
  overlay. This is an experimental visual replacement, not confirmed
  in game. If not visible, stand near Palbox and select Palbox diagnostic,
  then send TERMINAL lines. No global StaticMeshComponent scan on this path.
- Existing rock removal, equipment, backgrounds, ranch, lucky and
  progression systems remain as in the working 0.6.4 baseline.

TEST ORDER (one play session):
First enter world and summon/return a Pal with Classic Throwing OFF.
Then test spawn mix, radius 1.25x, revive, beds, doors, terminal preview.
Enable the data options and title presets together if desired; restart
once. Check world settings before entering. Test individual settings
rather than enabling everything if there is another crash.
Offline tests exercise Lua behavior with mocked Unreal objects. Real
engine behavior, including actual radius/door/Palbox/slider writes and
in-game stability, requires testing. Not full LazyBuilder replacement.
No PAK or new external mod, no original asset redistribution, no GitHub.
