# Carvepath inventory

Written 2026-12-10 for work package P0.3. Sources, all read-only (`~/projects/carvepath`, at its
checked-out state):

- `crates/engine` (8,482 lines in 11 files), `crates/engine/tests` (10 files + `data/`),
  `crates/exporter` (595 lines), `crates/plugin` (forms' behaviour),
  `packaging/plugin/plugin.json` + `packaging/exporter/plugin.json`, expanded with
  `python3 tools/manifest.py` (read-only: prints to stdout).
- Completeness oracles, both captured and cross-checked:
  - `cargo test -p carvepath-engine -- --list` (built with `CARGO_TARGET_DIR` outside the tree and
    `--locked`, so nothing in the read-only project changed): **140 tests** — 129 in 10 integration
    test files, 11 inline in `src/` (4 `estimate.rs`, 7 `laser.rs`). Every one is listed in §2.
  - The expanded manifest: every entry and field is listed in §4.

## Tags

Every item gets one tag and a native home (the work package that builds it):

| Tag | Meaning | Native home |
|---|---|---|
| **M** | Maths — coordinates in, geometry out | `solidcore-toolpath` (phase 1), via the kernel where it reads bodies |
| **C** | Choice — data, parameters, defaults, ordering | `crates/feature-routing` (phase 2), document data (phase 3) |
| **W** | Writer — G-code output | the writer in phase 2 (P2.3/P2.4), file writing in `crates/io` (D3) |
| **X** | Plugin workaround — **not ported**; the native behaviour replaces it | noted per item |

Items tagged **P8** are laser: ported in P8.1 (routing-solidcraft #54, 2026-12-14) — the maths in
`solidcore-toolpath`'s `laser.rs`, the choices in `feature-routing`'s `laser.rs`, the writer's
`laser_gcode`, the command `routing.toolpath.laser_profile` (experimental, as Carvepath's entry
is). D4's wording stands for the upstream series: laser is not in the first upstream series.

Line numbers are `file:line` in `crates/engine/src/` unless stated. `pub(crate)` items are listed
where they matter to porting (they are load-bearing inside the crate).

---

## 1. Public API

### lib.rs (899) — types, regions, sketch reading, V-carve

| Item | Line | Tag | Native home |
|---|---|---|---|
| `pub mod` ×10 (clearing…store) | 22–31 | — | module layout is ours to choose |
| `pub type P2` | 33 | M | solidcore-toolpath point type (or `cad-values`) |
| `pub fn signed_area` | 36 | M | P1.1 |
| `pub struct Sketch` | 50 | X | plugin's JSON drawing of the design; native: document sketches via persistent refs (P3.2) |
| `pub struct Curve` | 58 | X | as `Sketch` |
| `pub struct Profile` | 79 | X | as `Sketch` |
| `pub struct Params` | 88 | C | P2.1 (V-carve operation params) |
| `pub struct Toolpath` (result) | 144 | M | P1 result type: passes + stats |
| `pub struct Stats` | 156 | M | P1 (clamped-point counts etc.) |
| `pub struct Error` | 169 | C | error type per crate |
| `pub struct Region` | 312 | M | P1.1 |
| `Region::contains` | 318 | M | P1.1 |
| `Region::loops` | 321 | M | P1.1 |
| `Region::edge_distance` | 325 | M | P1.1 |
| `pub fn simplify` | 506 | M | P1.5 |
| `pub fn validate` | 571 | C | P2.1 validation |
| `pub fn sketch_regions` | 593 | M | P1.1 (source: native profile refs, not sketch JSON) |
| `pub fn picked_regions` | 615 | M | P1.1 / P3.2 (picked sources) |
| `pub fn sketch_circles` | 634 | M | P1.4 (drill sources from native sketch circles) |
| `pub struct Path` | 640 | M | P1 (open/closed polyline) |
| `pub fn sketch_paths` | 649 | M | P1 (curve chaining; tests/paths.rs) |
| `pub fn max_inscribed_radius` | 713 | M | P1 |
| `pub fn vcarve` | 718 | M | P1.3 |
| `pub fn vcarve_regions` | 727 | M | P1.3 (medial axis from constrained Delaunay — `spade`, already in the workspace) |
| `pub fn ramp_loop` | 851 | M | P1.1 |
| `pub fn parse_sketch` | 897 | X | plugin's sketch JSON; native reads the document |

### ops.rs (2,373) — tools, paths, the 2D operations, arcs, the G-code job writer

| Item | Line | Tag | Native home |
|---|---|---|---|
| `pub enum ToolKind` | 18 | C | P2.1 (end mill, ball, bull, V, tapered ball, drill, engraver, laser…) |
| `pub struct Tool` | 35 | C | P2.1; geometry methods below are M |
| `Tool::is_laser` | 117 | C | P2.1 |
| `Tool::laser_passes` | 121 | P8/C | P8 |
| `Tool::radius` | 124 | M | P1 |
| `Tool::stepover_base` | 129 | M | P1 |
| `Tool::stepover_width` | 133 | M | P1 (tests/library.rs) |
| `Tool::tan_half` | 136 | M | P1 |
| `Tool::profile_height` | 141 | M | P1 (exact profile per tool kind) |
| `Tool::chip_load` | 166 | C | P2.1 cutting data |
| `Tool::max_cut_depth` | 171 | M | P1 (flute length vs cone) |
| `Tool::name` | 180 | C | P2.1 |
| `pub struct Move` | 249 | M | P1 path move (to, rapid) |
| `pub struct Pass` | 257 | M | P1 path pass |
| `Pass::start` | 265 | M | P1 |
| `pub struct Operation` | 272 | M | P1 (named passes + tool + warnings; name/warnings ride along from C) |
| `Operation::is_laser` | 286 | C | P2.1 |
| `Operation::deepest` | 289 | M | P1 |
| `Operation::cut_length` | 292 | M | P1 (time estimates) |
| `pub fn pass_depths` | 306 | M | P1.2 |
| `pub fn ramp_closed` | 322 | M | P1.1 |
| `pub fn ramp_open` | 360 | M | P1.1 |
| `pub enum TabShape` | 454 | M | P1.2 (flat/ramped tabs) |
| `pub enum Side` | 553 | C | P2.1 (outside/inside/on; also double-sided Side in setup.rs) |
| `pub enum Direction` | 564 | C | P2.1 (climb/conventional) |
| `pub struct ProfileParams` | 571 | C | P2.1 |
| `pub fn profile` | 664 | M | P1.2 |
| `pub enum PocketStyle` | 882 | C | P2.1 |
| `pub struct PocketParams` | 891 | C | P2.1 |
| `pub fn pocket` | 1008 | M | P1.2 |
| `pub struct DrillParams` | 1166 | C | P2.1 |
| `pub fn drill` | 1197 | M | P1.4 |
| `pub struct ChamferParams` | 1255 | C | P2.1 |
| `pub fn chamfer_depth` | 1280 | M | P1.3 |
| `pub fn chamfer` | 1284 | M | P1.3 |
| `pub fn vcarve_operations` | 1316 | C | P4.3 orchestration (V-carve ops + clearing tool's ops) |
| `pub struct InlayParams` | 1341 | C | P2.1 |
| `pub const INLAY_PLUG_GAP` | 1372 | C | P2.1 constant |
| `pub fn inlay_plug_shift` | 1376 | M | P1.3 |
| `pub fn shift_x` | 1382 | M | P1 |
| `pub fn inlay_male_regions` | 1388 | M | P1.3 |
| `pub fn inlay` | 1404 | M | P1.3 |
| `ARC_TOLERANCE_MM` / `ARC_MIN_STEPS` / `ARC_MAX_RADIUS_MM` | 1436–38 | M | P1.5 |
| `pub fn job_gcode` | 1512 | W | P2.3 |
| `pub fn job_gcode_post` | 1519 | W | P2.3 (the post-processor writer; goldens' oracle) |
| `pub fn job_gcode_notes` | 1524 | W | P2.3 (warnings/estimate as comments) |
| `pub fn job_tools` | 1713 | C | P2.1 cutting order / tool grouping |
| `pub fn distance_to_loops` | 1725 | M | P1 |
| `pub enum Fill` | 1733 | C | P2.1 |
| `pub struct EngraveParams` | 1745 | C | P2.1 |
| `pub fn cut_width` | 1770 | M | P1.4 |
| `pub fn quick_engrave` | 1779 | M | P1.4 |
| `pub enum FluteRamp` | 1838 | C | P2.1 |
| `pub struct FluteParams` | 1852 | C | P2.1 |
| `pub fn flute` | 1899 | M | P1.4 |
| `pub struct PrismParams` | 1936 | C | P2.1 |
| `pub fn prism` | 1961 | M | P1.3 |
| `pub struct ThreadParams` | 1986 | C | P2.1 |
| `pub fn thread_mill` | 2028 | M | P1.4 (helical thread paths) |
| `pub fn joined_by_travel` | 2105 | M | P1.2 (pass joining moves) |
| `pub fn with_direction_ticks` | 2126 | M | P1.5 (direction ticks) |
| `pub const DRAWING_MAX_POINTS` | 2163 | X | the plugin's 3D-sketch drawing budget; native: overlay decimation (P6.1) |
| `pub struct Drawing` | 2171 | X | as above |
| `pub fn drawing` | 2189 | X | as above (native overlay needs no point budget) |
| `pub fn simplify_indices` | 2255 | M | P1.5 |
| `pub fn dist_to_segment` | 2286 | M | P1.5 |
| `pub fn fit_arc` | 2304 | M | P1.5 (G2/G3 from turning sense — v0.1.4's fix) |

`pub(crate)` in ops.rs, load-bearing for the port: `Tool::validate` (198), `Pass::cut` (262),
`apply_tabs` (398), `orient` (624), `side_loops` (638), `tab_centres` (810), `ring_length` (833),
`tab_intervals` (874), `struct Out` (1442, the G-code line writer — P2.3), `ARC_TOLERANCE_MM`.

### clearing.rs (73)

| Item | Line | Tag | Native home |
|---|---|---|---|
| `pub fn inset` | 50 | M | P1.2 (pocket clearing, around islands) |
| `pub fn pocket` | 61 | M | P1.2 |

### job.rs (740) — the job model, staleness, host plumbing

| Item | Line | Tag | Native home |
|---|---|---|---|
| `METADATA_KEY` / `LEGACY_METADATA_KEY` | 12, 14 | X / (P10.1 reads them) | import source keys |
| `pub fn sketch_names` | 17 | X | native: document model |
| `pub fn stored` | 22 | X | metadata blob read |
| `pub enum InlayPart` | 28 | C | P2.1 |
| `pub enum Kind` | 37 | C | P2.1 (toolpath kinds) |
| `Kind::tool_mut` / `tool` / `depth` / `accepts` | 56–106 | C | P2.1 |
| `Kind::use_library_tool` | 122 | C | P2.2 (library tool into a definition) — ported in PR #11 with `Kind::tool_mut`; the oracle test `a_v_bit_toolpath_takes_its_bit_s_diameter_from_the_library` (tests/job.rs:177) is covered by `use_library_tool_takes_the_libraries_shape` |
| `Kind::label` | 152 | C | P2.1 |
| `Kind::relief` / `image` | 175, 183 | C | P2.1 accessors |
| `pub struct ToolpathDef` | 194 | C | P2.1 (a definition; native adds stable id — plan §5.1) |
| `ToolpathDef::picked` | 220 | X | filters the plugin sketch JSON; native: source refs resolve (P3.2) |
| `pub struct Job` | 244 | C | P2.1 |
| `Job::upsert` / `remove` / `move_to` / `fresh_name` | 262–314 | C | P2.1 (list editing) |
| `Job::drop_undrawn` | 270 | X | deletes toolpaths whose 3D-sketch drawing was deleted; native toolpaths are not drawings |
| `Job::time` | 293 | C | P2.1 (per-toolpath estimated time) |
| `Job::out_of_date` | 298 | X→P3.3 | plugin fingerprint check; native: input fingerprints (P3.3) |
| `pub fn compute` | 327 | C | P4.3 dispatch (re-implemented natively; the maths it calls is P1) |
| `pub fn compute_relief` | 423 | C | P4.3 |
| `pub fn image_keys` | 440 | X | metadata keys |
| `pub fn compute_image` | 449 | C | P4.3 |
| `pub fn with_detail` / `with_model_gap` / `with_job_feeds` | 474–597 | C | P2.1/P4.3 adjustments |
| `pub struct Plane` + `xy`/`normal`/`to_world`/`faces_down` | 505–535 | M | P1 (plane maths) |
| `Plane::of_sketch` | 517 | X | reads the plugin's inspect reply; native: document planes |
| `pub fn to_machine` | 542 | M | P1 (machine coordinates) |
| `pub fn kind_word` | 559 | C | P2.1 |
| `pub fn v_tool_for` / `clear_tool_for` | 573, 578 | C | P2.1/P4.3 |
| `pub type Models` | 593 | C | heightmap cache type (native: D2 derived cache) |
| `pub fn rebuild` | 610 | X | host-callback plumbing (`run(cmd, params)`); native runs in-process |
| `pub fn fnv_hex` | 656 | X | fingerprint detail; native uses a proper digest (P3.3) |
| `pub fn sketch_source` / `body_source` / `sources_fingerprint` | 681–707 | X→P3.3 | plugin inspect/metadata fingerprints; native fingerprints (P3.3) |
### relief.rs (1,102) — heightmaps, 3D roughing and finishing, body reading

| Item | Line | Tag | Native home |
|---|---|---|---|
| `pub struct ReliefSource` | 22 | C | P2.1 (body-vs-image choice, model thickness) |
| `pub struct GridSpec` + `count`/`point` | 45–58 | M | P1.6 |
| `pub const MAX_SAMPLES` | 64 | M | P1.6 |
| `GridSpec::check` | 67 | M | P1.6 (the check lives on `ReliefSource`, not `GridSpec`; ported there) |
| `GridSpec::grid` | 82 | M | P1.6 |
| `ReliefSource::heightmap` | 114 | M | P1.6 (placement of samples) |
| `pub fn parse_pick` | 141 | X | parses a host pick reply; native queries the kernel in-process |
| `pub struct Heightmap` | 162 | M | P1.6 |
| `Heightmap::from_fn`/`x`/`y`/`x_max`/`y_max`/`lowest` | 174–199 | M | P1.6 |
| `Heightmap::with_border` | 207 | M | P1.6 (v0.1.5's border fix) |
| `Heightmap::compensate` | 224 | M | P1.6 (tool compensation) |
| `Heightmap::dilated` | 302 | M | P1.6 |
| `Heightmap::crest_safe` | 324 | M | P1.6 |
| `Heightmap::sample` | 350 | M | P1.6 |
| `pub enum RasterDir` | 372 | C | P2.1 |
| `pub struct FinishParams` | 384 | C | P2.1 |
| `pub fn finishing` | 450 | M | P1.6 (rasters) |
| `pub struct RoughParams` | 487 | C | P2.1 |
| `pub fn contours` | 515 | M | P1.6 (marching squares) |
| `pub fn level_regions` | 616 | M | P1.6 |
| `pub fn roughing` | 662 | M | P1.6 |
| `pub fn thin_for_preview` | 726 | X | 3D-sketch drawing budget; native: display decimation (P6.1) |
| `pub fn bbox_from_measure` | 754 | X | host inspect reply |
| `RAYS_PER_PICK` / `MESH_BUDGET_TRIANGLES` | 770, 773 | M | ~~P1.6 policy constants~~ superseded by decision #2's outcome (2026-12-11): exact `Body::fire_rays` sampling, no mesh budgeting; not ported |
| `pub type Mesh` / `pub fn parse_mesh` | 776, 779 | M / X | ~~mesh type is P1.6~~ superseded by decision #2's outcome (2026-12-11): no mesh sampling; not ported |
| `pub fn sample_mesh` | 800 | M | ~~P1.6 (mesh sampling — allowed for display-like sampling per D1)~~ superseded by decision #2's outcome (2026-12-11): exact `Body::fire_rays` sampling above layer 3; not ported |
| `pub fn place_mesh` | 843 | M | ~~P1.6~~ superseded by decision #2's outcome (2026-12-11); not ported |
| `pub enum ReadBy` | 870 | C | reporting which read path was used |
| `SECONDS_PER_RAY` / `AUTO_RAY_LIMIT` | 881, 885 | C | policy |
| `CACHE_KEY`/`LEGACY_CACHE_KEY`/`CACHE_ENTRIES`/`cache_key` | 888–896 | X | heightmap cache in design metadata; native: D2 derived cache, not saved |
| `pub fn b64_encode`/`b64_decode` | 915, 930 | X | metadata encoding |
| `pub fn encode_heightmap`/`decode_heightmap` | 955, 967 | X | as above |
| `pub fn cache_with`/`cache_lookup` | 982, 988 | X | as above |
| `pub struct ReadModel` / `pub fn read_body` | 994, 1010 | X | host-driven body reading (inspect + mesh + ray batches); native: kernel through the engine (P1.6/P4) |

### image.rs (501) — grayscale images, photo V-carve, keep-cache

| Item | Line | Tag | Native home |
|---|---|---|---|
| `KEEP_PIXELS`/`IMAGES_KEY`/`LEGACY_IMAGES_KEY`/`KEEP_BYTES` | 16–27 | X | metadata keep-cache policy |
| `pub struct Gray` | 31 | M | P1.6 (or the workspace's existing `image` crate — check before porting, plan §4.2) |
| `Gray::decode` | 41 | X→C | porting the `png`/`jpeg-decoder` use is not required: SolidCraft's workspace already decodes images; wire natively |
| `Gray::at` | 53 | M | P1.6 |
| `Gray::shrink_to`/`shrink_max` | 66, 72 | M | P1.6 (ridge-preserving shrink) |
| `Gray::encode`/`decode_kept` | 106, 125 | X | metadata encoding |
| `pub fn keep_image`/`kept_image`/`image_key`/`budget_for`/`for_keeping` | 205–229 | X | metadata keep-cache |
| `pub struct ImagePlace` + `check`/`height`/`pixel`/`value` | 246–282 | M | P1.6 (placement; `check` is P2.1 validation) |
| `pub struct ImageRelief` + `heightmap`/`heightmap_detail` | 297–319 | M | P1.6 |
| `pub enum LineDir` | 368 | C | P2.1 |
| `pub struct PhotoParams` + `black_depth` | 378–409 | C / M | P2.1 / P1.6 |
| `pub fn photo_vcarve` | 417 | M | P1.6 |

### library.rs (591) — tool database format and starter set

| Item | Line | Tag | Native home |
|---|---|---|---|
| `FILE_NAME` / `VERSION` | 11, 13 | C | P2.2 (read/write Carvepath's library JSON unchanged) |
| `pub struct Cutting` | 18 | C | P2.2 |
| `pub struct Number` | 66 | C | P2.2 |
| `pub struct Geometry` | 74 | C | P2.2 |
| `pub struct LibTool` | 109 | C | P2.2 |
| `LibTool::units`/`cutting_for`/`number_on`/`tool_for` | 125–148 | C | P2.2 (`tool_for` bridges to the P2.1 `Tool`) |
| `pub struct Group` / `pub struct Library` | 178, 185 | C | P2.2 |
| `Library::tools`/`find`/`find_mut`/`fresh_id` | 199–214 | C | P2.2 |
| `Library::parse`/`to_text`/`check` | 225–239 | C | P2.2 |
| `pub fn starter` | 286 | C | P2.2 (the researched starter set) — ported verbatim in PR #11, laser entry and all (a file written here must read back in Carvepath; laser toolpaths are P8, so the entry is data nothing runs until then) |
| `DESIGN_KEY` | 540 | X | design-metadata copy of the library — not ported; `routing.import_carvepath` (P10.1) reads the plugin's metadata with serde_json directly |
| `pub fn copy_value`/`copy_in`/`design_library` | 543–556 | X→C | metadata plumbing is X; the design's tool snapshot itself is P2.2 document data — ported in PR #11 as `ToolSnapshot { library, tools }` with `Library::find`'s lookup (a new type, not a port: upstream copied its whole library; plan §5.1's `RoutingJob.tools` is this type, P3.1 stores it in `Document.routing`) |
| `pub fn job_context` | 562 | C | P2.2 (material + machine selection) |
| `pub fn feeds_for_job` | 574 | C | P2.2 (apply library cutting data to the job) |

### estimate.rs (210) — cut-time estimates

| Item | Line | Tag | Native home |
|---|---|---|---|
| `pub const RAPID` | 12 | C | P2.1 (default rapid feeds, mm and in) |
| `pub struct Estimate` + `text` | 15–24 | M | P1.7 |
| `pub fn duration_text` | 30 | M | P1.7 |
| `pub fn estimate` | 44 | M | P1.7 (integrates feeds, arcs, rapids, dwells over a program; needs the writer's `Syntax`) |

Inline tests (4): `feeds_rapids_and_dwells`, `arcs_and_helices`, `comments_line_numbers_and_stops`,
`durations_read_as_people_say_them` — all P1.7.

### laser.rs (452) — **ported in P8.1** (routing-solidcraft #54, 2026-12-14)

| Item | Line | Tag | Native home |
|---|---|---|---|
| `pub enum PassOrder` | 23 | P8/C | P8 — `solidcore-toolpath`'s `laser.rs` (plain), `feature-routing`'s `laser.rs` (the serde shape) |
| `pub struct LaserParams` | 33 | P8/C | P8 — `feature-routing`'s `laser.rs` (field names, defaults and serde shapes upstream's; `LaserSpec` in solidcore carries the maths' own copy, with `passes` — the shared `ToolSpec` gains no laser fields) |
| `pub fn laser_tool` | 69 | P8/C | P8 — `feature-routing`'s `laser.rs` (kerf 0.1, feed 300, power 100, 2 passes) |
| `pub fn profile` | 122 | P8/M | P8 — `solidcore-toolpath`'s `laser.rs::laser_profile` (`LaserSpec`, `LaserError`, `depth_of`, `outside_bridges`) |
| `pub struct LaserSetup` + `check` | 204–224 | P8/C | P8 — `feature-routing`'s `laser.rs` (`Setup.laser`, `laser_or_default`; the machine-setup keys that would write it are a follow-up, inventory §4.2) |
| `pub fn laser_gcode` | 243 | P8/W | P8 — `feature-routing`'s `gcode.rs::laser_gcode` (returns `Result`, checks every number, caps arc runs; the golden `laser-xtool-d1.nc` is its oracle) |

Inline tests (7): **all ported.** The kerf offset
(`outside_is_offset_by_half_the_kerf_and_stays_at_z0`), hole-before-outline and passes
(`holes_are_cut_before_their_outline_and_passes_repeat`) and bridges (`bridges_leave_gaps_of_their_length`)
in `solidcore-toolpath`; the router refusal at the command (`laser_profile_refuses_a_router_tool`,
engine); no-Z/power scaling (`the_program_never_moves_z_and_scales_power`), circles-as-arcs
(`circles_become_arcs`) and air assist (`air_assist_codes_only_when_set`) in the writer's tests.
One test is new: `a_shape_smaller_than_the_kerf_is_refused` (a refusal upstream's form gave at the
plugin layer).

### setup.rs (776) — job and machine setup, post, dialects, warnings

| Item | Line | Tag | Native home |
|---|---|---|---|
| `METADATA_KEY` | 13 | X | (P10.1 reads it) |
| `pub enum Datum`/`ZZero`/`JobType`/`Flip` | 18–49 | C | P2.1 |
| `pub enum JobUnits` + `mm` | 58–66 | C | P2.1 |
| `pub enum Resolution` + `detail` | 77–86 | C | P2.1 (modeling resolution) |
| `pub enum Side` (double-sided) | 97 | C | P2.1 |
| `pub struct JobSetup` | 105 | C | P2.1 |
| `JobSetup::origin`/`z_shift`/`z_shift_for`/`flipped` | 162–195 | M | P1 (datum/coordinate maths) — P2.1 disposition: `origin`/`z_shift`/`z_shift_for` live in `feature-routing` as the setup's interpretation of where the zero is (the app-geometry ratchet does not grade them); `flipped` is a point mirror — coordinate maths, lands in solidcore with P4.3's side-2 compute, and its M-tagged oracle test (`side_two_is_mirrored_...`) comes with it |
| `JobSetup::double_sided`/`check` | 190, 201 | C | P2.1 |
| `pub enum Units`/`ToolChange`/`SpindleStart`/`ModelPosition` | 221–253 | C | P2.1/P2.3 (post data) |
| `pub struct MachineSetup` | 266 | C | P2.1 |
| `Setup::machine_or_default`/`spindle_start`/`model_gap_above`/`check` | 300–348 | C | P2.1 (`spindle_start` carries the legacy `spindle_delay` migration — keep the rule, not the key) |
| `pub struct Setup` + `laser_or_default`/`model_placement`/`model_gap_above` | 382–420 | C | P2.1 — taken without `laser`/`laser_or_default`; P8.1 added `Setup.laser` and `laser_or_default` (serde defaults keep older designs reading fine) |
| `pub fn stored`/`stored_in_reply` | 431, 437 | X | metadata reads |
| `pub fn place`/`place_side` | 446, 453 | M | P1 (machine placement; side mirroring) — P2.1 disposition: P4.3, with `JobSetup::flipped` (see above) |
| `pub fn check_against` | 469 | C | P2.1 warnings (bed, material edges) — P2.1 disposition: reassigned to P2.3; it warns on *computed* results (a cut past the flute length, off the material, into the bed), which need name+tool attached and do not exist until P4.3; the plan's P2.3 line lists "warnings". P2.1 ships the setups' own limits (`JobSetup::check`, `MachineSetup::check`) |
| `pub struct Post` + `for_side`/`plain`/`from_setup` | 504–697 | W | P2.3 |
| `pub struct Syntax` + `dwell_code` + `Syntax::GRBL` | 528–560 | W | P2.3 |
| `pub enum Dialect` + `ALL`/`name`/`syntax` | 577–606 | W | P2.3 (GRBL, Mach/UCCNC, Masso, LinuxCNC, Marlin) — P2.1 took `Dialect` + `ALL` + `name` + `has_m6` (only Marlin lacks M6, what `MachineSetup::check` needs) into `feature-routing` as data; `syntax()`/`Syntax`/`Post` stay P2.3 |
| `pub enum Comment`/`Pause`/`Dwell` | 634–653 | W | P2.3 |
| `pub fn estimate_ops` | 730 | M | P1.7 |
| `pub fn model_depth`/`lower_model`/`gap_for_map` | 745–759 | M | P1.6 |
| `pub fn check_tools` | 766 | C | P2.1 warnings — P2.1 disposition: reassigned to P2.3, as `check_against` |

### store.rs (170) — chunked metadata blobs: **all X, not ported**

`CHUNK` (8), `put` (26), `put_wanted` (68), `sizes` (97), `get` (104), `drop_all` (115),
`migrate` (134), `apply` (157): the plugin's workaround for storing images and heightmaps inside
design metadata under the 64 KiB-per-value limit. Native: computed paths are a derived cache
(D2, not saved); images are read from their files through SolidCraft's I/O; no blob chunks exist.

---

## 2. Tests (140 — the porting oracle)

Tag legend as §Tags; "port to" gives the WP. Tests verify the item above them unless noted.

### tests/engine.rs — 17 (end-to-end V-carve: lettering, clearing, ramping) → mostly P1.2/P1.3

| Test | Line | Tag | Port to |
|---|---|---|---|
| `rectangle_centreline_depth_is_exact` | 35 | M | P1.3 |
| `ob_lettering_carves_two_regions_and_skips_counters` | 64 | M | P1.3 |
| `ob_groove_never_cuts_past_the_letter_edges` | 72 | M | P1.3 |
| `ob_depth_matches_stroke_width` | 98 | M | P1.3 |
| `max_depth_clamps` | 111 | M | P1.3 |
| `gcode_is_well_formed` | 119 | W/M | P4.3 (was P2.3 + P1.3: the writer landed, but the test also needs `vcarve_operations` and the OB fixture, which is test-private in solidcore-toolpath — sharing it is P4.3's call; the well-formedness the writer side adds is byte-for-byte in the goldens) |
| `no_flat_tool_means_no_clearing` | 148 | M | P1.2 |
| `rectangle_floor_is_pocketed_and_walls_traced` | 156 | M | P1.2 |
| `ob_clearing_stays_off_the_walls` | 193 | M | P1.2 |
| `stepdown_makes_layers` | 216 | M | P1.2 |
| `two_tool_gcode_orders_clearing_first_with_a_pause` | 226 | W | P4.3 (was P2.3: as above — needs `vcarve_operations`' clearing-then-V order and the OB fixture; the writer's two-tool ordering with a pause between is byte-for-byte in the goldens) |
| `narrow_floor_gets_vbit_floor_passes_with_low_ridges` | 235 | M | P1.2/P1.3 |
| `floor_passes_skip_what_the_end_mill_cleared` | 264 | M | P1.2 |
| `end_mill_ramps_in_and_cuts_every_loop_fully_at_depth` | 319 | M | P1.1/P1.2 |
| `short_loops_lap_around_while_ramping` | 356 | M | P1.1 |
| `zero_ramp_angle_plunges` | 375 | M | P1.1 |
| `an_empty_region_contains_nothing` | 384 | M | P1.1 |

### tests/gcode_golden.rs — 1 → P2.3 (the byte-for-byte gate)

`the_writer_s_output_matches_the_golden_files` (163): builds 15 programs from a synthetic golden
job exercising every branch of `job_gcode_post` (arcs, rapids, plunges, tool changes with pause and
M6, dwell, home moves, inches, dialects, brackets) plus a laser program; compares byte for byte
against `tests/data/gcode/*.nc` (15 files: `brackets`, `dwell-s`, `grbl`, `laser-xtool-d1`,
`linux-cnc`, `m6-inch-wait`, `mach`, `marlin`, `masso`, `no-arcs`, `no-setup`, `only-drill`,
`pause-bed`, `plain`, `semicolon-numbered-ms`). `CARVEPATH_BLESS=1` rewrites them. **Port the 15
goldens as the P2.3 gate; the laser golden (`laser-xtool-d1.nc`) ported byte for byte in P8.1
(routing-solidcraft #54), except the one line that names the product.**

### tests/image.rs — 8 → P1.6 / X

| Test | Line | Tag | Port to |
|---|---|---|---|
| `png_images_decode_and_keep` | 28 | X | decoder use replaced by the workspace's image decoding |
| `shrinking_a_relief_keeps_thin_ridges` | 41 | M | P1.6 |
| `image_reliefs_map_white_to_the_top` | 51 | M | P1.6 |
| `photo_grooves_follow_darkness` | 66 | M | P1.6 |
| `kept_images_are_only_those_in_use` | 90 | X | metadata keep-cache |
| `big_blobs_are_split_and_rejoined` | 113 | X | store.rs |
| `legacy_images_move_to_the_new_key_in_one_step` | 129 | X | metadata migration |
| `names_whose_hashes_meet_keep_their_own_chunks` | 156 | X | store.rs |

### tests/job.rs — 14 → P2.1 / P3.x / X

| Test | Line | Tag | Port to |
|---|---|---|---|
| `job_round_trips_through_json_and_computes` | 10 | C/M | P2.1 + P3.1 |
| `partial_settings_fill_from_defaults` | 63 | C | P2.1 |
| `list_editing` | 78 | C | P2.1 |
| `deleting_a_drawing_deletes_its_toolpath` | 99 | X | not ported (no drawings) |
| `to_machine_needs_an_xy_plane` | 122 | M | P1 |
| `an_inlay_cutting_both_parts_puts_the_plug_beside_the_pocket` | 142 | M | P1.3 |
| `a_v_bit_toolpath_takes_its_bit_s_diameter_from_the_library` | 177 | C | P2.2 — ported in PR #11 (its assertions live in `use_library_tool_takes_the_libraries_shape`) |
| `inlay_plug_needs_a_clearing_tool_and_then_clears_its_background` | 195 | M | P1.2/P1.3 |
| `picked_profiles_pocket_only_those` | 257 | M | P1.2/P3.2 |
| `an_outside_profile_of_a_picked_square_runs_outside_it` | 303 | M | P1.2 |
| `a_sketch_plane_maps_to_the_world_and_knows_its_side` | 330 | M | P1 |
| `each_toolpath_keeps_its_time_until_it_goes` | 346 | C | P2.1/P3.3 |
| `a_toolpath_is_out_of_date_when_its_sketch_body_or_setup_changes` | 392 | X→P3.3 | the *rules* port (relevant edit → stale; unrelated → up to date); the mechanism is native fingerprints |
| `a_body_s_source_is_its_shape` | 461 | X→P3.3 | as above |

### tests/library.rs — 9 → P2.2 (5 ported in PR #11, 4 gate maths elsewhere)

Ported in PR #11: `starter_library_is_valid_and_round_trips` (5),
`tools_are_found_by_id_name_or_number` (16), `a_tool_shows_its_own_units` (91),
`the_starter_set_has_its_own_speeds_per_tool_and_material` (121),
`an_export_for_another_material_takes_its_feeds_and_speed` (139, its metadata-copy half as the
`ToolSnapshot` round-trip).
Not ported (they gate maths that lives elsewhere; their model-side halves are covered):
`exact_profiles` (35) and `a_tapered_ball_nose_steps_over_a_fraction_of_its_tip` (103) —
`profile_height`/`stepover_width` are solidcore's `Cutter`/P2.1; the tapered-valley heightmap
test (59) is P1.6's compensation maths; `cuts_deeper_than_the_tool_reaches_are_flagged` (75)
needs `check_tools`, which went to P2.3.
(`exact_profiles`/`stepover_width` also gate P1 tool-geometry maths.)

### tests/ops.rs — 47 → P1.2/P1.3/P1.4/P1.5 / P2.3

| Group | Tests (line) | Tag | Port to |
|---|---|---|---|
| Profile | `profile_outside_keeps_the_tool_radius_off_the_part` (32), `profile_climb_and_conventional_run_opposite_ways` (47), `profile_outside_of_a_plate_with_a_hole_cuts_into_the_hole` (60), `profile_tabs_hold_the_part` (73), `profile_shapes_too_short_for_their_tabs_get_as_many_as_fit_and_a_warning` (110), `profile_tabs_by_spacing_follow_each_shapes_size` (145), `profile_ramped_tabs_ride_over_without_stopping` (179), `profile_ramped_tabs_with_a_ramped_entry_and_a_final_pass` (222), `profile_tabs_keep_off_corners_when_asked` (268), `profile_tabs_stay_put_where_there_is_no_straight_stretch` (300), `profile_tabs_off_corners_on_a_big_sheet_part` (324), `profile_final_pass_leaves_a_skin_then_takes_it_off_at_full_depth` (346), `profile_final_pass_keeps_the_tabs_in_line` (363), `profile_final_pass_needs_a_side_and_less_than_the_radius` (401), `profile_ramps_in_at_the_angle` (410) | M | P1.2 |
| Pocket | `pocket_offset_clears_around_an_island` (479), `pocket_raster_clears_around_an_island` (484), `pocket_raster_at_an_angle_also_clears` (489), `pocket_final_pass_clears_short_of_the_walls_then_laps_them_at_full_depth` (504), `pocket_final_pass_must_be_less_than_the_radius` (530), `pocket_too_small_for_the_tool_is_an_error` (538) | M | P1.2 |
| Drilling | `drilling_pecks_every_circle_to_depth` (560), `drilling_filters_by_diameter_and_chip_breaks` (586), `drilling_dwell_is_written` (596) | M (dwell text W) | P1.4; the G4 line ported in P2.3 (`drilling_dwell_is_written`, tests/writer_oracles.rs) |
| Chamfer | `chamfer_depth_and_offsets` (606), `chamfer_inside_a_hole_goes_into_the_hole` (635) | M | P1.3 |
| Inlay | `inlay_female_and_mirrored_male` (654), `inlay_rejects_start_deeper_than_pocket` (680) | M | P1.3 |
| Job G-code | `job_groups_tools_and_starts_the_spindle` (689), `same_tool_at_another_speed_sets_the_new_speed` (714) | W | P2.3 — covered, not ported: their whole-program assertions (grouping, spindle starts, M0 counts, the M5/M30 ending, the only-tool filter, the speed set at safe Z) are byte for byte in the goldens, and `job_tools`' grouping is P2.1's `job_tools_group_consecutive_runs` on the definitions the port reads |
| Ticks and arcs | `ticks_point_the_way_the_tool_moves` (731), `points_along_a_circle_are_one_arc_turning_their_way` (775), `a_nearly_straight_arc_turns_the_way_its_points_go_round_the_centre` (790), `a_steady_ramp_around_a_circle_is_one_helical_arc` (810), `lines_coarse_polygons_and_uneven_depths_are_not_arcs` (821), `an_outside_profile_writes_its_corners_as_arcs` (839) | M (last one W-side output) | P1.5; the last ported in P2.3 (it counts the writer's G2/G3 lines — tests/writer_oracles.rs) |
| Pass order | `a_pocket_of_several_shapes_finishes_each_before_the_next` (899), `a_profile_of_several_shapes_finishes_each_before_the_next` (907), `a_raster_pocket_zigzags_and_laps_its_edge_without_lifting` (922), `an_offset_pocket_steps_out_loop_to_loop_at_depth_without_lifting` (933), `a_pocket_never_links_across_an_island` (951), `passes_are_joined_by_the_moves_between_them` (990) | M | P1.2 |
| Drawing | `a_dense_drawing_is_simplified_to_fit_a_sketch` (1042), `simplifying_keeps_every_point_within_the_tolerance` (1056), `a_small_drawing_is_the_path_point_for_point` (1074), `simplifying_keeps_the_rapid_moves` (1087), `a_drawing_that_cannot_fit_is_cut_short_and_says_so` (1105) | M / X | `simplify_indices` tests → P1.5; the budget/drawing tests (1042, 1105) are X — the native overlay decimates instead |

### tests/ops2.rs — 7 → P1.4 / P2.3

`quick_engrave_follows_lines_at_depth` (17, M, P1.4), `quick_engrave_fill_covers_the_shape` (30, M,
P1.4), `fluting_ramps_in_and_out` (70, M, P1.4), `prism_peaks_at_the_surface_by_default` (98, M,
P1.3), `internal_right_hand_thread_climbs_counter_clockwise` (150, M, P1.4),
`external_and_left_hand_threads` (176, M, P1.4), `thread_gcode_rises_one_pitch_per_turn` (202, W,
P2.3 — ported in tests/writer_oracles.rs).

### tests/paths.rs — 1 → P1.1

`curves_chain_into_open_and_closed_paths` (4, M).

### tests/relief.rs — 11 → P1.6 / X

| Test | Line | Tag | Port to |
|---|---|---|---|
| `contours_of_a_disc` | 44 | M | P1.6 |
| `compensation_matches_brute_force` | 59 | M | P1.6 |
| `roughing_stays_above_allowance_and_reaches_the_floor` | 73 | M | P1.6 |
| `roughing_clears_the_background` | 111 | M | P1.6 |
| `finishing_follows_the_surface` | 155 | M | P1.6 |
| `heightmap_from_samples_places_the_model` | 181 | M | P1.6 |
| `pick_replies_keep_the_named_body` | 205 | X | host pick replies |
| `meshes_are_sampled_from_above` | 218 | M | ~~P1.6~~ not ported: decision #2's outcome (2026-12-11) drops mesh sampling (exact `Body::fire_rays` instead) |
| `bodies_within_the_budget_are_read_as_meshes` | 264 | X | host read paths (mesh-vs-ray budgeting is X; the sampling maths is M) |
| `height_maps_survive_encoding` | 324 | X | metadata encoding (D2: not saved) |
| `a_bodys_sides_are_cut_down_to_the_floor_all_round` | 367 | M | P1.6 (v0.1.5's border fix) |

### tests/setup.rs — 14 → P2.1 / P2.3 / P1

`datum_points_and_bed_zero` (15, M), `warns_about_cutting_into_the_bed_and_off_the_material` (29,
C), `without_a_setup_the_program_is_unchanged_but_for_the_spindle_pause` (41, W),
`machine_setup_writes_home_units_tool_changes_and_spindle_wait` (52, W),
`a_tool_without_a_number_is_never_given_another_tool_s_number` (87, W),
`setup_is_found_in_a_large_reply_without_parsing_all_of_it` (106, X),
`side_two_is_mirrored_for_the_flip_and_zeroed_on_the_right_face` (122, M),
`older_setups_read_with_the_new_fields_defaulted` (156, C),
`plunge_gap_rapids_down_before_feeding_in` (164, M/W),
`the_spindle_start_pauses_waits_or_goes_on` (195, W),
`a_setup_saved_before_the_spindle_start_choice_keeps_its_wait` (230, C — legacy migration rule),
`the_model_placement_is_the_job_setups_with_older_designs_read_from_the_machine_setup` (243, C),
`the_post_s_dialect_defaults_to_grbl_and_marlin_has_no_m6` (265, W),
`g_code_units_follow_the_job_s_until_a_machine_setup_is_saved` (283, C).

P2.1 ported the M/C-tagged ones (under its names, where the test follows the port's shape). The
W-tagged ones are writer behaviour, covered by P2.3's goldens rather than ported whole:
`without_a_setup_the_program_is_unchanged_but_for_the_spindle_pause` (41) is the `no-setup`
golden, `machine_setup_writes_home_units_tool_changes_and_spindle_wait` (52) and
`plunge_gap_rapids_down_before_feeding_in` (164) are `m6-inch-wait` (home, inches, M6, spindle
wait, Z2 rapids), `a_tool_without_a_number_is_never_given_another_tool_s_number` (87) is the
V-carve's "not in the tool database" comment in every golden, and
`the_spindle_start_pauses_waits_or_goes_on` (195) is the pause/wait/none spread across the
goldens; `side_two_is_mirrored_...` (122) comes with P4.3's `flipped`.

### Inline unit tests — 11

- `src/estimate.rs` (4): `feeds_rapids_and_dwells`, `arcs_and_helices`,
  `comments_line_numbers_and_stops`, `durations_read_as_people_say_them` — M, P1.7.
- `src/laser.rs` (7) — P8: **ported in P8.1** (routing-solidcraft #54): 4 in `solidcore-toolpath`'s
  `laser.rs` tests, 3 in the writer's tests (`laser_gcode`), the router refusal at the command; see
  the §1 laser.rs section for the names.

### Test data

- `tests/data/ob_sketch.json` — the "Ob" lettering sketch (conic curves), the realistic V-carve/
  inlay subject. **Not portable as-is**: it is the plugin's sketch JSON; the native tests build the
  same lettering from document curves (or keep an equivalent fixture in the new format).
- `tests/data/gcode/` — the 15 goldens (see above). Portable byte for byte (P2.3 gate).

---

## 3. The exporter crate (`crates/exporter`, 595 lines)

The export planner (P2.4) and its tests; the WIT plumbing around it is X (the native export is a
command, `routing.export_gcode`, with file writing in `crates/io` per D3).

| Item | Line | Tag | Native home |
|---|---|---|---|
| `enum Split` + `split_of` | 206–222 | C | P2.4 (toolpath / tool / job) |
| `pub fn file_plan` | 232 | C/M | P2.4 (runs of ops → files; names, numbering, side prefixes, laser separation, " (2)" repeats) |
| `pub fn file_safe` | 368 | M | P2.4 (name sanitising; "1/4 in" → "1-4 in") |
| `pub fn zip` | 376 | W | P2.4/D3 — but SolidCraft's `crates/io` already has `safe_zip.rs`; **reuse, don't port** (plan §4.2) |
| `fn program` | 124 | W | P2.3/P2.4 (warnings as comments, laser branch) |
| `fn material_note` | 143 | P8/W | P8 — ported in P8.1 (`feature-routing`'s `export.rs`; tested by `a_laser_file_says_where_the_material_is`) |
| `fn require_job` | 151 | C | P2.4 validation (a job setup must exist and be sound) |
| `fn lasers_within` | 161 | P8 | P8 — ported in P8.1 (`feature-routing`'s `export.rs`; tested by `laser_cuts_must_stay_on_the_material`) |
| `fn stored_job` / `job_ops` / `side_ops` / `export_files` | 50–364 | X | plugin metadata reads and host recompute; native: document data + in-process recompute |
| WIT `impl formats_provider::Guest` + `export!` | 578–595 | X | plugin API |

Exporter tests (10, all in `src/lib.rs`): `export_needs_a_valid_job_setup` (C),
`a_laser_file_says_where_the_material_is` (P8), `laser_cuts_must_stay_on_the_material` (P8),
`names_are_safe_for_files` (P2.4), `a_file_for_each_toolpath_is_named_after_it` (P2.4),
`a_file_for_each_tool_is_named_after_its_toolpaths` (P2.4),
`one_file_for_the_job_and_a_set_per_side` (P2.4), `files_take_the_controller_s_extension` (P2.4),
`laser_and_router_never_share_a_file` (P8, **pulled forward to P2.4**: it tests pure `file_plan`
logic — the bool in, names out — and deferring it would ship the laser-splitting logic untested),
`zip_holds_the_files_as_stored` (P2.4 — or dropped if
`safe_zip.rs` replaces it). P2.4 ported all seven non-zip tests — the laser-separation one
included — plus a new `the_split_choice_parses`; `zip_holds_the_files_as_stored` was dropped with
the hand-written encoder (D3). P8.1 added the two laser exporter tests
(`a_laser_file_says_where_the_material_is`, `laser_cuts_must_stay_on_the_material`) with the
material note and the on-material check they exercise; all ten live in
`crates/feature-routing/src/export.rs`.

---

## 4. Form fields (the expanded manifest)

Sources: `packaging/plugin/plugin.json` (v0.4.1, 21 entries), `packaging/exporter/plugin.json`
(1 entry), `crates/plugin/src/form.rs`, `units_table.rs` (generated by `tools/forms_units.py`;
109 length/feed fields across the 14 toolpath forms), `lib.rs` (`update_fields`).

### 4.1 Shared `$defs` (inlined into the forms; per-entry overrides noted below)

| Field | Type | Default | Unit | Notes |
|---|---|---|---|---|
| `units` | string | `mm` | — | enum mm/in; "the Job Setup's, unless changed here" |
| `width` | number | 100 | form units | photo-v-carve only ("height follows the image") |
| `resolution` | number | 0 | form units | model sampling spacing (0: automatic) |
| `preview` | boolean | true | — | "Draw the toolpath" — **X: the plugin's 3D-sketch preview checkbox; native is live preview (P5.3)** |
| `name` | string | "" | — | toolpath and file name; existing name replaces |
| `profiles` | array | required, minItems 1 | — | selection: profile (+ sketch_curve for engrave/flute) |
| `tool` | string | hook-set | — | T1..T99 or `none` — **X: the fixed list is the plugin's; native lists the database with names/sizes/data** |
| `stepover` | number | 0.4 | — | fraction of tool diameter (not unit-scaled) |
| `stepdown` | number | 0 | form units | 0: full depth |
| `floor_ridge` | number | 0.1 | form units | |
| `ramp_angle_deg` | number | 3 | degrees | 0: plunge (not unit-scaled) |
| `bit_angle_deg` | number | 60 | degrees | |
| `feed` | number | 1000 | per min | |
| `plunge_feed` | number | 300 | per min | |
| `rpm` | number | 18000 | rpm | |
| `depth` | number | 6 | form units | |
| `direction` | string | `climb` | — | climb/conventional |
| `allowance` | number | 0 | form units | |
| `final_pass` | number | 0 (min 0) | form units | |
| `tool_diameter` | number | 3.175 | form units | |
| `pass_depth` | number | 3 | form units | |
| `min_diameter`/`max_diameter` | number | 0 / 0 | form units | 0: no limit |
| `tip_diameter` | number | 0 | form units | |
| `tool_type` | string | `ball_nose` | — | enum varies per entry |
| `body` | array | maxItems 1 | — | selection: body |
| `image` | string | "" | — | PNG/JPEG from the approved folder — **X: folder grants; native reads through I/O** |
| `image_width`/`image_depth` | number | 100 / 3 | form units | |
| `image_x`/`image_y` | number | 0 / 0 | form units | |
| `image_invert` | boolean | false | — | |
| `scale`/`z_scale` | number | 1 / 1 | — | |
| `top_offset` | number | 0 | form units | |

### 4.2 Setup forms

**job-setup** (effect edit): `job_type` single_sided/double_sided; `units` mm/in; `width` "300",
`height` "200", `thickness` "18" (free-text lengths: fractions "3/4", "1 1/2", explicit units
"19 mm" win); `material` "" (database's materials); `z_zero` surface/bed; `zero_same_side` false
(visible: double_sided); `xy_datum` lower_left/lower_right/upper_left/upper_right/center;
`use_offset` false; `datum_offset_x/y` "0" (visible: use_offset); `flip` end_over_end/side_over_side
(visible: double_sided); `material_x/y` "0"; `model_position` gap_above/gap_below; `model_gap` "0";
`resolution` standard(600)/high(960)/very_high(1500); `preview` true (overridden: draws the
material — X).

**material-setup** (also "machine-setup"): `units` locked to the job's (hidden); `safe_z` 5,
`plunge_gap` 2 (default `safe_z.min(2)`), `home_x/y` 0, `home_z` 20, `return_home` true; `post`
grbl/mach/masso/linux_cnc/marlin (hint per controller; marlin: M6 refused, `tool_change` reduced to
pause); `output_units` mm(G21)/inch(G20); `tool_change` pause/m6; `spindle_start` pause/wait/none;
`spindle_delay_s` 0 (visible: wait; hint shows the controller's spelling — Masso ms); laser:
`laser_s_max` 1000, `laser_power_mode` m4/m3, `laser_enable_steppers` true, `laser_air_assist`
false, `laser_return_home` true (P8).

### 4.3 Toolpath forms (14)

Common to all: `units` (hidden, locked to the job's), `name` (shows the future name — "Profile 2",
not the old name), `tool` (database-driven choices; the picked tool's sizes/speeds/feeds fill the
defaults; `none` = the form's own settings), `preview` (X). Unit-scaled defaults convert to inches
for display (lengths 4 dp, feeds 1 dp; zero defaults skipped — they are unit-independent).

| Entry | Fields beyond the common set (default; unit) |
|---|---|
| **profile** | `profiles` required; `depth` 6; `side` outside/inside/on; `direction` climb; `allowance` 0; `final_pass` 0 (visible: side≠on); `ramp_angle_deg` 3; tabs: `tab_placement` count/spacing, `tabs` 0 (visible: count), `tab_spacing` 150 (visible: spacing, must be >0), `tab_length` 6, `tab_thickness` 1.5, `tab_shape` flat/ramped, `tab_avoid_corners` true (code default for old forms: false); `tool_diameter` 3.175; `pass_depth` **1.5**; feeds 1000/300; `rpm` 18000 |
| **pocket** | `depth` **3**; `style` offset/raster; `raster_angle_deg` 0; `allowance` 0; `final_pass` 0; `ramp_angle_deg` 3; `tool_diameter` 3.175; `pass_depth` **1.5**; `stepover` 0.4; feeds 1000/300 |
| **drilling** (title "Circles") | `depth` 6; `peck` 2 (0: one go); `full_retract` true (off: 0.5 chip break); `dwell_s` 0; `min/max_diameter` 0; `tool_diameter` **3**; `feed` **300**; `plunge_feed` 300 |
| **chamfer** | `width` **1** (chamfer width across the top); `side` outside/inside; `direction` climb; `bit_angle_deg` **90**; `tip_diameter` 0; `pass_depth` 3; feeds 1000/300 |
| **v-carve** | `profiles` required; `max_depth` 3; `flat_tool_diameter` 0; `stepover` 0.4; `stepdown` 0; `floor_ridge` 0.1; `ramp_angle_deg` 3; `bit_angle_deg` 60; feeds 1000/300 |
| **v-carve-inlay** | `part` both/female/male; `pocket_depth` 5; `start_depth` 2.5; `male_depth` 5; `margin` 5; `flat_tool_diameter` 3 (required for the plug); `stepover` 0.4; `stepdown` 0; `floor_ridge` 0.1; `ramp_angle_deg` 3; `bit_angle_deg` 60; feeds 1000/300 |
| **quick-engrave** (title "Shapes and lines") | `profiles` accept profile + sketch_curve; `depth` **0.3**; `fill` none/offset/raster; `fill_stepover` 0.5; `raster_angle_deg` 0; `tool_type` **v_bit**/end_mill; `tool_diameter` **1**; `bit_angle_deg` **30**; `tip_diameter` **0.2**; feeds 1000/300 |
| **fluting** (title "Lines") | `profiles` sketch_curve only; `depth` **3**; `ramp` both/start/end/full; `ramp_length` 0 (0: whole line or half per end); `smooth` true; `tool_type` ball_nose/v_bit/end_mill; `tool_diameter` **6.35**; `bit_angle_deg` **90**; `pass_depth` 3; feeds 1000/300 |
| **prism** | `height` 0 (0: peaks at the surface); `direction` climb; `bit_angle_deg` **90**; `tip_diameter` 0; `pass_depth` 3; feeds 1000/300 |
| **thread-milling** (title "Circles") | `kind` internal/external; `hand` right/left; `pitch` 1; `length` 8; `major_diameter` 0 (0: the circle's); `thread_depth` 0 (0: 0.6134×pitch ISO); `radial_passes` 2 (min 1); `min/max_diameter` 0; `tool_diameter` **4**; `feed` **300**; `plunge_feed` **200** |
| **3d-roughing** | `body` maxItems 1; `image` "" + `image_width` 100, `image_depth` 3, `image_x/y` 0, `image_invert` false; `allowance` **0.3**; `ramp_angle_deg` 3; `scale` 1; `z_scale` 1; `top_offset` 0; `resolution` 0; `tool_type` **end_mill**/ball_nose/bull_nose/tapered_ball_nose; `tool_diameter` **6.35**; `pass_depth` **2**; `stepover` 0.4; feeds 1000/300 |
| **3d-finishing** | as roughing minus `pass_depth`/`ramp_angle_deg`; `direction` **x/y/xy** default x; `allowance` **0**; `tolerance` 0.005 (point merge); `tool_type` ball_nose default; `tool_diameter` 3.175; `stepover` **0.1** (raster spacing) |
| **photo-v-carve** | `image` "" (validated); `width` 100; `image_x/y` 0; `image_invert` false; `line_spacing` 1; `max_depth` 0 (0: grooves just meet); `min_depth` 0 (0: no cut); `direction` **x/y**; `lift_length` 2; `bit_angle_deg` 60; `feed` **1500**; `plunge_feed` **500** |
| **laser-profile** (P8) | `side` outside/inside/on; `allowance` 0; `pass_order` each_pass/each_shape; bridges: `bridge_placement` count/spacing, `bridges` 0, `bridge_spacing` 100 (>0 when spacing), `bridge_length` 0.5, `bridge_avoid_corners` true; `tool_diameter` **0.1** ("Kerf"); `power` 100 (0<p≤100, %); `feed` **300** ("Speed"); `passes` 2 (1..100); `air_assist` true |

### 4.4 Library, panels and fieldless entries

- **tool-library** (LOAD_FORM): `action` open/new/import; `folder` (format directory,
  `x-solidcraft-grant: read` — **X: grants; native libraries are app data, P4.2**); `name` ""
  (hook: design's database, else last used, else default).
- **tool-settings** (EDIT_FORM): `name`, `type` (End mill, Ball nose, Bull nose, Tapered ball nose,
  V-bit, Drill, Thread mill, Laser), `units`, `group`, `number` 0, `notes`; geometry: `diameter`
  (free text), `angle` 90 (V-bit, tapered ball), `tip_diameter` (V-bit), `tip_radius` (tapered
  ball), `corner_radius` (bull nose), `flutes` 2, `flute_length` (0: unknown); cutting data:
  `feed` 1000, `pass_depth`, `stepover` 0.4, `rpm` 18000, `plunge_feed` 300, laser: `power` 100,
  `passes` 1, `air_assist` false. Hook: live **chip load** hint = feed/(rpm×flutes), recomputed as
  they change; unit switch re-renders every size still showing the tool's value.
- **toolpaths**: panel entry, no fields. **toolpaths-manage**: `action` list/remove/move/clear,
  `name`, `position` 1, `summary` false. **Fieldless**: toolpath-edit/up/down/delete/redraw/
  redraw-changed, tool-database, tool-new/copy/delete/edit — native homes are the Toolpaths panel
  and `routing.toolpath.*` commands (plan §5.2); `redraw` exists because the plugin must remake
  from kept forms (**X**).

### 4.5 Exporter form (`packaging/exporter/plugin.json`, entry `gcode`)

`files` toolpath/tool/job (default toolpath); `name` "" (visible: job); `numbered` true (visible:
toolpath/tool); `laser_tmp` false (P8: xTool D1 Pro offline naming); `toolpaths` "" (comma-separated
names; empty: all). Native home: `routing.export_gcode` + the Export G-code dialog (P7.1).

### 4.6 Units handling (port as data, not plumbing)

- Only mm and in; internal is always mm and mm/min; form inches ×25.4 once at apply
  (`form::to_mm`, driven by `units_table::FIELDS` — 109 rows). Not scaled: counts, fractions
  (stepover), degrees, rpm, scale, dwell seconds, power %, passes.
- `form::in_units` rescales a kept definition into the job's current units (4 dp inches, 3 dp mm).
- `form::length_mm` parses free text: decimals, fractions ("3/4", "1 1/2"), explicit units win.
- `form::length_text` renders: mm ≤4 decimals; inches as decimal unless a whole 64th → fraction
  ("3/4 in", "1 1/2 in"). **The plan's §5.4 "fractions" requirement is this behaviour.**
- Display rounding of defaults in inches: lengths 4 dp, feeds 1 dp.

### 4.7 Dynamic behaviour worth keeping (as native behaviour, not hooks)

- Job Setup lengths re-render in the units picked in the form; typed values stay.
- Machine Setup: units locked to the job's; gaps/home converted into the job's units; dialect hint
  per controller; marlin loses M6; spindle wait hint spells the controller's dwell.
- Toolpath forms: tool list = numbered library tools of a usable kind + "none"; the picked tool
  fills diameter/angle/tip/flutes/feeds/rpm/pass_depth/stepover defaults; `name` shows the next
  free "Label N".
- Tool editor: chip-load hint live from feed/(rpm×flutes); laser type swaps the hints and hides
  the router fields.
- Visibility rules (native equivalents: collapsible sections and contextual fields, P5.3):
  double-sided fields, datum offset, tabs count-vs-spacing, bridges count-vs-spacing, tool-type-
  dependent geometry and cutting fields, spindle delay.

---

## 5. Completeness check

- **Tests**: §2 lists 17 + 1 + 8 + 14 + 9 + 47 + 7 + 1 + 11 + 14 = 129 integration tests and 4 + 7
  = 11 inline — **140**, matching `cargo test -p carvepath-engine -- --list` exactly (per-binary
  counts: unittests 11, engine 17, gcode_golden 1, image 8, job 14, library 9, ops 47, ops2 7,
  paths 1, relief 11, setup 14).
- **Public API**: §1 lists every `pub` item of the 11 engine files (grep-verified line numbers)
  plus the exporter's portables in §3. `pub(crate)` items called out where the port needs them.
- **Manifest**: §4 covers all 21 main-manifest entries and the exporter's, with defaults and
  units, against the expanded manifest (the `$defs` inlining is mechanical; `tools/manifest.py`
  reproduces it).
- Tag totals (rows tagged across §1–§3, counted from this file): **M 129, C 81, W 11, X 40**
  (17 rows also carry P8; several X items carry a native replacement note — the plugin's
  metadata/storage/fingerprint machinery is one coherent workaround family, replaced wholesale by
  P3.x and D2).
