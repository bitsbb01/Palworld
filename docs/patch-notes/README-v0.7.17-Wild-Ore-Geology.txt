BITSBB01 WORKSHOP v0.7.17 — WILD ORE GEOLOGY
Incremental cosmetic addon over v0.7.15 or v0.7.16. Includes the complete
v0.7.16 Paldium crystal addon plus the new ore shapes and materials.

INSTALL
Close Palworld, back up world and Mods, then extract this ZIP into
Pal/Binaries/Win64/ue4ss/Mods, approving overwrites. No additional mod
folders are needed if v0.7.16 is already installed. The existing Paldium
mining site config is included to disable the older experimental rock swap.
This patch does not replace the rest of Workshop or its dependencies.

NEW WILD ROCK APPEARANCE
* Ordinary ore (SM_Ore_Steel): multiple irregular bronze/copper-coloured
  angular metal deposits protruding from the host rock.
* Coal (SM_Ore_Coal): chunky charcoal-black outcrops.
* Quartz (SM_Ore_Quartz): pale faceted crystal clusters.
* Sulfur (SM_Ore_Sulfur): golden-yellow multi-faceted deposits.
The original blue Paldium accents and Paldium Mining Sites I/II are retained.
Generated geometry has deterministic variation per location. Existing rock
meshes remain visible; the original deposits, HP, mining hitboxes, drops
and respawn are not deliberately modified. Ordinary buildable mining sites,
resource recipes, core gameplay and other Workshop modules are unchanged.

The four ore asset paths and their common material were confirmed in the
supplied FModel export at /Game/Pal/Model/Prop/Resource/Ore/. No game assets
are included. Original generated geometry and four original colour-gradient
PNG textures are used with the installed game's ore material as the donor
for private dynamic material instances. No shared native material is edited.

SAFETY / SCOPE
Standalone worlds only. Wild nodes must be verified non-building
PalMapObjects with exact mesh paths, valid DamagableRock numeric IDs,
authority and matching world. The specific ore actor IDs were not present
in the export: if a different ID is used in the installed game, those nodes
are not modified and the log records rejected candidates. No guessing or
broad replacement of unrelated rocks. Other ore types are not included.
As in v0.7.16, one shared bounded scanning system checks loaded nearby nodes
(120m creation/160m release, up to 72 active overlays, two creations per
half-second tick). A distant/unloaded rock is handled as the player nears it.
Children have no collision/replication and are hidden/removed on depletion,
streaming or distance; native parent state is never deliberately changed.
Failed mesh/material validation retains the original native appearance.

CONFIGURATION
Bitsbb01PaldiumCrystals/Scripts/bbpv_crystal_config.lua
WildNodes=true, WildOre=true, MiningSites=true
Each category is independently enabled by default. Set WildOre=false to
disable the new ore cosmetics before startup. No new menu or gameplay
setting.

TESTING
Offline Lua checks passed for 9 geometry types, exact target validation,
240 varied ore deposit layouts, deterministic geometry, finite coordinates,
normals, UVs, noncolliding/nonreplicated child attachment, and simulated
cleanup/failure handling. All PNGs checked as 256x256 8-bit RGB.
Palworld is not installed in the build environment; appearance, native
asset/material loading, harvesting and respawn have not been tested in-game.
Please visit a wild ordinary ore deposit; check appearance, mine it until
depleted, and verify it disappears normally. Check coal/quartz/sulfur when
convenient. If unchanged or abnormal, send UE4SS.log: relevant messages
start [Bitsbb01PaldiumCrystals]. The new startup message contains v0.7.17.
The overlay's size/material and strict wild-actor targeting can then be
adjusted using actual runtime evidence. Prior Paldium mining and ore
production functionality does not need to be retested from scratch.

ROLLBACK
Close Palworld and overwrite Bitsbb01PaldiumCrystals with v0.7.16, or
set WildOre=false while keeping the Paldium addon. To remove the entire
cosmetic addon, remove Bitsbb01PaldiumCrystals only. Keep the installed
PalSchema mining-site modules if the save contains their buildings.
