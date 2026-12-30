# Bitsbb01 Workshop — complete development history

From the first equipment experiments to Workshop v0.7.26. This is a historical record of the independently developed project for Palworld, not a list of features guaranteed to work in the current game.

- Earlier releases used different names and version series: **Bitsbb01EquipmentSkins**, **Bitsbb01PalVariants**, then **Bitsbb01Workshop**. Their numbers are not one continuous sequence.
- Entries are in development order within each series. The v0.6.7 recovery was issued after the first v0.7.0 Phase 2 experiment.
- **Delivered/test preview** means a package or implementation was recorded. **Observed** means a specific result was reported in game or in a runtime log; offline test passes alone do not establish game compatibility.
- Original notes for later versions and more detailed historical summaries are indexed in [patch notes](docs/patch-notes/README.md). Download only the rights-cleared packages in [downloads](downloads/), following their prerequisites. Historical private archives, game-derived assets, user logs and third-party binaries are not redistributed.
- Early notes were reconstructed from recovered development messages and archive names, while later entries use archived package READMEs. Unknown versions are deliberately not assigned invented changes.

**Jump:** [Equipment origins](#equipment-skins--original-project) · [Pal variants](#pal-variants--development) · [Phase 1](#workshop--phase-1) · [Phase 2](#workshop--phase-2) · [Latest version](#v0726--builder-input-remote-terminal-and-mine-levels)

## Equipment skins — original project

### v0.1 — Ghost and Inferno texture experiments (Dec 27, 2026)
- First two texture packs, Ghost and Inferno, with 35 recolor textures each for selected equipment (rifles, axes and pickaxes).
- Delivered as development textures, not ready-to-install cooked replacement PAKs. In-game appearance pending.

### v0.2.0 — Runtime loader
- Delivered the first recovered UE4SS package in the equipment series; shifted toward runtime texture/material replacement rather than rebuilding game PAKs.
- Compatibility and visible runtime results still needed testing.

### v0.3.0 — Native equipment material targeting
- Targeted observed equipment paths under the game's Others asset family, including SteelPick, WoodenHandle and MI_AxeBlock.
- Offline checks passed; in-game color coverage remained to test.

### v0.7.0 — Full Equipment Collection
- Recovered package name: `Bitsbb01EquipmentSkins-v0.7.0-FullEquipmentCollection.zip`.
- Early equipment collection development advanced from basic recolor to themed finishes for tools and weapons. Earlier unarchived builds included metallic/reflective experiments and runtime PNG import.
- Runtime logs from this development period confirmed a PNG texture loading and an Inferno pickaxe appearance.

### v0.8 — Equipment collection update
- Recovered package name: `Bitsbb01EquipmentSkins-v0.8.zip`; equipment skins using the user's supplied cooked equipment references.
- Exact delta from the preceding package was not recovered.

### v1.0.0 — Fantasy Equipment
- Ten collections: Ghost, Inferno, Cyberpunk, Survivor, Royal, Frozen, Dragon, Stealth, Toxic and Celestial.
- Designed fantasy axe, pickaxe, bow and club appearances; themes separated from the underlying gameplay equipment.
- Offline asset/collection checks; game rendering and UI still experimental.

### v1.3.0 — Runtime geometry research
- Separate Runtime Geometry Probe and Runtime Geometry Lab packages tested GLB parsing, vertex/triangle data and native runtime mesh capabilities.
- Direct model processing passed offline. This was diagnostic research, not yet confirmed rendering inside Palworld.

### v1.4.0 — Runtime geometry test
- Added experimental procedural mesh creation using discovered Unreal functions and imported-model geometry.
- Full in-game rendering and cleanup remained uncertain.

### v1.5.0 — Native menu and geometry test
- Added a native ESC menu route and experimental real geometry for the club's nails; moved away from external menus/hotkey-only control.
- User testing subsequently observed menu/geometry behavior but exposed a cleanup state that asked for a restart.

### v1.5.1 — Geometry cleanup recovery
- Added delayed cleanup/queueing so switching models did not immediately collide with native object destruction.
- Original render restoration remained important.

### v1.5.3 — Equipment replacement
- Automatic held/holstered detection and reapplication; reversible native mesh suppression.
- Added/fixed club nails, axe/pickaxe visibility and ten-collection bow textures.
- User screenshots/logs reported color changes on axe, pickaxe, club and bow; fantasy axe/pickaxe alignment still needed refinement.

### Other equipment development milestones (version attribution incomplete)
- Recolor and metallic material passes, persistent automatic theme selection and explicit restoration.
- Fantasy weapon silhouettes, runtime model attachment, separate held and holstered handling, Designer finish, model alignment and bow material fixes.
- Preference to use the game's native ESC menu instead of conflicting F11/other mod keys; discussed F2/F3 to avoid LazyBuilder overlap.
- Some equipment tiers and meshes were not recognized; no claim of every weapon being fully skinned.
- Later combined with Pal customization in Workshop. Exact per-build notes for intervening versions (including v0.4–0.6, v0.9, v1.1–1.2, v1.5.2 and later equipment-only iterations) remain incomplete; no fictitious release deltas are inserted.

## Pal variants — development

### v0.1 — Development prototype (Dec 28, 2026)
- Nine-element metadata generator, weighted randomization research, recolor pipeline and diagnostics.
- No live per-Pal element change or wild spawn randomization in this diagnostic release.

### v0.4.7 — No-PAK element preview and quality of life
- Lamball runtime appearance preview, elemental palettes, native material testing, QoL and importer work.
- Actual per-individual typing and Lucky elemental combinations were not yet established.
- Other experimental iterations investigated capture/preview, element assignment, restoration, and game data; exact version-by-version notes before Phase 1 were not recoverable.

## Workshop — Phase 1

### v0.6.0 — Pal customization
- Brought the equipment work and Pal customization into one Workshop development package.
- Initial data work: 295 element records, 738 progressive loot rows, 55 ranch species/550 product groups, nine pal color textures, and 11 sphere shell designs.
- Lucky Pal/human controls, ranch, loot, progression, native menu and experimental throwing.
- Historical implementation randomized species-level records, not each individual; throw prototype used a dedicated Ctrl+T test.
- Broader progression (level/title changes), reticles, archery, merchant/world loot, tool schematics, dungeon timing, base convenience and starter obstruction removal were developed across the early Phase 1 work; not all were fully verified.

### v0.6.2 — Full Classic Throw and Wild Forms pilot
- Introduced 32 pilot variants: eight alternate elemental IDs each for Cattiva, Lamball, Chikipi and Caprity.
- Initial wild-form rate 20% and reversible runtime colors. Normal species and already-captured IDs preserved.
- Classic throw uses the normal mapped summon button: hold, aim and release; native recall retained. User reported stationary throw and a pilot Caprity variant; movement/other states still needed testing.
- Exact v0.6.1 changes were not recovered.

### v0.6.3 — Complete elemental backgrounds
- Expanded from 32 to 1,624 custom alternate forms across 203 standard species (eight alternatives per base).
- 1,592 added rows; kept original IDs and previous pilot forms. Individual icons, character/partner/camera and move mappings. Eligible native spawners selected verified alternates without changing already-captured Pals.
- Added eight themed title background compositions, with Random/Original/Elemental/Mixed selection and saved mode. 20% original title art in Random mode.
- Independent Lucky controls, runtime tinting and native 3D preview retained. The subsequent log confirmed registration and title image application; not every species shader or wild combination was verified.

### v0.6.4 — Cinematic battles and elemental color update
- Replaced portrait/landscape compositions with eight original full-body fantasy creature battle illustrations.
- Warm ivory/cream Neutral palette: 176 alternate icons plus two runtime textures; read-only nearby variant diagnostics with planned/live type and material method.
- Preserved all 1,624 elemental IDs and existing gameplay settings.
- User explicitly reported this complete revision working; it later became the stable recovery baseline. Not all appearance variants were independently tested.

### v0.6.5 — Sphere skins and custom creature development
- Eleven original sphere shell art designs (ten tiers plus Default); separate summon and capture appearance switches and independent summon visual tier.
- Tier detection, private material overrides, reduced metallic finish where verified, and restoration/holster/world cleanup.
- Ghost and Golem original development model studies (nine variants each) were offline model experiments; Golem rig/run preview and Ghost unskinned mesh. Neither was registered in the game.
- Native summon shell readback was observed; capture/flight appearance did not yet work reliably.

### v0.6.6 — Sphere icons, skill fruits and Crusher
- Added ten tier-specific inventory icon designs plus expanded capture/flight visual observer.
- Added 13 original skill fruit items referencing native skills, 13 shop entries, 13 orchard entries and 50 wild tree lottery entries; preserved native items.
- Added nine crusher recipes: Pal Fluid, High Quality Pal Oil, Ore, Coal, Sulfur, Pure Quartz, Hexolite Quartz, Chromite and Coralum Ore.
- Removed optional custom Pal model development folders at the user's request; no playable new Pal.
- User reported crashing on the cumulative package; separately copied Crusher recipes appeared in game. Fruit learning and capture-sphere visuals were not confirmed.

### v0.6.7 — Stability recovery
- Recovery issued after the first Phase 2 experiment, reverting to the simpler v0.6.5-style sphere renderer.
- Disabled native capture scanning on boot; isolated skill-fruit distribution, Crusher recipes and sphere icon switches (OFF by default) while retaining custom item/species definitions.
- Defaulted terminal to Original; omitted Phase 2 radius/rapid station additions. Cause of crash was not established.

## Workshop — Phase 2

### v0.7.0 — Base and building
- [Detailed notes](docs/patch-notes/README-v0.7.0.txt)
- Fixed radius 1–5× independent of level, rapid construction for mapped stations, bed recovery 1/2/3/5×, separate automatic doors open/close with delay.
- Native world setting limits for weight 0.001/gather 5×, diagnostics, computer terminal visual replacement with Designer/theme options.
- Phase 1 retained. Initial combined Phase 2 testing crashed; recovery and narrower patches followed.

### v0.7.2 — Phase 2 stability patch
- [Detailed notes](docs/patch-notes/README-v0.7.2-Phase2.txt)
- Small patch over known working v0.6.4 plus separately tested skill fruit and Crusher modules; no new sphere files.
- Wild variants ON by default, 75% spawn-entry chance, shuffled bag per species with no immediately repeated alternate when possible.
- Reintroduced guarded radius, bed/recovery, doors, rapid-build presets, Palbox 2.5-minute revive and optional 2× work speed. Classic throw temporarily off for crash isolation; selectable in menu.
- User screenshots continued to show gear unlock and some native-setting issues.

### v0.7.3 — Palbox geometry fix
- Rebuilt simplified terminal geometry (22,000 triangles), reduced open boundary edges, remapped UVs and source-color bake.
- Fixed silver/orange Designer finish independent of equipment themes.
- Preview/replacement remained session opt-in. Stone/metal pack extraction and blueprint workflow researched, not installed yet.

### v0.7.4 — Stone and metal building preview
- [Detailed notes](docs/patch-notes/README-v0.7.4.txt)
- Private alternate visual sets: 20 stone and 16 metal meshes. Runtime nearby attachment and restoration; native collision, recipes, placement and support left intact.
- User subsequently confirmed stone redesign worked. External/private converted geometry excluded from public distribution.

### v0.7.5 — Default computer terminal
- [Detailed notes](docs/patch-notes/README-v0.7.5.txt)
- Fixed triangle winding; made Designer terminal default, added persistent Original/Computer setting and matching startup-loaded build icon.
- Loaded Palboxes including newly streamed instances can receive the visual overlay.
- Read-only variant gear diagnostics; native capture-to-tech unlock not solved yet.

### v0.7.6 — Blueprint placement prototype
- [Detailed notes](docs/patch-notes/README-v0.7.6.txt)
- Five original foundation layouts, anchor and placement checks, confirmation and guarded native queue.
- Existing owned foundation, base ID, occupancy and terrain checks; no forced retry/automatic deletion.
- Experimental free placement; resource-charging and full mesh hologram not implemented.

### v0.7.7 — Classic Throw and auto Pal gear test
- [Detailed notes](docs/patch-notes/README-v0.7.7.txt)
- Classic throwing default ON again, bounded delayed native weapon restoration; fallback to normal control.
- Auto-unlock Pal gear at native level, using eligible single-gear rows (82 known IDs) with native authorization/readback and restoration of temporary cost. Does not grant crafted items.
- Variant-only gear eligibility still not established.

### v0.7.8 — F6 builder and terminal displays
- [Detailed notes](docs/patch-notes/README-v0.7.8.txt)
- Dedicated F6 picture catalogue of 18 original designs, wood/stone/metal choice, projected outline, arrow rotation/height, F7 placement, F8 cancel.
- Optional MapPal-style local JSON importer for authorized designs. No copied blueprint catalogue or full PWProjection integration.
- Added original cyan terminal display graphics. Gear gate diagnostics and alternative native getter support.

### v0.7.9 — Recovery, precise weight and terminal
- Separate precise item-weight selector Original/0.1/0.01/0.001; work-speed selector Original/2/5/10×.
- 2.5-minute revival fresh default; Pal-bed count/refresh corrected. Base radius adjustment recognizes naturally larger bases and uses 35m native reference; avoids shrinking naturally larger camps on restoration.
- Added subtle blue/cyan terminal screen-edge animation; actual weight/work and appearance still needed in-game tests.

### v0.7.10 — Persistent preferences and retained display
- [Detailed notes](docs/patch-notes/README-v0.7.10.txt)
- Save/reapply radius and Pal-bed multiplier on new maps and restarts.
- World-setting discovery via GameInstance/context fallback; distinguish selected-but-not-applied from verified readback.
- Retain pulse texture references across garbage collection, keep static fallback; user later confirmed flickering worked.

### v0.7.11 — Native world settings fix
- [Detailed notes](docs/patch-notes/README-v0.7.11.txt)
- Accept exact world-owned option subsystem discovered in logs; reject ambiguous/foreign/world-mismatched candidates.
- Deduplicate enumeration, preserve saved work/weight choices and independent restoration. Actual work/weight effect requires gameplay verification.

### v0.7.12 — Live settings and building recovery
- [Detailed notes](docs/patch-notes/README-v0.7.12-LiveSettings.txt)
- One-time migration of known data patches; progressive loot (738 rows), fast expeditions (19 duration rows) and rapid construction (10 stations) can be updated without further restarts after preparation.
- Technology points 1–5× for future eligible reward events; compact weapon condition percentage only.
- Retired Free Structures recipe edits to restore disabled foundations; user confirmed foundations worked again.
- New definitions, inventories and other startup data remain restart-required; no unsafe universal hot reload.

#### v0.7.12 — Optional automatic integrations (private test)
- Separate package selected WorldTreeFix, No Butcher Mosaic, Base Pal Rescue, Boss Hairs in Creator (nine styles), extra mining/logging sites and guild storage; dependencies remain their authors' work.
- Added Paldium Mining Site I at technology level 7, 2 points, 3 mining workers, 2,000 work per output. Independent native Paldium output and icon.
- Hair colorability, standalone base-rescue behavior and optional native dependencies unverified. No third-party files are included in this repository.
- StarlitLucky visual integration considered separately; required PAK not supplied at that time.

#### Optional Palvolve 2.1.7 compatibility preview (Phase 2)
- Same-element evolution branch mapping for existing supported evolution pairs: 342 candidate additional branches from 156 original entries.
- Preserved base tree, conditions, level and item costs; exact native source/target registered rows required. No universal forced evolution or new species. Actual evolution transactions remain unverified.
- Original Palvolve mod is a separate dependency by its author, not part of the public source.

### v0.7.13 — Automatic doors default ON
- [Detailed notes](docs/patch-notes/README-v0.7.13-Automatic-Doors.txt)
- Auto-open and auto-close default ON; saved choices persist and map transitions clear only tracking.
- Own-guild/unlocked door safeguards and close delay retained. User reported auto doors working.

### v0.7.14 — Fast doors and Paldium mine icon
- [Detailed notes](docs/patch-notes/README-v0.7.14-Fast-Doors-Paldium-Mine.txt)
- Open threshold 350 cm rather than 140 cm; poll loaded doors every 200 ms; close at 550 cm after configured delay.
- Improved Paldium mine icon; intended build-menu sort beside Stone Pit. Actual tech grid ordering still diagnostic.
- Broadened local-controller check for technology points multiplier.

### v0.7.15 — Paldium Mining Sites I and II
- [Detailed notes](docs/patch-notes/README-v0.7.15-Paldium-Mining-Sites.txt)
- Preserved Site I custom ID/recipe and added separate Site II based on the installed game's Ore Mining Site II actor, with original icons and Paldium output.
- At release: levels 7/39; 2/3 technology points; work per output 2,000/1,000. Both with three workers. Guarded crystal accent and build-menu sorting.
- User later reported mine appearances working. Unlocks moved in v0.7.26.

### v0.7.16 — Paldium crystal geology
- [Detailed notes](docs/patch-notes/README-v0.7.16-Paldium-Crystal-Geology.txt)
- Original procedural faceted cyan crystal clusters on exact eligible wild Paldium nodes and Workshop mines, with deterministic variation.
- Bounded streaming scans, cosmetic-only attachment; no edits to harvesting, yields or native collision.

### v0.7.17 — Wild ore geology
- [Detailed notes](docs/patch-notes/README-v0.7.17-Wild-Ore-Geology.txt)
- Extended planned deposits to iron, coal, quartz and sulfur with distinct colors and shapes.
- Actual native wild mesh paths did not match the initial allowlist; user reported wild nodes unchanged despite mine visuals.

### v0.7.18 — Wild resource discovery experiment
- [Detailed notes](docs/patch-notes/README-v0.7.18-Wild-Resource-Discovery.txt)
- Expanded owner/spawner identification and nearby discovery, including experimental traces and probes.
- User reported immediate crash; superseded. Do not reinstall this experimental update.

### v0.7.19 — Wild rock hotfix
- [Detailed notes](docs/patch-notes/README-v0.7.19-Wild-Rock-Hotfix.txt)
- Returned to working v0.7.17 backend. Exact native rock actor/mesh checks based on logs; dropped items/spawners rejected.
- Removed the expanded risky discovery routes again. User reported small and large Paldium nodes changed; other native ore forms still unchanged.

### v0.7.20 — Arianrhod elemental integration and expedition repeat
- [Elemental notes](docs/patch-notes/README-v0.7.20-Arianrhod.txt) · [Expedition notes](docs/patch-notes/README-v0.7.20-Expedition-Repeat.txt)
- Optional Lunabi-compatible Arianrhod naming and eight alternate elements, adding to 204 base mappings / 1,632 alternate IDs. Existing native IDs preserved.
- Repeat expeditions 1/3/5/10× or unlimited: after manual reward collection and verified empty box, attempt native selection/restart. One station/session; no auto-grant or unattended reward claim.
- Arianrhod depends on original supplied mod; later missing skill enums blocked eight optional rows, so registration is not claimed.

### v0.7.21 — Timber, building icons and ore diagnostics
- [Building notes](docs/patch-notes/README-v0.7.21-Building-Collections.txt) · [Ore diagnostics](docs/patch-notes/README-v0.7.21-Ore-Diagnostics.txt)
- Original timber/glass visual collection: 21 meshes and 20 timber icons; 34 alternate stone/metal icons matching the private geometry.
- Kept native building/recipes/collision unchanged, startup-only icons and live nearby selection.
- Read-only ore diagnostics on bounded scan to find real wild rock paths, without new actor hooks.

### v0.7.22 — Wild ore geology fix
- [Detailed notes](docs/patch-notes/README-v0.7.22-Wild-Ore-Geology-Fix.txt)
- Exact runtime-observed iron, coal and sulfur actor/mesh pairs; angular iron/coal deposits and golden sulfur crystals.
- Pure quartz remained stock because its target wasn't verified; existing Paldium cosmetics kept.

### v0.7.23 — Saved building styles
- [Detailed notes](docs/patch-notes/README-v0.7.23-Saved-Building-Styles.txt)
- Default all three alternate collections, stored preference and reapplied in verified standalone world.
- Prioritized timber walls/doors/windows, retained bounded placement scan and original fallback. Geometry attachment observed in logs; full wood appearance remained to verify.

### v0.7.24 — Expanded F6 Builder
- [Detailed notes](docs/patch-notes/README-v0.7.24-Expanded-F6-Builder.txt)
- 30 original layouts (12 added), six glazed plans, three material choices, original previews.
- Two-stage F7 pin/inspect then place; matching manual progress, support/ownership/terrain checks and remaining-count schematic.
- Full builder module supplement provided for recovery. User reported overlapping text, clicks passing through to gameplay and persistent transition notice.

### v0.7.25 — Stock coal and quartz
- [Detailed notes](docs/patch-notes/README-v0.7.25-Stock-Coal-and-Quartz.txt)
- Removed wild coal/charcoal overlays, kept pure quartz stock. Retained wild Paldium, iron and sulfur plus Paldium mine accents. No yield, collision or recipe changes.

### v0.7.26 — Builder input, remote terminal and mine levels
- [Detailed notes](docs/patch-notes/README-v0.7.26-Builder-Terminal-Mines.txt) · [Download](downloads/Bitsbb01Workshop-v0.7.26-Builder-Terminal-Mines.zip)
- Complete 30-layout builder module package repairs missing runtime; modal UI-only input and named gameplay lock, bounded labels/buttons, Q/E pagination, safe F6 exit and transient status.
- Free movement after catalogue closes; F7 pin then confirm placement rather than shooting with clicks. Native game integration awaits user testing.
- Buildable Palbox Control Device (not the portable inventory terminal): two exact placement restriction flags set false; read-only live table diagnostic. Actual interaction beyond a base still unverified.
- Paldium Mining Site I moved to level 5 and Site II to 17, preserving recipes, IDs, output, costs and PIDF flag.
- Offline syntax and mock checks passed; no claim that the remote device opens in-game.

## Future work (not released)
- Finish native validation, gear eligibility, live settings, full projection and better builder placement/cost support.
- Resolve Arianrhod dependency/skill IDs and validate eligible evolution.
- Original playable creatures with correctly skinned Pal-compatible rig, animations, native character registration, stats and icons. Earlier standalone model studies are not functioning Pals.
- Public Nexus release after stability and distribution rights are resolved. See [roadmap](docs/ROADMAP.md) and [feature status](docs/FEATURES.md).

## Record coverage

Recovered private equipment version evidence is from earlier delivery messages and archived filenames; Phase 1 v0.6.3–0.6.7 and Phase 2 v0.7.0, v0.7.2–0.7.26 are backed by archived release notes. v0.7.1 is not a verified distinct delivery. No missing version was fabricated. This history documents old values even when superseded by newer patches.
