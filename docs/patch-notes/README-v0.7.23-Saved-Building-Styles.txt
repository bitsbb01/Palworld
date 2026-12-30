BITSBB01 WORKSHOP — v0.7.23 SAVED BUILDING STYLES
Incremental patch for the v0.7.21 Timber & Building Icons update.
The preceding user log confirmed both icon mods loaded and seven timber
geometry overlays were attached to wooden foundations, roofs and walls.
The game returned to the main menu 13 seconds after the first attachment.
No live visual appearance confirmation was available.

CHANGES
- All three replacement collections (timber, stone and metal) are the
  fresh-install default. If timber files are unavailable, stone and metal
  are used as the fallback.
- The selected collection is saved in Scripts/bbpv-building-mode.txt and
  re-applied automatically after entering a verified standalone world.
- Existing placed pieces are still replaced gradually, one per 2-second
  controller tick, with the existing 16-nearby-piece safety cap.
- Timber walls, doors and window walls are prioritized over nearby floors
  so the visual change is easier to see. A one-time post-attachment
  readback for timber is logged (BUILDING timber retained ...).
- The menu displays the chosen collection and live counts (W/S/M).
- If repeated failures or uncertain component ownership are detected by
  the controller, it restores originals and saves Original for safety.
  No new broad scan or mesh/collision/save-game edits.

INSTALL
Close Palworld and back up the current Workshop files. Merge the ZIP into
Pal/Binaries/Win64/ue4ss/Mods, replacing the two included scripts only.
Keep v0.7.21 timber geometry, icons, and prior stone/metal geometry installed.
The v0.7.22 wild ore patch is independent and is not included here.

TEST
Enter your standalone world and allow at least 45–60 seconds near buildings.
All three new styles are selected by default and apply after an
8-second readiness delay plus the incremental scan. Use ESC > Bitsbb01
Workshop > Base & Building > Advanced building > Building appearance.
Select All three collections if you want timber, stone and metal together.
Select Timber & glass only to focus on timber. Walk near already placed
wood walls and window walls; the system changes placed geometry, not the
build-placement preview. Selecting Restore original buildings saves that
setting, so auto-application is disabled until you choose another style.
Icons remain the v0.7.21 startup-loaded icons, not live-switched.

If you see no change after the scan, send screenshots and the new log with
BUILDING target / BUILDING timber retained / OVERLAY VERIFIED lines.
Runtime visual changes are not independently verified here.

ROLLBACK
Exit the game. Restore the backed-up bbpv_building_appearance.lua and
bbpv_hub_menu.lua. To start this patch with the style disabled, set the
plain-text Scripts/bbpv-building-mode.txt to Original before launching.
Do not remove other Workshop files.
