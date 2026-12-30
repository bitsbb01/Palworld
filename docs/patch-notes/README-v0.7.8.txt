BITSBB01 WORKSHOP v0.7.8 — F6 BUILDER & TERMINAL DISPLAYS
Private experimental update for Steam Palworld v1.1.0.106683.
Requires your existing complete Workshop installation updated through v0.7.7.
Not a standalone replacement for v0.6.4 or the accumulated private assets.

INSTALL
1. Close Palworld. Back up your saves and the existing Workshop folder.
2. Extract ZIP into Pal/Binaries/Win64/ue4ss/Mods and merge/overwrite.
   Keep PalSchema, all installed Workshop modules and assets, and preferences.
   No external blueprint mod, PAK, or Unreal Editor needed for this update.
3. Enter a backed-up SINGLE-PLAYER test world. Verify v0.7.8 Workshop ready
   in UE4SS.log. Keep LazyBuilder disabled to avoid overlapping shortcuts.

F6 BUILDER
F6: open the dedicated in-game picture catalogue during gameplay (not ESC).
Pick Wood, Stone or Metal, then click a layout. There are 18 original
schematics over three pages. The selected plan shows a footprint/outline
at the aim point, with height and piece count. Cyan is a preliminary check;
red means overlap or outside the base. F7 performs full fresh terrain and
native row checks; F8 stops. Left/right arrows rotate, up/down adjust height.
The outline shows remaining pieces as the verified native queue progresses.
For the first test, choose Single tile in your own base on clear flat
Landscape terrain. The base must contain at least one locally-owned
native build object. Stay near the site. Once placed, open F6 again and
test Starter deck. Only then test a roofed cabin. These are FREE experimental
placements via the native manager, not a normal resource-paying build.
No existing object deletion, terrain clearing, save editor, or auto-undo.
Placed pieces remain if you cancel; use the game's normal dismantle mode.
No multiplayer. The queue waits for unique native-object readback, never
retries unclear placement, and stops on context/terrain/ownership changes.

Projection uses native HUD line widgets projected from world coordinates
(with native DrawDebugBox fallback). It is a schematic wireframe, not an
imported full-mesh ghost. UE shipping builds may suppress debug drawing;
HUD mount, UMG image/position APIs, focus, F-key bindings, visible outline,
camera trace, wall/roof native IDs and placement height still require
in-game testing. Existing logs only verify legacy wooden foundation placement.
If F6 does not open or outlines are absent, send the UE4SS.log containing
F6 BUILDER UI / F6 BUILDER lines; do not install another mod to make it work.

Optional original/authorized MapPal designs:
MapPal's open-source PST-style JSON export can be converted locally with
Python 3 (stdlib only). See BuilderPlans/README.txt. No save import/write.
Catalogue is limited to 12 custom single-storey layouts, maximum 64 pieces
each. MapPal coordinate conventions 400 cm / 200 cm edges / 325 cm rise.
Importer has been tested against a synthetic PST-style fixture, not a
real exported file from the user's machine. Unsupported imports fail.
PWProjection and Lazy Builder are workflow references, not dependencies.
PalworldBases/PalworldBasePlanner are useful for designing your own
layouts; no scraping, copied third-party blueprints, or automatic site import.
References:
https://www.nexusmods.com/palworld/mods/5899 (PWProjection)
https://mappal-palworld.vercel.app/
https://github.com/irehsrg/mappal-palworld (MIT)
https://www.palworldbases.com/
No third-party code or design assets copied from these references.

TERMINAL
Fixed Designer appearance remains the default (an explicit Original
preference is preserved). The new atlas puts original cyan interface
graphics on both existing display UV islands: PALBOX / TERMINAL ONLINE and
READY. Body/trim unchanged. A software render of the actual model verifies
texture orientation; see Documentation/Terminal-Display-Preview.png.
This is a bright display texture, NOT confirmed emissive lighting or
live data. No coupling to equipment collections. No new geometry or PAK.

PAL GEAR
The latest log found 82 rows but learned 0, with 16 gated at level 21.
Previously combined gate often stopped before any request. This update
reads the exact native single-gear row then checks scalar level/cost through
either native reflected getter. It logs each gate's native return values.
It still requires non-denied status and verified zero cost, queues one
native unlock, waits for readback and restores cost. If native capture gates
deny gear, no unsafe save/capture edits are attempted. Actual successful
unlock of variant-only/uncaught Pal gear remains unconfirmed. Technology
unlock is intended at the native level, not a free crafted item. Send
AUTO PAL GEAR gate detail lines if the Technology tab still shows Unknown.
No other changes to classic throwing, spheres, variants, equipment,
stone/metal replacements, construction presets or other preferences.

OFFLINE VERIFICATION: 25 Lua test scripts (including new builder, menu,
and alternate gear native getter tests) + Python importer/preview checks.
The executable is not available here; no actual in-game tests performed.
No GitHub uploads, no original Palworld assets added.
