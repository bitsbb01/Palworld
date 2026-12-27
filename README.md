# Bitsbb01 Palworld Weapon & Tool Reskins

A work-in-progress project for Palworld (Steam/Windows) cosmetic equipment reskins.

## Planned packs

- **Ghost Collection** — black and purple weapon and tool skins.
- **Inferno Collection** — black and red weapon and tool skins.

These are **texture-only replacements** intended to preserve the original equipment geometry, crafting requirements, animations, and game statistics. Nothing is released or tested yet.

## Planned equipment

Pickaxes, hatchets/axes, spears, swords, bows, crossbows, handguns, shotguns, assault rifles, rocket launchers and other compatible equipment, subject to verification of actual game assets.

## Development workflow

1. Locate relevant weapon and tool texture/material assets using FModel and matching Palworld mappings.
2. Export only the necessary texture assets (PNG) and record their original paths. Avoid committing original game textures to this public repository.
3. Produce two palette variants per asset; keep normal maps and material masks intact unless a material change is intentionally required.
4. Repackage cooked assets with a toolchain compatible with the current Steam release and test in-game.
5. Distribute tested mod `.pak` files through GitHub Releases with installation, compatibility and uninstall instructions.

## Repository policy

- Do not upload full game archives or redistributed original game asset dumps.
- Keep working exports locally or in private storage; only upload original mod source and release files that may be distributed.
- Each pack should support straightforward removal without touching the original game installation files.

## Status

Planning and asset identification. No working game mod has been produced or tested.

## References

- [Palworld Modding Wiki — FModel](https://pwmodding.wiki/docs/developers/useful-tools/fmodel)
- [Palworld Modding Wiki — Asset swapping](https://pwmodding.wiki/docs/developers/3d-modeling/asset-swapping/Home)
