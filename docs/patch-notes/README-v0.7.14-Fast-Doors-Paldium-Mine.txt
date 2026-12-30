BITSBB01 WORKSHOP v0.7.14 — FAST DOORS / PALDIUM MINE
Incremental patch for v0.7.12 Live Settings + v0.7.12 Automatic Addons + v0.7.13 Automatic Doors.
Not a full install.

INSTALL: Close Palworld. Back up Mods and saves. Extract the two folders
in this zip into Pal/Binaries/Win64/ue4ss/Mods, merge and overwrite the
included files. No preparation CMD, deletion or reset of preferences.
Launch Palworld again.

DOORS
Existing working auto-open and auto-close defaults and saved preferences
are preserved. Doors now request opening within 350 cm (previously 140 cm);
approach checks run every 200 ms for loaded doors (previously 1000 ms).
Door discovery is once per second; ownership and lock checks are repeated
before any request. Close only after moving 550 cm from the door and waiting
your chosen delay. The original native opening animation is retained.
Standalone worlds only, own guild's unlocked doors/gates only.

PALDIUM FRAGMENT MINE
Original detailed isometric blue crystal mine icon, 256x256 RGBA.
Only the PNG is replaced. Its existing ID, level 7 unlock, two-point cost,
output and geometry are not changed. The runtime sort module copies the
native StonePit sort ID to the existing custom mine row only if both rows
are verified in the same uniquely identified build table. This is intended
to group it near Stone Pit in the BUILD menu. The TECHNOLOGY grid order
is separate, and exact position next to Stone Pit is not yet implemented
or verified. No tech unlock rows are rewritten. The log includes read-only
level 7 tech row names and tiers when the row-map API is available, for
investigating tech placement in a future patch.

TECH POINTS
Already included in v0.7.12. This patch broadens the local-controller
compatibility check without changing the point multiplier behavior.
Workshop > Pal customization > Lucky & progression > Technology points.
Move slider to Default / 2x / 3x / 4x / 5x and click Apply slider selection.
Preference persists, native reward scalars are adjusted only when numeric
and verified. Applies to future level, travel and boss rewards, not points
already earned. A native field readback does not guarantee reward applied.
Test on a fresh level or travel unlock.

RESTART STATUS
v0.7.12 moved progressive Pal loot, fast expeditions and rapid-build
to live updates (after one-time preparation). World/Pal recovery settings,
door preferences and reward slider are runtime. New skill fruit sources,
crusher recipes, species-wide type shuffle, merchants, world bonus loot,
ranch table variety and tool schematic drop edits remain restart-only.
New mines, hairstyles and other startup-loaded content need a restart.
No broad hot reload and no further changes to foundations, recipes,
elemental variants, terminal effects or any other confirmed working feature.

TESTING
Lua mock tests passed for door distance, open/close, lock/guild guards,
persistent preferences, transition, standalone checks, exact custom sort,
and technology reward multiplier/restore. Zip integrity and image dimensions
checked. Actual Palworld behavior, including in-game menu sorting and
technology reward application, requires gameplay verification.
