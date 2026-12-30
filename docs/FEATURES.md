# Feature status and testing

Status reflects the latest private testing and the source available as of v0.7.26. "Implemented" means code exists; it is not the same as independently verified in Palworld. Offline mock tests simulate the native API, not real engine behavior.

| Feature | State / latest behavior |
|---|---|
| Pal elemental variants | Pilot forms observed; broader registration and traversal experimental. 203 mapped standard base species, 1,624 alternate forms in the earlier private data pack; later Arianrhod integration adds eight forms. Latest log shows missing native Lunabi skill enums; Arianrhod registration remains blocked until dependency compatibility is corrected. Current default chance 75% when enabled, per-species shuffled bag; native and captured IDs not retroactively changed. |
| Elements / Lucky human & Pal colors | Reversible native material overlay logic; Lucky rate independent; rare and every shader need validation. |
| Classic throwing & sphere styles | Stationary pilot summon previously worked; throw/capture visual features have had crashes and incomplete effects. Separate inventory icons startup-loaded; native capture tier/power unchanged by cosmetic feature. Confirm exact installed revision. |
| Skill fruits | 13 authored item definitions / sources in private test; distribution through shops, orchard and wild trees; learning not confirmed. |
| Crusher | Nine extra recipes appeared in user's Crusher menu. Verify production end to end. |
| Pal gear auto-unlock | Level gates and variant-to-base mappings attempted; previously failed in menus, still pending confirmation. |
| Palbox terminal | Replacement, icon and edge flicker visually reported working. Default Designer computer model; independent of equipment colors. Underlying authorized private model excluded here. |
| Buildable remote terminal | Palbox Control Device (BaseCampWorkerExtraStation). v0.7.26 exact-row placement flag patch; normal use outside base remains unverified. |
| Base radius | Native numeric range readback observed; visible boundary/building/work range not fully confirmed. 1–5× selected radius, not area. |
| Pal recovery | 2.5-min selected revival default/native readback previously confirmed; 12 Pal beds counted in a test; bed recovery multiplier 1–5×. |
| Work & weight | 1/2/5/10× worker selection and precise weight presets; settings opt subsystem correction and saved preferences. Actual work speed, exact weight, and persistence require live verification; prior reports showed saved/not applied. |
| Tech points | 1–5× slider for future point awards; native scalar readback not proof of award. |
| Doors | User confirmed automatic open/close working. Default both ON and saved. 350 cm open trigger with 200 ms loaded-door checks, 550 cm close trigger/delay. Guild and unlocked guards. |
| Building styles | Stone redesign observed; timber and glass and matching metal/stone icons were added later. Selected style saved; default all three, nearby cosmetic overlay (up to 16, one per 2-sec tick). Timer/reload and timber visible appearance still to check. |
| Foundations | User confirmed recovered after disabling free-structure recipe changes. Do not re-enable the destructive prior experiment. |
| Paldium Mining Site I | Level 5, 2 tech points; 50 stone, 20 wood, 10 Paldium fragments; work amount 2000/unit; three workers. |
| Paldium Mining Site II | Level 17, 3 tech points; 100 stone, 50 ingot, 40 Paldium fragments, 10 ancient parts; work amount 1000/unit; three workers. Both mine appearances reported good. Native placement and output remain version-dependent. |
| Wild geology | Small and large Paldium decorations observed. Iron, sulfur runtime target names diagnosed; current visual overlay preview. v0.7.25 deliberately leaves coal and pure quartz stock. |
| Expeditions | 1/3/5/10× or unlimited loop preview; native mission restarts after user collects rewards, no auto-grant or auto-claim, one tracked station. In-game test pending. |
| F6 builder | 30 original single-storey layouts; three materials; two-step pin/place, matching manual progress, original projected outlines. Native free test queue, no resource-charging or auto snap. Offline test suite passed. v0.7.26 includes complete module repair, UI-only modal input, Q/E pages, bounded text and transient messages. Native input still needs in-game test. |
| Weapon/equipment | Ten themed visual collections, Designer, original model/restore behavior, reticles and compact weapon-condition percentage. Private model source rights vary; not all tiers, held/holstered rendering or shader behavior verified. |
| Character/accessibility add-ons | Boss hairs / colorability, Lucky stars, no mosaic, Base Pal Rescue, WorldTreeFix, expanded mines and guild storage explored or integrated into private test using third-party dependencies. Public source omits their files. |
| Evolution | Private Palvolve compatibility preview for standard and elemental Pals. Needs live testing, no third-party code/asset redistribution. |
| Original new creatures | Future phase after existing work, not a shipped original creature. |

## Tests

From repository root, with Lua 5.4 installed:
```sh
lua tests/test_builder.lua
lua tests/test_builder_input.lua
lua tests/test_remote_terminal.lua
lua tests/test_geology.lua
```
On Linux with Python 3 and liblua5.4.so.0, use `python tests/run_lua.py tests/test_builder.lua` or `python tests/run_lua.py tests/test_geology.lua`.

Builder tests cover 30×3 plans, supported row types, order and size, projected-line deduplication and cap, two-step pinning, manual readback, placement failure and cleanup. Geology tests cover exact asset/class filtering, preserved stock coal and quartz, original Paldium/iron/sulfur targets, geometry determinism, noncolliding mock attachment and cleanup. These are offline test suites.
