BITSBB01 WORKSHOP v0.7.18 — WILD RESOURCE DISCOVERY
Incremental patch for v0.7.17. Existing mines reported visually working.
The previous wild nodes did not change on the user's screen; no post-v0.7.17
runtime log had been received when this build was prepared.

INSTALL
Close Palworld. Back up the world and Mods folder. Extract into
Pal/Binaries/Win64/ue4ss/Mods and approve overwrites. This includes the
complete Bitsbb01PaldiumCrystals folder; all other mods remain installed.
No PalSchema production/recipe/mesh config changes in this ZIP.

CHANGES
* Find wild PalMapObjects and the native PalMapObjectSpawnerSimple family
  separately as well as scanning loaded static mesh components.
* Exact exported resource mesh paths still required. For wild, the
  concrete-model ID is no longer mandatory when the verified non-building
  owner family and the exact mesh agree. Custom building IDs are excluded.
* The spawner owner family is confirmed by the user's two Paldium exports.
  Spawners must have a visible, colliding individual mesh to qualify; no
  noncolliding placeholder or instanced-component origin is decorated.
* A real wild map object's visible mesh may have separate collision.
  Preserve an initially positive collision baseline, but do not reject a
  visible native map object's mesh solely because its own collision is 0.
  Observe visibility, hidden flag, registration, owner and identity.
* Candidate queue prioritizes closer nodes. A wild-only proportional crown
  height floor keeps the larger original rocks from hiding every new tip.
* Existing Paldium Mining Sites I/II classification, generated geometry,
  material files and attachment backend remain as in v0.7.17. Their
  resource output/cost/levels are unchanged. Vanilla mining sites excluded.
* New bounded diagnostics report exact candidate resource mesh, owner class,
  ID, visibility/collision, instancing and discovery-pass counts. If one
  wild family still has no attachments, a bounded read-only camera trace
  every 10 seconds logs the actual mesh and owner hit. It never changes
  the traced actor; only the normal exact scope can enqueue one.
* No game assets, extracted models or textures are distributed. Original
  geometry and colour textures are used with native material references.

SAFETY AND TEST
Standalone authority only; existing original visible meshes, collision,
harvesting, HP, resource yield and respawn are not deliberately altered.
Procedural children are noncolliding/nonreplicated. Same local radius
and caps as v0.7.17. Instanced/HISM/foliage components are read-only
diagnostic candidates until a per-instance transform/lifecycle can be
verified; this patch does not decorate their aggregate component origin.
Because live runtime types and the old error have not been verified, this
is a targeted test patch, not a confirmed in-game fix.

Offline verification: exact mesh scopes incl. no-ID/other IDs, spawner
vs. build, instanced rejection, separate collider visibility, mock
full discovery/queue to overlay dispatch and depletion hide/show,
existing mine geometry exactly equal to v0.7.17 across 40 comparisons,
original geometry and 210 larger-rock crown checks, unchanged material
textures and unchanged attachment backend.

TEST ONLY WILD NODES: approach one ore rock and one wild Paldium rock,
give the discovery pass time to work. If unchanged, look directly at a
rock for approximately 15 seconds (read-only camera trace runs every 10
seconds when needed) and then send the UE4SS.log after a few minutes in
the world. Relevant entries start [Bitsbb01PaldiumCrystals].
If the log reports instanced-or-unknown or owner-rejected, it provides
evidence for a subsequent targeted patch. If it reports visual attached
but a rock remains unchanged, examine size/transform/material readback.

ROLLBACK
Close Palworld and restore ONLY Bitsbb01PaldiumCrystals from v0.7.17.
To disable wild cosmetics while retaining mines, set WildNodes=false,
WildOre=false in bbpv_crystal_config.lua. Keep MiningSites=true.
