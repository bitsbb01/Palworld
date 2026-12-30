# Bitsbb01 Workshop for Palworld

An independently developed gameplay, building and cosmetic mod suite for **Palworld on Steam / Windows**. Originally started as equipment skins; now a single Workshop hub for Pal customization, building, progression, expeditions and equipment.

**Current development: v0.7.26 · Phase 2 — Base & Building.** Tested against the Steam development target v1.1.0.106683 with UE4SS and PalSchema. Development previews are not final releases.

> **Public repository:** original Workshop scripts, reference documentation, original blueprint layouts, procedural visual source, offline tests and rights-cleared incremental patches. The complete private test installation uses additional game-derived or third-party assets that cannot be redistributed here. This repository is not a clean-install, all-in-one mod ZIP. Do not replace your entire Mods folder with this source tree.

## Get the latest updates

Each download is an incremental update for an appropriate previously working Workshop installation. Check the included README for prerequisites. Test one patch at a time on a backup world.

Once it is complete, i will post to nexus, i'm currently awaiting a reply about new pals, as having issues with the rigging.. 

| Version | Update | Download |
|---|---|---|
| **0.7.26** | F6 input and layout, full builder module recovery, remote terminal placement test, mine levels 5/17 | [ZIP](downloads/Bitsbb01Workshop-v0.7.26-Builder-Terminal-Mines.zip) |
| 0.7.25 | Stock coal and quartz; retain Paldium, iron and sulfur overlays | [ZIP](downloads/Bitsbb01Workshop-v0.7.25-Stock-Coal-and-Quartz.zip) |
| **0.7.24** | Expanded F6 Builder, pin and inspect, 30 designs | [Incremental ZIP](downloads/Bitsbb01Workshop-v0.7.24-Expanded-F6-Builder.zip) |
| 0.7.24 | All 30 original preview images, complete builder-module files and importer | [Builder module supplement](downloads/Bitsbb01Workshop-v0.7.24-F6-Builder-30-Layouts.zip) |
| 0.7.23 | Saved timber/stone/metal appearance defaults | [ZIP](downloads/Bitsbb01Workshop-v0.7.23-Saved-Building-Styles.zip) |
| 0.7.22 | Previous wild ore / geology test (superseded by 0.7.25) | [ZIP](downloads/Bitsbb01Workshop-v0.7.22-Wild-Ore-Geology-Fix.zip) |
| 0.7.20 | Expedition repeat preview | [ZIP](downloads/Bitsbb01Workshop-v0.7.20-Expedition-Loop-Preview.zip) |
| 0.7.15 | Paldium Mining Sites I & II | [ZIP](downloads/Bitsbb01Workshop-v0.7.15-Paldium-Mining-Sites.zip) |
| 0.7.14 | Faster automatic doors, mine icon and tech points | [ZIP](downloads/Bitsbb01Workshop-v0.7.14-Fast-Doors-Paldium-Mine.zip) |
| 0.7.13 | Automatic doors default ON | [ZIP](downloads/Bitsbb01Workshop-v0.7.13-Automatic-Doors-Default-ON.zip) |
| 0.7.12 | Live settings and building recovery | [ZIP](downloads/Bitsbb01Workshop-v0.7.12-Live-Settings-Building-Recovery.zip) |
| 0.7.11 | Native world-owned settings | [ZIP](downloads/Bitsbb01Workshop-v0.7.11-Native-World-Settings-Fix.zip) |

[Download checksums](downloads/SHA256SUMS.txt) · [Full changelog — from the beginning](CHANGELOG.md) · [Detailed patch notes](docs/patch-notes/README.md) · [Feature and validation matrix](docs/FEATURES.md) · [Elementals and cosmetics](docs/ELEMENTALS-AND-SKINS.md) · [Roadmap](docs/ROADMAP.md) · [Installation and rollback](docs/INSTALL.md)

## F6 Blueprint Builder — 30 original plans

![Twelve newly added original Workshop blueprint designs](docs/images/blueprints-v0.7.24.png)

Choose your material (wood, stone or metal), browse the built-in designs, aim at the ground in your own base, then inspect the pinned outline before confirming. Six designs have glazed window walls. The same selection works with the independent building appearance system.

