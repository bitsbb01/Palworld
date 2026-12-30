BITSBB01 WORKSHOP v0.7.0 — PHASE 2: BASE & BUILDING
Steam Palworld v1.1.0.106683 | UE4SS + PalSchema
Private single-player test. Complete cumulative package: no earlier Workshop or
separate FullSphereSummon, ElementalVariants or equipment add-on required.
No Workshop PAK or external skin menu. Dependencies UE4SS and PalSchema
must already be installed. Do not upload to GitHub or publicly redistribute.

INSTALL
1. Close Palworld. Back up your world save and your current UE4SS Mods.
2. Extract this ZIP into Pal/Binaries/Win64/ue4ss/Mods, merge folders and
   overwrite the packaged files. This preserves local settings not included
   in the ZIP. For a fresh clean test install use an empty Workshop folder.
3. Keep UE4SS + PalSchema itself installed. Do not install or enable the
   original third-party throw/variant/equipment mods alongside Workshop.
   Do not remove Workshop wild-form definitions from a save that has captured
   a variant. Existing 32 pilot variant definitions and their IDs are intact.
4. Launch the game. Use a backed-up disposable single-player save first.

PHASE 2 — BASE & BUILDING
ESC > Bitsbb01 Workshop > Base & Building. The Phase 1 features and
existing equipment and Pal data are retained; this test concentrates on
base controls. The following features do not require separate mods.

FIXED BASE RADIUS (experimental)
Default 1x. Drag the base radius slider to 1–5x in 0.25x steps, then click
Apply slider. The button cycles 0.25x if a native Slider is unavailable.
This multiplies radius (not area), independent of base level. Applies on
the next runtime scans in an authoritative standalone world. The script
reads and leases native BaseCampAreaRange and initialized AreaRange;
verified property readback and an available GetRange mismatch guard prevent
uncontrolled compounding. Previously planned-but-inactive values are not
automatically enabled. Use 1x to restore values. The status lists matched
camp models. The visible blue outline, worker/pathfinding range, building
placement, resource targeting and persistence beyond the original boundary
are NOT yet verified. Test on a disposable save and do not permanently build
outside the original radius until verified. Shrinking a base can affect
existing buildings. This does not directly edit save files. 
Base diagnostic logs native default and model values.

RAPID STATION BUILDING (restart required)
OFF by default. Enable, restart the game, and try a Workbench, Sphere or
Weapon factory, Crusher, Palbox, food box, chest or the three mapped
medical beds. Eleven known native station rows use 1.0 construction work
instead of their normal value. Existing unlocks, material costs, placement,
collision and building rules remain as they are. This is NOT instant
blueprint placement, unrestricted building or full LazyBuilder parity.
Returning OFF and restarting restores the default data rows. Stop pending
construction before changing this option.

BEDS & AUTOMATIC DOORS
Open Ranch, beds and tools > Bed recovery multiplier: 1x/2x/3x/5x.
Mapped loaded medical beds only; guarded recovery fields retain their
individual baseline. The native Bed diagnostic identifies actual fields.
Actual recovery speed needs in-game validation.
Automatic base doors: independent ON/OFF opening and closing, close delay
2/3/5/10 seconds (default 3s), local guild, unlocked doors only. Both OFF
by default unless previously saved. Approached doors are counted; unknown
ownership, lock or security states are left alone. They are not globally
unlocked. Tests of native door events and timings are still required.

WORLD SETTINGS
In the title screen, World Select > Custom Settings, the native weight
slider is targeted to permit 0.001 and the gather slider to permit 5x.
These are existing world settings, not new Workshop-specific save fields.
The previous log confirmed setup hooks, not actual slider configuration.
Updated row matching falls back to verified menu fields/address. Unknown
rows or setup signatures are skipped. Confirm min/max and saved values.

PALBOX COMPUTER TERMINAL (experimental)
ESC > Bitsbb01 Workshop > Base Terminal. Replacement test defaults ON
unless you selected Original. Existing original interaction, management,
base upgrades, fast travel and collision are intended to stay unchanged.
The original loaded Palbox is replaced visually only after geometry and
material checks succeed. No distance cutoff for loaded targets. Unloaded
objects cannot be rendered by a runtime component; when streamed in, they
are rescanned. Unknown/ambiguous mesh identity, authority or ownership
leaves the stock model untouched. Select Preview next to a nearby box or
Restore original to undo. Eleven theme choices including Designer.
The previous log found an actor but zero verified meshes. This version
checks component fields, both component enumeration methods, and exact
stock meshes in a bounded index. It supports a StaticMesh property if
GetStaticMesh is inaccessible. Do NOT assume the terminal is visible
until tested in-game. If unchanged, stand near the Palbox, select Palbox
diagnostic and send the TERMINAL lines from UE4SS.log. The user-supplied
Arcade and Whitemode replacements identify the native actor/mesh; neither
reference asset is included. RemoterPalbox is a portable Pal management
item using a different native station class; it is useful for interaction
research, not a drop-in model replacement and is not installed here.

