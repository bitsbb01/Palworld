Bitsbb01 Workshop v0.7.24 - Expanded F6 Builder (Phase 2 test preview)
==================================================================

This is an incremental patch, not a full Workshop installation. It updates
the existing v0.7.8 F6 Builder module and works independently of the
v0.7.22 wild-resource and v0.7.23 saved-building-style patches. No other
Workshop modules, settings, or building/resource assets are replaced.

INSTALL
1. Close Palworld and back up your world saves and current Workshop mod.
2. Extract this ZIP into Pal/Binaries/Win64/ue4ss/Mods, merging the
   Bitsbb01PalVariants folder. Replace the three updated builder scripts.
   Keep all earlier Workshop files, including bbpv_blueprints.lua and the
   original BuilderPreviews/01.png through 18.png.
3. If you have a separate F6 builder mod running, disable that mod's F6
   handler or disable it for this test; don't run two builders together.
4. Start Palworld once. Builder controls do not require further restarts.

WHAT IS NEW
- 30 original built-in designs (12 added), with 3 material choices.
- Six glazed designs use native window walls where the relevant row exists.
- Footprint, door/window outlines, remaining count, and a guarded queue.
- Pin and inspect the projected design before confirming placement.
- Matching manually placed pieces are removed from the remaining plan.
- Previously confirmed pieces must still be present as the queue progresses.

FIRST TEST
Start in your own loaded single-player base, on flat clear ground, with
at least one existing native building in that base.
1. Press F6 and select Single tile (one foundation) and Wood.
2. Aim at the ground; use arrow keys to rotate or change elevation.
3. Press F7 once to validate and pin the plan. NO building is created yet.
4. Walk around the pinned outline and check position. F8 cancels. To
   reposition, select the plan again in F6.
5. Press F7 a second time to revalidate and start placing missing pieces.
6. Test a small roofed room before trying the larger plans. Try a glazed
   cabin only after walls and roofs are confirmed to work.

F8 stops any further requests, not any request already issued. Existing
pieces are left untouched. A completed or cancelled queue never deletes
buildings. Native placement is a FREE TEST placement path inherited from
the previous prototype, not a normal inventory-charging building system.

STATUS AND LIMITATIONS
This patch is offline tested with Lua syntax and mock native placement tests.
Actual in-game HUD drawing, native windows/walls/roofs, orientations, and
every placement outcome still need testing in your game. The outline is a
screen-projected 3D schematic, not a translucent full-mesh hologram; 256
line widgets maximum, created gradually. It is not PWProjection integration.
Matching manual builds requires owner/base/row, expected position and
rotation; there is no automatic snap or forced placement. Plans are single
storey, with normal preflight/obstruction/support safety checks; support
and placement restrictions have not been removed. No automatic retry of an
unconfirmed native placement. The existing Custom.tsv import remains
available for original or authorized layouts. No save-file editing.

If the builder doesn't appear, preview is missing, or the queue stops,
send your UE4SS.log (F6 BUILDER and F6 BUILDER UI entries are especially
helpful), and the plan/material, screenshot and whether it stopped on pin
or after second F7.

ROLLBACK
Restore bbpv_builder_catalog.lua, bbpv_builder_runtime.lua, and
bbpv_builder_menu.lua from your prior installed F6 builder backup. Remove
new bbpv_builder_projection.lua and BuilderPreviews/19.png to 30.png.
The other Workshop modules and your placed buildings are not removed.