| Control | Action |
|---|---|
| F6 | Open or close the gallery; select a layout and material |
| Q / E | Previous / next gallery page |
| Arrow keys | Rotate / adjust height before pinning |
| F7 | Validate and pin an outline; no building requests yet |
| F7 again | Recheck and queue missing pieces |
| F8 | Cancel subsequent requests; leave completed buildings intact |

The gallery uses a named gameplay lock and UI-only input while open, with fail-closed behavior if input capture is unavailable. After closing, movement returns and placement uses F7 (not world mouse clicks). Native input behavior needs live verification. The builder recognizes matching manually placed pieces, reports remaining progress and uses a guarded native queue. Its current preview is a projected line schematic, **not a full PWProjection mesh hologram**. The placement path is a free-placement experiment, not a normal material-charging system. Automatic snapping, multi-storey support and unrestricted placement are not implemented. The gallery and every native piece type need further in-game testing.

[All 30 designs and importer details](docs/BLUEPRINTS.md) · [30-layout supplement](downloads/Bitsbb01Workshop-v0.7.24-F6-Builder-30-Layouts.zip)

## What Workshop covers

| Area | Current development scope |
|---|---|
| Pal customization | Elemental variations and per-species shuffled draws (75% default chance when enabled), independent Lucky controls, Pal body tints, diagnostics, classic throw, sphere cosmetics, skill fruit definitions and sources |
| Base & building | Fixed radius 1–5×; Pal revival 2.5 min, work 1/2/5/10×, bed recovery, item weight precision, faster automatic doors, extra crusher recipes, native building checks, blueprint builder |
| Base terminal | Computer terminal replacement and icon, saved default, electronic screen edge flicker; original Palbox interactions retained; v0.7.26 tests placement of separate Palbox Control Device outside bases |
| Construction looks | Timber and glass; alternate stone and metal visuals, matching build icons and persisted style selection |
| Resource production | Paldium Mining Site I (level 5) & II (level 17), original crystal decorations; wild Paldium, iron and sulfur accents; coal and pure quartz remain vanilla |
| Equipment | Ten themed collections plus Designer; fantasy equipment geometry preview, material finishes, compact condition indicator, reticles and archery |
| Progression | Technology points 1–5× for future rewards; player level and title controls; auto Pal gear unlock work; progressive loot and tool schematic experiments |
| Expeditions | Faster eligible expedition durations; repeat options 1/3/5/10× or unlimited, native reward collection and verified restart |
| Optional integrations | Starry Lucky appearance, base Pal rescue, WorldTreeFix, mosaic removal, boss hair options, extra mines and storage, evolution compatibility, Arianrhod elemental integration — see rights and status notes |

**Verification matters:** a settings readback, offline mock test or screenshot of a menu does not prove gameplay behavior. See the feature matrix for confirmed reports, scope and pending tests. Dedicated multiplayer support is not promised.

## Source and contributions

- `source/` — original Workshop Lua modules and selected authored configuration and tools. Source provenance is in [docs/source-provenance.json](docs/source-provenance.json). This is a collected source snapshot; asset and data-dependent modules need their separately authorized prerequisites.
- `source/reference-data/` — current 204-species / 1,632-form custom ID registry, historical original skill fruit/crusher/sphere configuration, reference enum mapping. Not a runnable complete data pack.
- `source/Bitsbb01PalVariants/Textures/Reticles/` — ten original themed reticles.
- `tests/` — reproducible mock tests for blueprint, modal input, terminal flag diagnostics and geology.
- `docs/` — development notes, phase plan, install and safety instructions, credits and original blueprint artwork.
- `downloads/` — public-safe incremental ZIP files with checksums, not a single combined installer.

Palworld is by Pocketpair. This is an unofficial fan modification, not affiliated with or endorsed by Pocketpair. Third-party mods belong to their respective authors; obtain them and any licensed dependencies directly from their original sources. No extracted stock artwork, copied game archives, private mesh conversions, recolored game portraits, user saves/logs, or bundled third-party mods are published here. No blanket open-source license is granted by this repository; see [asset and dependency policy](docs/RIGHTS.md).
