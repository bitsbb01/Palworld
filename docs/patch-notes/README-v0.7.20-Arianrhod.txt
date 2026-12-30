BITSBB01 WORKSHOP — Arianrhod elemental add-on, v0.7.20 (test)
REQUIRES: existing working Workshop (through v0.7.17 or v0.7.19), UE4SS,
PalSchema and the original user-provided LunabiPal mod, including its original
cooked assets, skills, enums, partner definitions, and spawner data.
Close Palworld. Back up your save and Mods directory.
Install the original LunabiPal folder from its source ZIP into
Pal/Binaries/Win64/ue4ss/Mods/PalSchema/mods/. Then merge these ZIP contents
into Pal/Binaries/Win64/ue4ss/Mods/; overwrite the listed files.
Do not install the optional original third-party global breeding mod solely
for this add-on. Original model files are not included.
Arianrhod is the original Water form; original boss and IDs are preserved.
Eight additional forms: Ember, Verdant, Volt, Glacier, Stone, Wyrm, Shade,
Ivory. Existing wild-form rate and per-species shuffle apply when rows
and native spawner data are verified. Existing caught IDs are untouched.
Forms retain original icon and native special/partner moves, with new
elemental level-up abilities. Body tint is a guarded runtime attempt.
The new colors and waterfront spawning need live-game verification.
Offline Lua syntax and all 8 JSON table/enum/element checks passed.
Rollback: restore the three backed-up Workshop scripts, delete added
arianrhod_forms.json files in LunabiPal pals/enums/raw, and restore
the original LunabiPal pals and translations if desired. Do not remove
the original mod or variant rows from a save containing those species
without backing up and understanding it may affect captured Pals.
