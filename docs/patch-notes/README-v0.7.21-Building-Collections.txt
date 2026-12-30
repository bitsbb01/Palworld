BITSBB01 WORKSHOP — v0.7.21 TIMBER & BUILDING ICONS
Incremental update for the existing Workshop installation, not a full mod.
Requires the previous working stone/metal appearance pack (v0.7.4 or
later), its geometry backend, and the current Workshop menu and modules.
Compatible in intent with the v0.7.19 wild-rock hotfix and v0.7.20 updates;
the game itself has not been available for a live verification.

INSTALL
1. Close Palworld. Back up your save and current UE4SS Mods folder.
2. Extract this ZIP into Pal/Binaries/Win64/ue4ss/Mods and merge folders.
   Overwrite the affected files only. Do not delete earlier Workshop mods.
3. Enter your standalone world. ESC > Bitsbb01 Workshop > Base & Building
   > Advanced building > Building appearance. Select Timber & glass,
   or All three collections. Stone, Metal, and Stone & metal remain
   available. Appearance is a live nearby preview, not a global mesh swap.
4. Wait for the nearby scan and replacements to appear. Test a timber
   wall, window, foundation, roof and door, then restore originals.
   The existing safety cap is 16 nearby pieces, at most one attachment
   per tick. Unrecognized or unverifiable native pieces remain unchanged.
   If timber pieces do not appear, send UE4SS.log with BUILDING messages.

INCLUDED
- 21 original timber visual meshes: timber frames, plank surfaces,
  foundations, wall and roof variants, a glazed window and door,
  stairs, pillars and fencing. No construction recipes, collision or
  progression rules changed.
- 34 stone/metal and 20 timber icon replacements rendered from the
  actual collection geometry, including assembled doorways.
- The existing stone and metal geometry is NOT duplicated here.
- The two independent icon-only PalSchema mods do not edit recipes or
  technology tables. Unmatched stock pieces retain stock icons.
- Geometry mode changes are live. Icons are loaded by PalSchema on game
  startup and are not linked to the live preview selection. To use stock
  icons, close the game, remove the appropriate new icon mod folder
  (Bitsbb01StoneMetalIcons or Bitsbb01TimberIcons) from
  PalSchema/mods, and restart.

ROLLBACK
Close the game. Restore the backed-up bbpv_building_appearance.lua and
bbpv_hub_menu.lua. Remove the new bbpv_timber_fit.lua and
bbpv_timber_manifest.lua, timber-only geometry/textures listed in
Buildings/timber-manifest.json, and the two new icon mods. Do not remove
the preexisting stone/metal assets or other Workshop modules.
The preview is rendered offline from the geometry. In-game shaders,
native mesh matching and attachment behavior still require live testing.
Offline geometry, menu, icon reference and mocked runtime tests passed.
