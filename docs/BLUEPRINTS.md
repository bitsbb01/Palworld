# Blueprint catalogue (v0.7.26)

v0.7.26 uses a modal UI-only gallery and explicit Q/E paging, F7 pin/confirm after closing the gallery. Input lock fails closed. No weapon clicks are used for placement; ordinary combat inputs return during world aiming. All 30 previews are included in the new repair patch.

30 original layouts, generated independently from simple modular footprints. Wood, stone and metal choices. Up to 64 pieces per plan. Foundations are queued first; walls, doorways and windows next; flat roofs last. All built-in plans are single-storey.

![Schematics for all 30 original designs](images/blueprints-all-30.jpg)

| # | Layout | Description |
|---|---|---|
| 01 | Single tile | Placement calibration |
| 02 | Starter deck | 2 x 2 platform |
| 03 | Workshop apron | 3 x 2 platform |
| 04 | Farm terrace | 4 x 3 platform |
| 05 | L-shaped patio | Five tile corner |
| 06 | Sun court | Open central courtyard |
| 07 | Crossroads | Five tile intersection |
| 08 | Long walkway | Five tiles in a line |
| 09 | U-shaped pier | Open courtyard terrace |
| 10 | Stepped plaza | Three widening steps |
| 11 | Watchman's shelter | Compact roofed room |
| 12 | Trail cabin | Two tile roofed room |
| 13 | Hearth cottage | 2 x 2 cabin |
| 14 | Craft hall | 3 x 2 roofed room |
| 15 | Ranch lodge | 3 x 3 spacious hall |
| 16 | Garden enclosure | 3 x 3 walled yard |
| 17 | Twin-wing pavilion | L-shaped roofed hall |
| 18 | Trading court | 4 x 3 walled yard |
| 19 | Glass garden cabin | 2 x 2 glazed cottage |
| 20 | Riverside workshop | 4 x 2 glazed craft hall |
| 21 | Longhouse | 5 x 2 glazed living hall |
| 22 | Courtyard lodge | Horseshoe glazed lodge |
| 23 | Garden pavilion | 3 x 3 open deck |
| 24 | Mountain overlook | Wide stepped terrace |
| 25 | Twin camp courts | Joined patio wings |
| 26 | Harvest hall | 4 x 3 glazed production hall |
| 27 | Storage annexe | 3 x 2 enclosed utility hall |
| 28 | Market arcade | Five-wide courtyard yard |
| 29 | Sanctuary | Cross-shaped glazed hall |
| 30 | Fort courtyard | 5 x 4 defensive yard |

## Using the gallery

Press F6 in a standalone loaded world, select a design and material. Stand on flat clear ground in an owned base with one native building. Aim, rotate and raise/lower, then F7 pins the checked blueprint. Inspect the colored projected outline; F7 again requests only missing placements. F8 cancels any further requests. Work with a single tile first, then a small enclosed room before large plans.

Blue/cyan lines show foundations, roofs and structural edges, gold indicates doorway detail, blue-green indicates windows, and red indicates invalid targets. Projection reuses up to 256 line widgets. Pinned plans stay put while walking. A manually placed piece is counted only when native readback finds the expected owner, base, row, approximate position and orientation. The queue stops on changed terrain/base, obstruction, unconfirmed identity or a previously confirmed piece disappearing. No automatic retry, forced support bypass, save editing or deletion.

## Import your own design

The original Python importer supports suitable MapPal JSON exports containing native square foundations, walls, doorway frames and flat roofs (not arbitrary furniture, circular shapes or multi-storey designs). It produces `BuilderPlans/Custom.tsv` and original programmatic preview PNGs. Use a backup and only import plans you made or have permission to use.

From the installed Workshop folder:
```powershell
python Tools/import_mappal.py "my-layout.json" --mod-dir .
```
Use `--structures-only` only if you deliberately want unsupported objects omitted. Up to 12 custom imported plans, 1–64 pieces each. No direct save-file edit. The current custom TSV reader also supports correctly specified window-wall entries; the MapPal importer itself is still limited to the original four kinds. Data sources and import references are listed in [RIGHTS.md](RIGHTS.md).

## Next steps

- Verify actual native wall/window/roof placements and orientation in the current Steam game.
- Integrate a verified approach to translucent world mesh projection; PWProjection API integration not yet present.
- Native snapping, material requirements and safe multi-storey support.
- Expand the original library and add export/share workflows for authorized player-created buildings.

[Latest builder patch notes](patch-notes/README-v0.7.24-Expanded-F6-Builder.txt)
