Bitsbb01 Workshop v0.7.26 - F6 builder, remote terminal placement and mine levels
INCREMENTAL TEST PATCH, not full Workshop. Steam Windows / UE4SS / PalSchema.
Requires previous working Workshop with Paldium Mining Sites I and II (v0.7.15).
Includes all builder module scripts and 30 original thumbnails so it also repairs
a missing bbpv_builder_runtime.lua. Install v0.7.25 separately for coal/quartz.
Exit the game, back up saves and Mods, merge the two Bitsbb01 folders and the
PalSchema/mods subfolders into UE4SS Mods. Keep all existing unrelated files.
Do not reactivate FreeStructures. Move external LazyBuilder outside Mods for
this test so only one F6 builder provider registers keys.

Builder: F6 opens catalogue; select material and plan. UI-only mode and named
gameplay input lock must succeed before showing gallery. Q/E pages, F6 exits;
F8 cancels; all mouse hit areas and descriptions have bounded space. Closing
returns gameplay after a short click-release delay; move/aim freely, arrow
keys rotate or adjust height, F7 pins then F7 confirms. Do not use world clicks
to place: ordinary mouse combat is not overridden after the catalogue closes.
If input lock fails, the catalogue stays closed; check log. Cancelled or finished
status clears; a map transition does not leave a permanent "World changed".
Still a free-placement experimental queue; no full mesh projections.

Mine unlocks: I level 5; II level 17. Recipes, IDs, costs, output, PIDF flag,
all unrelated technology and previously unlocked mines are unchanged by patch.
Actual tech grid needs live check.

Buildable Palbox Control Device (row BaseCampWorkerExtraStation):
Changes only bIsInstallOnlyHubAround and bIsInstallOnlyOnBase to false via
PalSchema. Does not change base membership/ownership, the normal terminal,
recipes, radius, camp limits, or any other building. No global building bypass.
The read-only Bitsbb01RemoteTerminalCheck module reports the two flags in the
live table. Test in a disposable standalone world: build one on clear terrain
outside all base boundaries, finish construction, then try normal interaction.
If it places but cannot open, the stock device may need an existing camp
association; do not move Pals or rely on access until this is tested. Send the
new UE4SS.log and report whether placement, completion and interaction work.
This is NOT the separate portable RemoterPalbox inventory item.

Offline mock tests passed. No live Palworld executable available here.
Rollback: backup first; dismantle any experimental device outside the base
while it is accessible on the test world. Exit; remove only
PalSchema/mods/Bitsbb01RemoteTerminal and Bitsbb01RemoteTerminalCheck.
Restore previous builder files, thumbnails as needed, mine order Lua, and the
two Paldium mining site JSON from backup. Restart. Do not delete custom mine
IDs or remove custom species from a production save.
