BITSBB01 WORKSHOP — v0.7.21 WILD ORE DIAGNOSTICS
Standalone diagnostic update for the working v0.7.19 Wild Rock Hotfix.
Do not install v0.7.18 again. The Paldium visuals that worked in v0.7.19
are preserved, with no change to ore attachments or resource behavior.
This is not yet a fix for iron, coal, sulfur or quartz.

1. Close Palworld and back up Mods/Bitsbb01PaldiumCrystals/Scripts/main.lua.
2. Extract this ZIP into Pal/Binaries/Win64/ue4ss/Mods and merge folders.
3. Start the game, enter the world, approach each of the unchanged wild
   ore types (iron/ore, coal, sulfur, quartz) and stay nearby for 30–60
   seconds or until existing resource scanning has run. Do not mine the
   nodes first. Take a screenshot if practical.
4. Exit and send the newest UE4SS.log. Look for ORE DISCOVERY (read-only).

The diagnostic uses the hotfix's existing bounded component scan and
rock callback. It records mesh and owner-class names, at most 32 unique
matching observations per world, excludes dropped items, and introduces
no new world scans, actor hooks, collision changes or attachments.
The previous log confirmed Paldium attachments but found no eligible
wild ore actors. The only steel mesh was on a dropped-item actor.
This addition is designed to find the correct native wild node paths
without repeating the unsafe broad discovery in v0.7.18.
Offline diagnostic tests passed; runtime results are not yet verified.

Rollback: close the game, restore the backed-up v0.7.19 main.lua and
remove bbpv_ore_diagnostic.lua. All other modules remain unchanged.
