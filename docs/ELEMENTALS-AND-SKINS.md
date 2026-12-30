# Elemental variants, skins and original authored data

The public source includes the full Workshop runtime feature logic, not merely builder scripts.

| Area | Source |
|---|---|
| Elemental variant mapping (204 base IDs, 1,632 alternate IDs including optional Arianrhod) | [Current registry](../source/reference-data/elemental-variant-registry.json), [runtime mapping](../source/Bitsbb01PalVariants/Scripts/bbpv_wild_forms_data.lua) |
| Per-species shuffled draws and 75% default when enabled | [wild forms controller](../source/Bitsbb01PalVariants/Scripts/bbpv_wild_forms.lua), [shuffle bag](../source/Bitsbb01PalVariants/Scripts/bbpv_bag.lua) |
| Element colors and separate Lucky behavior | [Pal colors](../source/Bitsbb01PalVariants/Scripts/bbpv_pal_colors.lua), [element assignments](../source/Bitsbb01PalVariants/Scripts/bbpv_element_assignments.lua), [Lucky humans](../source/Bitsbb01PalVariants/Scripts/bbpv_lucky_humans.lua) |
| Equipment skin collections (Ghost, Inferno, Cyberpunk, Survivor, Royal, Frozen, Dragon, Stealth, Toxic, Celestial, Designer) | [equipment controller](../source/Bitsbb01PalVariants/Scripts/bbpv_equipment.lua), [geometry scripts](../source/Bitsbb01PalVariants/Equipment/Scripts/), [ten original reticle images](../source/Bitsbb01PalVariants/Textures/Reticles/) |
| Sphere shell and inventory icon procedural artwork | [shell generator](../source/tools/make_spheres.py), [icon generator](../source/tools/make_sphere_icons.py); historical dev paths may need adjustment |
| Skill fruit and crusher recipes | [original reference definitions](../source/reference-data/PalSchema/mods/) |

Original custom IDs and rules are visible. The data reference is historical in parts and deliberately does not include an enabled marker: it is not an install pack. Current registry is not proof that native rows successfully registered. Arianrhod requires its third-party dependency; the latest private log reported unresolved native skill enums.

Private converted meshes, original base-game assets and their recolored portraits, and permission-unverified third-party assets are excluded. Their visual selections and compatibility scripts remain documented. See [rights and dependency policy](RIGHTS.md).
