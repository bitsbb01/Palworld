BITSBB01 WORKSHOP v0.7.16 — PALDIUM CRYSTAL GEOLOGY
Incremental test addon over v0.7.15 Paldium Mining Sites.

INSTALL
Close Palworld. Back up world and Mods. Extract into
Pal/Binaries/Win64/ue4ss/Mods, merging and overwriting only included files.
Start Palworld. No menu change. The new cosmetic addon is enabled by default.
The included mine config turns off v0.7.15's experimental native-rock
substitution, replacing that appearance attempt with the crystal overlay.
Both mining-site unlocks, output, cost, workload and icons remain unchanged.
Doors, settings, foundations, variants, and all other Workshop modules
are left as installed.

WHAT IT DOES
Original faceted cyan-blue crystalline prisms are generated procedurally
and embedded into the existing rocks so they protrude in varied clusters.
The sizes, lean, rotations and layout vary deterministically by position.
Native rock appearance, harvesting, collision, resource drops, respawn,
HP and shared asset/material data are not deliberately changed.
Original crystal base and glow textures are included. A native Paldium
material is referenced from the installed game as a donor for a private
dynamic material instance. No extracted game mesh/texture/blueprint is
distributed in the archive.

The FModel export confirms these exact assets:
  /Game/Pal/Model/Prop/Resource/PalCrystal/SM_PalCrystalL.SM_PalCrystalL
  /Game/Pal/Model/Prop/Resource/PalCrystal/SM_PalCrystalM.SM_PalCrystalM
  /Game/Pal/Model/Prop/Resource/PalCrystal/SM_PalCrystalS.SM_PalCrystalS
  BP_PalMapObjectSpawner_PalCrystal (DamagableRock0005)
  BP_PalMapObjectSpawner_PalCrystal_Small (DamagableRock0017)
  BP_BuildObject_CopperPit: RockA/B/C individual static mesh components
  BP_BuildObject_CopperPit_2: combined SM_StonePitLarge mesh
Wild targets must be a native non-building PalMapObject with a
DamagableRock numeric ID AND an exact Paldium mesh path. Custom mining
site targets must have their exact BB01 custom building IDs, exact
source actor class, and confirmed stock mine mesh. Vanilla ore mines,
stone and other minerals are excluded.

Standalone worlds only. Streaming-aware: all eligible nearby loaded
nodes are considered, with 120m creation distance, 160m removal distance,
72 active component cap and two creations per half-second tick. Nearby
streaming nodes are discovered in batches and by known map-object callback.
Distant/unloaded nodes get overlays as the player moves through the world,
not through a permanent rewrite of every map asset. The cosmetic overlay
is intended to disappear when the original becomes hidden, depleted or
unloaded. Native visibility/collision is never set by this addon; only the
owned overlay is toggled. Mining sites also use cosmetic accents.

CONFIGURATION
Bitsbb01PaldiumCrystals/Scripts/bbpv_crystal_config.lua
WildNodes=true, MiningSites=true. Separate booleans allow either type to be
disabled before startup. The native model remains visible if the procedural
mesh component, verified bounds, texture import, target identification, or
appearance readback is unavailable.

TEST
Please check one small and one large wild blue Paldium node, their appearance
when mining them completely, the two mines if built, and that a regular Ore
Mining Site looks unchanged. For troubleshooting send UE4SS.log; relevant
lines begin [Bitsbb01PaldiumCrystals] and report successes/rejections.
Offline Lua tests verified exact asset filtering, deterministic varied
geometry, collision/replication-disabled child creation and cleanup in
mock objects, and preservation of the original component. Palworld itself
was not available, so native loading/appearance/respawn must be tested.

ROLLBACK
With Palworld closed, remove only the new Bitsbb01PaldiumCrystals folder.
The two mines and their output will remain installed. To restore the old
v0.7.15 experimental native-rock appearance attempt, optionally restore
bbpv_paldium_mine_config.lua from the v0.7.15 zip. No save changes needed for
this cosmetic addon. Do not remove the existing PalSchema mines from a save
that contains them.
