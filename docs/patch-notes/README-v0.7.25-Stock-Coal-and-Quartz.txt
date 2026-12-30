Bitsbb01 Workshop v0.7.25 - Stock coal and quartz
================================================
Requested visual variety: wild coal/charcoal rock is now excluded from
the mineral-overlay allowlist. Pure quartz was not enabled in v0.7.22
and remains unchanged. Native coal mesh SM_RockCoal and all quartz
meshes are excluded even when a matching native rock actor is loaded.
Only verified iron ore and sulfur retain their mineral overlays:
irregular angular iron deposits and golden sulfur crystals. Existing
small/large Paldium nodes and Paldium Mining Sites I and II retain the
same crystal decoration. No native mesh, collision, drops, respawn,
recipes, mining yield or save file is modified by the visual addon.
Read-only diagnostic classification remains unchanged.

INSTALL: close Palworld entirely, back up your save and existing
Bitsbb01PaldiumCrystals folder. Merge the ZIP into
Pal/Binaries/Win64/ue4ss/Mods, replacing matching files. Older unused
OreCoalBase.png and OreQuartzBase.png can be left alone or removed.
Restart once to discard previous transient overlay components. The
patch does not change the separate builder, terminal, mining-site
definitions or building styles.

TEST: inspect a wild coal rock and quartz (if available). Both should
retain their stock appearance, with no additional overlay spikes.
Inspect Paldium, iron and sulfur and mine normally. If you still see
added protrusions on coal from another mod, inspect that mod separately.
Rollback: restore your backed-up prior Bitsbb01PaldiumCrystals folder
with the game closed. Offline Lua regression and syntax tests pass;
actual game appearance needs in-game confirmation.
