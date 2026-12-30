BITSBB01 WORKSHOP — v0.7.19 WILD ROCK HOTFIX
This is a surgical replacement of the crashing v0.7.18, derived from the
working v0.7.17 files, not from v0.7.18. Close Palworld and extract into
Pal/Binaries/Win64/ue4ss/Mods, replacing the Bitsbb01PaldiumCrystals files.
Alternatively use v0.7.17 for the known previous behavior. No other
module changes. Keep the two PalSchema mining-site modules installed.

The provided UE4SS.log was from v0.7.17, before the v0.7.18 crash. It
confirms native wild Paldium actors BP_MapObject_DamagableRock0005_C
and BP_MapObject_DamagableRock0017_C with nil model IDs. It also confirms
that dropped items use the same exact meshes, and that the constructed
mine overlays attached successfully. This hotfix accepts only exact
native DamagableRock numeric actor classes (with the existing map-object,
non-building, world and authority checks) AND exact known ore/crystal
meshes. Dropped items and spawners remain excluded. The previous bounded
scan, geometry, materials, placement backend and mine behavior are retained.
The new v0.7.18 camera trace, additional actor searches, spawner logic and
instancing probes are specifically NOT included. No new game API required.

If the game crashes again, close it and restore v0.7.17 or remove ONLY the
Bitsbb01PaldiumCrystals folder. The base mines remain available. Send the
new log and crash context if available. Offline scope, geometry and
backend tests passed, but this hotfix is not verified in Palworld.
