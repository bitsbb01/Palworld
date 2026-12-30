BITSBB01 WORKSHOP v0.7.4 — STONE & METAL BUILDING APPEARANCE PREVIEW
Target: Steam Palworld v1.1.0.106683; UE4SS / PalSchema.
Private update for the existing working Workshop installation (v0.6.4 + v0.7.2 + v0.7.3).
This is NOT a full standalone Workshop ZIP. No source building PAKs, no new DLLs,
no additional mods, no Unreal Editor required. For personal testing only.

INSTALL / TEST
1. Close Palworld. Back up your save and current Workshop installation.
2. Keep v0.7.3 installed. Extract this ZIP into Pal/Binaries/Win64/ue4ss/Mods.
   Overwrite the changed Workshop files. Do not remove other Workshop files
   or PalSchema modules. Do not install the original StoneBuilding/MetalBuilding PAKs.
3. Start Palworld and enter a standalone single-player test world.
   UE4SS.log should report v0.7.4 Workshop ready. Building appearance starts OFF.
4. Build or stand near a few stone and metal pieces. Use ESC > Bitsbb01 Workshop
   > Base & Building > Advanced building > Building appearance.
5. Choose Stone replacements, Metal replacements, or Both collections.
   Close the menu and allow several seconds per piece. Reopen the selection page
   to check its Loaded replacements count. Test doors, roofs, floors and walls
   together. Do not try the prototype on a multiplayer server.
6. Choose Restore original buildings to revert. The original render is restored
   before an owned overlay is destroyed; native destruction can take several
   ticks to confirm. Restore before leaving your world. The setting resets to
   Original on map transition and restart, not saved as an enabled preference.
7. If objects disappear, overlap, have wrong orientation/materials, or stall,
   switch to Original. If there is a crash, restore the previous Workshop files
   from your backup and send UE4SS.log. Useful log entries contain BUILDING,
   OVERLAY VERIFIED, ORIGINAL RENDER RESTORED, and ABORT.

WHAT'S INCLUDED
- 20 stone and 16 metal supplied replacement meshes, converted from UEModel.
  Preserves source centimeter coordinates, section indices, face winding,
  material-slot mapping, normals/tangents and up to four distinct UV channels.
- 32,604 visible triangles. Source zero-area triangles removed; no shape scaling.
  Four invalid source tangent vectors in the stone corner roof reconstructed.
- Base-color PNGs from the provided replacement packs, capped at 1024 pixels.
  Stone uses exported material property values when the runtime getter confirms
  the material parameter. Eight metal instances lack JSON override exports; these
  use supplied brushed-steel/graphite surfaces as an approximate finish instead
  of the legacy wood atlas imports. Exact layered shader appearance is NOT proven.
  Stock glass is retained. Normal/packed mask textures use local native/neutral
  maps; generic imported PNG normal/mask compression remains unverified.
- Native original collision, snapping, support, construction, health, durability,
  door behavior, multiplayer replication and save data are not changed.
  A cosmetic child follows its original component. Its collision/replication are
  disabled and original render flags are leased only after API readback.
- The preview scans only verified placed, non-instanced building components in
  the same standalone world. 25m activation/35m removal, maximum 16 simultaneous
  replacements, one creation per two-second tick, incremental scan. Unmatched
  pieces or unverified material/attachment/ownership remain stock. This is NOT
  a permanent distance-independent whole-map asset swap. Three failed attempts
  or uncertain native creation stop the preview and request restoration.
- Existing Palbox Designer model and other Workshop settings unchanged, apart
  from the shared backend accepting optional UV channels for these new meshes.
  No changes to Pal variants, equipment, classic throwing, sphere modules,
  skill fruits, crusher, or LazyBuilder settings and blueprint functionality.

RIGHTS / SOURCE
Private user-provided references: StoneBuilding P (Nexus mod 6294) and
MetalBuilding (Nexus mod 6280); UEModel and PNG exports supplied by the user.
Original mod authors retain their rights. Not a grant of redistribution permission.
No original PAK, raw cooked assets, stock game textures or external mod scripts
are distributed in this patch. Do not publish the converted assets to GitHub,
Nexus or any public site without appropriate asset rights. A public Workshop
release requires cleared assets or original building designs.

ROLLBACK
Restore main.lua, bbpv_hub_menu.lua and bbpv_terminal_geometry_backend.lua
from the backed-up v0.7.3 installation. Remove only the three new
bbpv_building_*.lua files and Bitsbb01PalVariants/Buildings if desired.
Do not delete your existing Workshop or PalSchema mods.