PHASE 2 TEST CHECKLIST
1. On a backup test world, inspect weight minimum and gathering maximum.
2. Open Base & Building, set radius to 2x, check native radius status,
   visual border and ability to build/work, then restore 1x.
3. Try unlocked guild doors and a medical bed; select and restore rates.
4. Inspect the computer terminal up close and from a distance after the
   area streams in, then restore. Verify normal Palbox interaction.
5. If wanted, turn on rapid station building, restart and test crafting
   and construction. The menu reports selected, not yet loaded, state.
6. Send one UE4SS.log covering this entire section (BASE RADIUS, BEDS,
   DOORS, TERMINAL, WORLD LIMITS and PalSchema messages).
No need to test every Phase 1 feature again at this stage.

TITLE BACKGROUND COLLECTION
Default Random: on each launch, 20% chance of the native original title art,
80% chance of one of eight cinematic creature-battle artworks: Glacier,
Emerald, Storm and Ruins, in Elemental-only or Mixed natural/elemental versions.
The same selection stays stable until mode change or game restart. Native
buttons and logo remain intact; no replacement interface or cover overlay.
ESC > Bitsbb01 Workshop > Pal customization > Lucky & progression >
Quality of life > Title backgrounds. Click to cycle Random / Original /
Elemental / Mixed. Saved automatically; takes effect on next title screen.
The eight old landscape/icon composites are replaced by original full-body
fantasy creature battle art, with natural-colour and elemental counterparts.
These creature designs are original, not exact recreations of existing Pals.
Original mode retains the stock title art in place.
UE4SS.log from v0.6.3 confirmed the native BG image and successful application
of Mixed_Ruins. The eight new PNGs use the same paths and loader. If
unrecognized, ambiguous, or import fails, original remains.
No guessed widget replacement. Send the TITLE BG lines from UE4SS.log if the
custom art does not show. Set Elemental mode for an unambiguous test instead
of Random (which may legitimately select stock).

PAL ELEMENTAL COLLECTION
ESC > Bitsbb01 Workshop > Pal customization > Element variants.
Elemental wild forms: toggle ON (retains prior setting; fresh default OFF).
Elemental spawn chance: cycles 10, 20 (default), 35, 50, 75 percent.
Applies to eligible standard spawn entries; groups may share an alternate form.
Existing/captured Pals remain unchanged. Species-wide type shuffle must remain
OFF: if previously ON, turn OFF/restart. Automatic appearance colors default ON.
203 mapped base species; 1,624 alternate mono-element forms (8 alternatives
to original primary per species). 1,592 new; 32 previous rows retained.
Normal base species and official existing variants remain unmodified.
Uncapturable WorldTreeDragon and unmapped special IDs left alone.
Each form has individual icon, character, partner/camera rows and move data.
All 1,624 recolored PNGs preserve source dimensions and exact alpha.
The 176 Neutral alternate icons and the two Neutral runtime texture assets
now have a warm ivory/cream palette instead of grey-beige; Neutral tint
is also warmer. Other element PNGs and all definitions remain unchanged.
This addresses the known grey-looking Neutral palette, not a confirmed
identification of the three grey Pals reported. The supplied log stopped at
the title screen. If grey Pals recur, stand near them and select ESC >
Bitsbb01 Workshop > Pal customization > Pal diagnostics > Scan nearby
variants. Send UE4SS.log. Search PAL COLOR SCAN and PAL COLOR APPEARANCE.
The scan is read-only, groups nearby variants within 120m, and reports ID,
planned/live type, count, nearest range and verified texture/tint method.
Native body colors and 3D menus use the guarded reversible runtime MID
method; not every species shader is tested. Some patterns may simplify markings.
Native Lucky flags and spawn probability remain independent (existing Lucky
rate option separate); intended to allow Lucky elemental Pals. No forced rare
flags or new Lucky IDs. Actual combinations, rare support by species and native
skills/loot must be confirmed in-game. No new custom breeding system.
Only verified character rows can be chosen for standard wild spawns.
Disabling restores future entries where possible, not an already caught Pal.
Do not remove definitions if you have captured a variant.
PalSchema may take longer to load the 1624 resources (~109 MiB decoded RGBA
before engine overhead); full data registration has not been tested in-game.

CLASSIC THROW
Classic Throwing ON by default on fresh install. Saved OFF remains OFF.
Use your normal mapped Summon Pal button: hold, aim, release. Active Pal
native recall remains. Pilot throw while stationary was reported working;
walking/other contexts, all impact callbacks, multiplayer, quick replacement,
and mounting not fully supported. On missing prerequisites, native controls
remain. No new hotkey. Retains native appearance settings where supported.

