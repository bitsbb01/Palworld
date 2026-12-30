BITSBB01 WORKSHOP v0.7.13 - AUTOMATIC DOORS DEFAULT ON

Incremental patch over v0.7.12 (also compatible with the existing door
module installed by the earlier Workshop release).

INSTALL
1. Close Palworld.
2. Extract into Pal/Binaries/Win64/ue4ss/Mods, merging the
   Bitsbb01PalVariants folder and overwriting bbpv_doors.lua.
3. Start Palworld and load your world. No settings or preparation CMD
   are required for this door patch.

Automatic opening and closing default to ON. On first use, previous
door mode bits are upgraded to ON/ON, but the previous close delay is
retained (3 seconds on a fresh install). Any subsequent preference
changes are stored in bbpv-doors-mode-v2.txt and survive restarts.
Map transitions clear only transient door tracking, with a short
two-second pause, not your settings.

Existing ownership, lock, distance, authority and standalone-world
checks remain unchanged. No other Workshop modules, including the
foundation fix, are changed.

Verified offline with Lua mock tests. Actual gameplay still requires a
Palworld test.
