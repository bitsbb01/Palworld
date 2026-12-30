BITSBB01 WORKSHOP v0.7.11 — NATIVE WORLD-OWNED SETTINGS FIX
Private incremental patch; requires a working install updated through v0.7.10.
Close Palworld, back up saves and Workshop mod folder, then merge this ZIP
into Pal/Binaries/Win64/ue4ss/Mods, replacing the two Lua scripts.
Keep all existing preference files, textures, models, data and mod modules.

EVIDENCE FROM UE4SS(10).log
The old discovery rejected its one valid enumerated object:
  BP_PalOptionSubsystem_C
  outer=World /Game/Pal/Maps/MainWorld_5/PL_MainWorld5.PL_MainWorld5
The GameInstance subsystem getter returned false. No work or weight field
was written. The Blueprint subclass is the active world's object, not a
GameInstance-owned PalOptionSubsystem. This explains the previous
"saved; not applied" status.

FIX
- Accept the exact BP_PalOptionSubsystem_C (or native PalOptionSubsystem)
  with GetOuter equal to the player's active standalone World.
- Deduplicate base-class and Blueprint enumeration results. Require exactly
  one world-owned candidate; reject CDOs, wrong classes, foreign worlds
  and ambiguous candidates. Keep legacy GameInstance lookup as fallback.
- Preserve existing selection files, native live/cache readback, independent
  work/weight changes, conditional restoration, conflict handling, and
  standalone authority guard.
- Log resolved target, owner, field and live/cache preflight. No changes
  to native title sliders or save files.
- main.lua differs only in version banner. No Palbox model/texture/animation
  or other feature modifications.

TEST
After installation enter your usual world. Wait a few seconds. Open ESC >
Bitsbb01 Workshop > Base & Building > Pal recovery & work. Existing saved
10x and 0.01 selections should be picked up automatically. If field checks
succeed, each row says "live + cache verified" and the log contains
"verified target BP_PalOptionSubsystem_C" and native field readbacks.
Compare crusher/workbench progress using the same worker and recipe;
check inventory weight after moving/acquiring a stack of identical items.
Choose Original to restore native prior rates. If either persists as
"saved; not applied" or "write rejected", send UE4SS.log: new diagnostics
identify target and live/cache values so a remaining field issue is visible.

VALIDATION
Ten Lua 5.4 mock cases passed (VERIFICATION-v0.7.11.txt), including the actual
log class/ownership shape, distinct saved selections, no false success,
ambiguous/mismatched fields, network guard, external change and rollback.
The user log verifies object discovery, not native field names/readbacks or
gameplay rate changes: a live Palworld test is still required. No Palworld
executable is available in this workspace. No GitHub upload.
