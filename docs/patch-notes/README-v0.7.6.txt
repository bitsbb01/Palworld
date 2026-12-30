BITSBB01 WORKSHOP v0.7.6 - BLUEPRINT PLACEMENT PROTOTYPE
Private cumulative update for v0.7.4 or v0.7.5. Steam Palworld, UE4SS / PalSchema.
Includes v0.7.5 default solid terminal + icon and read-only variant gear diagnosis.
No other mods, no hotkeys, no .pak, no DLL and no external menu.

FIRST TEST (use a backup or test world)
1. Close Palworld. Back up your saves and Workshop files.
2. Extract into Pal/Binaries/Win64/ue4ss/Mods, merging/overwriting. Keep all
   previously installed Workshop files, and do not install LazyBuilder.
3. In a standalone world, place one ordinary, square wooden or stone
   foundation on flat open ground well inside your own base. Metal is also
   listed where its native row and ownership can be confirmed.
4. Stand near the center of the foundation. Leave at least a 12 m clear area
   around it. Do not use a foundation with furniture or on uneven land.
5. ESC > Bitsbb01 Workshop > Base & Building > Advanced building
   > Building blueprints.
6. Start with Calibration tile. Click Check placement. It plans one adjacent
   square at a 4 m grid interval in the foundation's local orientation.
   Rotate 90 degrees and preview again if the direction is blocked.
7. If successfully checked, "Build now" is enabled under Confirm FREE build test.
   This is an explicit experimental player-owned native spawn route; material
   deduction and normal construction rules are NOT proven. Test only in a
   disposable world. Press Build now once, close the menu, and wait.
8. Open the same page to check the status. The builder waits for an actual
   matching owned base object after the native request; it does not blindly
   spawn multiple copies. It stops on rejection, timeout or loss of context.
9. If the tile is correct, test Small courtyard, Workshop platform, Walkway,
   or L-shaped deck from a new clear anchor. Dismantle pieces normally if
   desired. Cancel stops future work; it never auto-deletes placed objects.
10. Send UE4SS.log with BLUEPRINT lines. If preview refuses, do not try
    forcibly bypassing the check. The log shows the failed condition.

LAYOUTS (each uses the existing anchor)
Calibration tile: one new foundation.
Small courtyard: 2 x 2, three new foundations.
Workshop platform: 3 x 2, five new foundations.
Walkway: 4 x 1, three new foundations.
L-shaped deck: five total, four new foundations.
These are original layouts, not copies from another blueprint mod.
No imported third-party layouts, houses, furniture or base capture yet.
Blueprint costs shown are only indicative vanilla costs; the experimental
spawn route might not consume materials. No inventory editing.

SAFETY DESIGN
- Runtime remains idle until explicit Preview/Confirm; no new hotkeys.
- Requires standalone local authority, a valid native map manager and function,
  an owned native foundation, a matching loaded building data row, and a
  nonzero base ID. Every target must remain within the same base.
- Rejects occupied centers, unsupported ground or steep slope using five native
  traces; no clearing resources, overlapping or spawning outside the base.
  This bounded check is not a full native collision solver.
- A debug wireframe is requested for preview. Shipping builds can suppress
  debug drawing, so only the menu status/plan evidence is guaranteed by the code.
- Calls the declared UPalMapObjectManager::RequestSpawnMapObjectByPlayer_Server
  with the actual anchor's map object ID and local player UID. The first
  request's presence, exact UE4SS marshaling, material cost, support, saved
  ownership and persistence MUST be tested in Palworld. A returned success
  alone is not treated as a successful placement; verifies live model/owner/base
  and position; no automatic retry or removal.

VERIFICATION
21 offline Lua test scripts passed, including the full preexisting suite and
planner / mocked native request sequencing. No Palworld executable available
here. Blueprint feature is experimental, not a finished LazyBuilder equivalent.
No original LazyBuilder/Reticle Overhaul files altered or distributed.
No uploads to GitHub; this is a private local update.

ROLLBACK
Restore v0.7.5 main.lua and bbpv_hub_menu.lua from your backup. Delete
bbpv_blueprints.lua and bbpv_blueprint_planner.lua if desired. Other features
are unchanged. Real placed objects are native world objects: dismantle using
the normal game system, or restore the test-world backup if required.
