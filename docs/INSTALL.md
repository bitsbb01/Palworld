# Install, test and roll back

Target: Palworld Steam for Windows, development build v1.1.0.106683. UE4SS and compatible PalSchema must already be installed for the Workshop suite. Check runtime versions and compatibility independently; the game has not been executable in this development workspace.

1. Exit Palworld completely. Back up the world saves and the current UE4SS Mods directory.
2. Check the exact prerequisites in the chosen patch README. None of the ZIPs is a clean, comprehensive installation.
3. Merge just that patch into `Pal/Binaries/Win64/ue4ss/Mods/`. Keep unrelated modules, private authorized assets and existing preference text files.
4. Start once and test in a disposable standalone world. Use ESC > Bitsbb01 Workshop for runtime settings. F6 opens the original builder; move competing LazyBuilder folders outside Mods before testing.
5. Test one feature at a time, record actual behavior, and verify a restart if persistence matters. Read `UE4SS.log` locally. Redact personal paths, identifiers, chat and unrelated content before sharing diagnostics publicly.

Do not install multiple providers that do the same thing. Most runtime preferences can change without additional restart, but installing Lua code, registering new Pal/item/building rows and icons, and certain PalSchema table changes require restarting. The v0.7.12 one-time preparation needs the matching earlier installation, and only migrates hash-verified Workshop files. Free Structures remains disabled to protect standard foundations.

## Latest suggested test sequence

- v0.7.23: verify restored selections, nearby timber/stone/metal geometry after a delay, and normal foundations.
- v0.7.25: verify coal and quartz are stock; confirm Paldium, iron and sulfur decorations and normal mining.
- v0.7.26: install complete builder fix and test F6 (verify no weapon fire in gallery), Q/E, F6 exit, movement, F7 pin/confirm. Test the separate buildable remote terminal on a backup world outside base and verify interaction, not only placement. Inspect `Bitsbb01RemoteTerminalCheck` logs. Look for mines at level 5 and 17.
- v0.7.24: F6 → Single tile → F7 pin → inspect → F7 confirm → F8 as required. Then test a small room, wall, roof, and glazed plan.
- Separately retest expeditions, Pal gear, technology reward events, work and weight after runtime readback.

## Rollback

Close Palworld. Restore the backed-up module files from the preceding working revision; for 0.7.26 follow the included rollback instructions (remove only the new remote placement and read-only diagnostic modules; restore changed builder and mine files), for 0.7.25 restore only Bitsbb01PaldiumCrystals, for 0.7.24 restore previous builder scripts and remove the new projection script and thumbnails 19–30, for 0.7.23 restore the two building and hub scripts (or save Original before startup). Do not remove custom species, item, or building definitions on a save containing those IDs without a backup and migration plan. Cancel queues before changing settings. Never overwrite originals from the base game or wipe unrelated mods.

See the [per-patch notes](patch-notes/) for specific rollback and diagnostics.
