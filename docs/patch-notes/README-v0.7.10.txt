BITSBB01 WORKSHOP v0.7.10 — SAVED PREFERENCES & RETAINED DISPLAY
Private incremental update. Requires your working installation through
v0.7.9, not a standalone replacement. Close Palworld, back up your
saves and Workshop mod folder, then extract into
Pal/Binaries/Win64/ue4ss/Mods and merge/overwrite. Preserve existing
preferences, assets and PalSchema modules. Check v0.7.10 in UE4SS.log.

YOUR TEST LOG (UE4SS(9).log)
- Native camp AreaRange verified 8750 -> 17500 cm; exit reset choice to 1x.
- All 12 native Pal bed components received 5x, but previous code did not
  persist the setting and disarmed it on map exit.
- Revive confirmed 2.5 min native readback.
- Work and weight saved selections but discovery returned subsystems=0.
  Neither multiplier was actually applied.
- Terminal initial frame readback passed then the pulse texture became
  unavailable roughly 1.4 seconds later, consistent with lost GC references.

WHAT CHANGED
1. Base radius: explicitly Apply your preferred value ONCE in v0.7.10.
   Then it is automatically reselected after restart/map load and applied
   after native verification. The former version did not save your choice,
   so 5x cannot be recovered retroactively. Original restores exactly the
   acquired vanilla/native value. No global default or save file writes.
2. Pal beds: select your preferred multiplier ONCE in v0.7.10. It is saved
   and reapplied after boot/map load; 5x should stay selected. Counts
   verified Pal beds only; ordinary human beds aren't modified.
3. Pal work and precise item weight: retain previously selected values.
   The live lookup first uses the active game instance's context-bound
   subsystem getter (Unreal SubsystemBlueprintLibrary), then the verified
   enumeration path. It still requires live and cached fields to agree;
   no guesses, no fake success or save-file edits. The menu now separates
   "saved; not applied" from "live + cache verified". Failed lookups
   automatically log raw candidates, class, library, getter and context.
   The new getter has only been validated in a mock here, not in Palworld;
   if not supported by the actual game build, the rates remain unavailable.
   The original native title slider is unchanged and still may round.
4. Palbox animated display: two more contrasting cyan-blue edge pulses
   change 800 atlas pixels each, leaving text, body and UVs unchanged.
   The controller holds original/pulse textures using 3 verified private
   native material override slots beyond actual mesh sections, avoiding
   unreferenced textures dropping during garbage collection. No rooting,
   per-tick imports, mesh rebuild or physical light. Animation is limited
   to nearby terminals (20m, up to 4 per loaded set), 1 second per frame.
   If native slot retention fails, retains static display safely.
   "ON / edge pulse verified" indicates native readback. Off is static.
5. All other Workshop features, original classic throw, gear handling,
   F6 builder, stone/metal, equipment, sphere/elemental content unchanged.

TEST IN ONE SESSION
Select 5x base radius and 5x beds once, return to title, then reopen your
world. Both should retain selection and apply within a few seconds. If
desired, exit/restart once to verify file persistence as well.
In Pal recovery & work, check previously selected 10x / 0.01 (or chosen
values). If "saved; not applied", send the UE4SS.log; diagnostics are
automatic so no extra scans required. "live + cache verified" still
requires actual gameplay checks (same Pal/Crusher recipe, new stack).
At the active terminal, watch the two screen edges for several seconds.
Check log for "animation retained 3 textures" and no later fallback.

Offline Lua mock suite and generated atlas pixel-difference checks passed.
The game executable is unavailable here; actual native getter/material
slot support, visible pulse and live gameplay improvements remain to test.
No GitHub uploads or third-party mods required by this patch.
