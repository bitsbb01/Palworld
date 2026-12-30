BITSBB01 WORKSHOP — v0.7.22 WILD ORE GEOLOGY FIX (TEST)
For the existing working Workshop installation. This ZIP replaces only the
Bitsbb01PaldiumCrystals mod. It does not replace any PalSchema mining sites,
building appearance files, menus, other modules, or original game assets.

WHAT CHANGED
The user's UE4SS(20261230-031209).log identified the actual native wild meshes:
  Iron ore: SM_RockSteel, BP_MapObject_DamagableRock0002_C
  Coal:     SM_RockCoal, BP_MapObject_DamagableRock0004_C
  Sulfur:   SM_RockSulfur, BP_MapObject_DamagableRock0006_C
All three meshes reside in /Game/Pal/Model/Prop/Resource/Rock/.
The previous SM_Ore_* entries were for different assets, including dropped
items. Only the exact runtime-confirmed mesh + actor-class pairs are admitted.
Iron and coal receive original irregular angular mineral deposits, sulfur
receives original protruding golden crystal clusters. Native rock geometry,
collision, mining behavior and yield remain unchanged. The same bounded
overlay backend, geometry, textures, configuration, and standalone checks
as v0.7.19/21 are retained. No new scans or native hooks are introduced.
Pure quartz is still unconfirmed and is intentionally not changed. Read-only
diagnostics remain active and now ignore unrelated resource pickups.

INSTALL / TEST
1. Exit Palworld fully. Back up your save and the current
   Pal/Binaries/Win64/ue4ss/Mods/Bitsbb01PaldiumCrystals folder.
2. Extract into Pal/Binaries/Win64/ue4ss/Mods, merge the
   Bitsbb01PaldiumCrystals folder and overwrite its matching files.
   Leave all other Workshop modules installed.
3. Load your standalone world and approach the three wild ore types.
   Stay nearby long enough for the existing scan (30–60 seconds or more
   in dense areas). Look for distinct protruding minerals, then test mining.
4. Send screenshots and the latest UE4SS.log. Successful application
   logs "visual attached oreSteel", "visual attached oreCoal", or
   "visual attached oreSulfur". If you find quartz, stand nearby to
   collect an ORE DISCOVERY (read-only) log entry.
5. Rollback if needed: close Palworld and restore the backed-up
   Bitsbb01PaldiumCrystals folder, or disable only that mod.

OFFLINE VERIFICATION
Exact observed mesh/class pairs and dropped-item exclusions checked.
Paldium and custom mining-site matching regression tests passed.
Existing geometry determinism, surface normals, bounds, mock noncolliding
attachment, cleanup and failure handling tests passed. The Palworld game
itself has not been run here, so actual material and overlay readback
still require your in-game test.