PAL SPHERE SKINS (UPDATED v0.6.6)
ESC > Bitsbb01 Workshop > Pal customization > Sphere appearance.
Ten original tier-specific inventory icons are now included. Inventory
sphere icons defaults ON; toggling it requires a restart. The new icons
remain separate from the runtime 3D skins. See Documentation/Sphere-inventory-icons.png.
Summon and Capture sphere skins default ON; saved selections persist.
Independent summon sphere selects the visual tier of summon/recall only.
Capture appearance follows the actual native tier.
The log from v0.6.5 confirmed a summon-shell texture override and metallic
readback, but no capture sphere override. The reference Nebula PAK names
the stock SK_Weapon_PalSphere_001, SM_Orb_x500 and tier crystal materials.
This release targets those exact game mesh/material paths, allowing verified
single-slot native crystal orbs as well as the recognized shell/crystal pair.
A player-owned capture/flight observer tries the corresponding decorated
finish on the larger crystal surface too. Unknown meshes and ownership are
rejected rather than changing other objects. Original per-component materials
are restored on disable, changing mode or transition where supported.
This is a material finish, not the reference mod's geometry or shader.
Capture power, native tier, recipes and physics are unchanged by this feature.
Restore original 3D spheres resets the runtime skins and summon choice.
For stock inventory icons too, turn off Inventory sphere icons and restart.
If capture appearance still looks stock, select Scan capture sphere, close
the menu and throw a sphere promptly (within the diagnostic window). Send
the SPHERE log lines. Flight and capture judgment visibility remain untested.

NEW SKILL FRUITS
ESC > Bitsbb01 Workshop > Pal customization > New skill fruit sources.
Default ON, restart required when changed. Thirteen independent Workshop
skill fruit item definitions teach existing native EPALWazaID active skills.
Distributed through 13 Medal Shop entries, 13 Skill Fruit Orchard entries
and 50 regional wild tree lottery entries. Native entries are preserved;
the extra sources are additive. Five hidden/experimental skills from the
reference were NOT activated: Creeping Bubbles, Predator Blast, Predator
Mark, Predator Surge, Use Weapon. Disabling sources removes distribution,
not definitions or already learned skills; do not delete item definitions
on an established save. Fruit consumption and availability need game testing.
Reference: user-supplied New Skill Fruits, labeled MelwenMods. Unique
Workshop item IDs, descriptions and distribution rows; existing native
skill/asset references and distribution data used for compatibility.

EXPANDED CRUSHER RECIPES
ESC > Bitsbb01 Workshop > Base & Building > Expanded Crusher recipes.
Default ON, restart required when changed. Nine additional recipes:
  2 Ice Organ => 1 Pal Fluid
  2 Flame Organ => 1 High Quality Pal Oil
  10 Stone => 1 Ore
  30 Stone => 1 Coal
  50 Stone => 1 Sulfur
  100 Stone => 1 Pure Quartz
  200 Stone => 1 Hexolite Quartz
  500 Stone => 1 Chromite
  650 Stone => 1 Coralum Ore
Preserves reference station recipe keys, native product IDs, resource costs,
work amount and crafting XP. Empty material slots normalized to zero.
Native Crusher facility routing inferred from supplied recipe identifiers;
facility availability and actual crafting need in-game confirmation.
Stop any queued added recipes before toggling OFF and restarting.
Reference: user-supplied True Recipes - Crusher, data-only compatibility.
Do not run the original skill fruit, Crusher or sphere replacement mods
alongside Workshop. No reference PAK, third-party graphics or binary included.

The optional Ghost and Golem development models are omitted at your request.
They were never registered as playable characters. If upgrading, the old
CustomPals-Development folder can be removed safely from the extracted files.

OTHER WORKSHOP FEATURES
Previous equipment, ten collections, native ESC menu, sphere visuals,
progression, reticles, loot/ranch/archery and startup notice handling retained.
Phase 2 changes are described above. Some remain
experimental, partial, or diagnostics-only; no newly verified feature claims.
No need for independent equipment menu or LazyBuilder/Reticle mods; their
files are not bundled or changed. No new Ctrl+F11 key.
Startup notice dismissal remains experimental; investigate repeated errors.

OFFLINE VERIFICATION
See verification-v0.7.0.txt. Lua syntax and mock tests only; Palworld is not
available in this environment. Prior in-game reports confirmed title screens
and pilot variants, plus stationary classic throwing. The new sphere icons,
capture/flight appearance, fruit availability/learning and Crusher crafting
and the Phase 2 changes are not yet game-tested. Send UE4SS.log after testing; look for SPHERE,
PalSchema, TITLE BG, WILD FORMS and PAL COLOR lines. No multiplayer guarantee.

PRIVATE ASSETS / ATTRIBUTION
User-supplied source archives were used as private compatibility inputs
for data paths, stat/partner/camera/loot mapping; custom IDs, names, element
selection, icon modifications and logic authored separately. The custom
backgrounds use original generated battle illustrations; no supplied stock
portrait archive or original title background art is bundled. Existing imported model
attributions: Bitsbb01PalVariants/Equipment/LICENSE-ATTRIBUTION.txt.
Check rights before any public distribution.
