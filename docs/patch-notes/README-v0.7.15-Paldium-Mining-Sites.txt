BITSBB01 WORKSHOP v0.7.15 — PALDIUM MINING SITE I & II
Incremental patch over the installed v0.7.12 Automatic Addons and
v0.7.14 Fast Doors/Paldium Mine update. Not a full Workshop installation.

INSTALL
Close Palworld, back up world saves and Mods. Extract this zip into
Pal/Binaries/Win64/ue4ss/Mods and merge/overwrite all included files.
Do not delete either existing Paldium mine folder or disable other mods.
Restart once so PalSchema can register the new building/technology/icon.

PALDIUM MINING SITE (original custom ID BB01_PaldiumMiningSite)
Level 7, 2 technology points, same costs and work as before.
50 Stone, 20 Wood, 10 Paldium Fragments; three mining workers.
2000 required work per Paldium Fragment.
Basic open-air crystal excavation icon. Original building ID preserved:
existing placed mines are not removed or replaced.

PALDIUM MINING SITE II (new ID BB01_PaldiumMiningSiteII)
Separate building and technology, both original custom IDs remain distinct.
Native Ore Mining Site II blueprint BP_BuildObject_CopperPit_2 is referenced
from the installed game, not redistributed or replaced. The blueprint class
is confirmed by Paldeck; soft path follows the existing native pit convention
and requires in-game verification. 
Level 39, 3 ordinary technology points, 100 Stone, 50 Ingot,
40 Paldium Fragments and 10 Ancient Civilization Parts.
Three mining workers, 10000 HP, 1000 required work per Paldium Fragment
(half Site I's work per unit; actual throughput depends on workers).
Uses the previously approved detailed crystal mine icon.

IN-WORLD APPEARANCE
Both sites attempt an instance-only crystal accent if a uniquely identified
loaded native Paldium resource mesh, compatible mesh bounds, one material slot
and a uniquely identified RockA component are all verified. The helper never
alters shared mesh/material assets or the vanilla Ore Mining Site actor.
If checks fail, the site's native structure and normal production remain.
The detailed menu icons are separate illustrative artwork, not exact renders
of the native building geometry. Full physical crystal appearance needs
in-game testing and possibly a verified deposit mesh path plus the Ore II
component export. The runtime logs PALDIUM component names when needed.
PaldiumDepositMesh in bbpv_paldium_mine_config.lua can be configured with a
verified local native deposit asset path later. No guessed asset is shipped.

SORTING
Runtime build-menu sorting groups I with Stone Pit and II with Ore Mining
Site II if their custom rows and sort keys can be read back. Technology tree
position within each level remains diagnostic only.
Tech levels are 7 and 39; existing terrain and all vanilla tech rows unchanged.

TESTING
Structure, both product rows/IDs, item IDs, both PNGs, Lua syntax, guarded
visual application/rejection, and sorting were verified offline.
Palworld was not run here; confirm that the new model, unlock, build,
worker assignments, production, and physical crystal accents work.
The previous door speed and settings/tech points remain unchanged.
