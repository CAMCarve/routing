# Routing: implementation plan

Status: **draft for the implementing agent**, written 10 Dec 2026. The premise is that SolidCraft's
owner says yes to issue tangency-labs/solidcraft#30411 ("an optional Routing specialty tab for
hobby CNC router CAM"). Until then nothing is sent upstream (see `AGENTS.md`, section 1). The
repositories have been public since 2026-12-18.

## 0. Repositories and workspace

| Repository | Visibility | Holds | Branches |
|---|---|---|---|
| [CAMCarve/routing](https://github.com/CAMCarve/routing) | public | This plan, `AGENTS.md`, status, decisions, scripts; issues (bugs, features, reviews) | `main` (commit directly) |
| [CAMCarve/routing-solidcraft](https://github.com/CAMCarve/routing-solidcraft) | public, **not** a GitHub fork | The code: a mirror of tangency-labs/solidcraft | `main` = SolidCraft's `main`, untouched; `routing` = integration branch; `wp/<id>-<name>` = one per work package, PR into `routing` |

- GitHub Actions are **disabled** on `CAMCarve/routing-solidcraft`; our builds run from this
  repository's Actions or locally (`AGENTS.md`, section 5).
- Local layout: `~/projects/routing/` is this repository; `~/projects/routing/solidcraft/` is the
  code checkout (git-ignored here). `scripts/setup.sh` creates and configures it;
  `scripts/sync-upstream.sh` mirrors SolidCraft's `main` and merges it into `routing`.
- Remotes in `solidcraft/`: `origin` = `CAMCarve/routing-solidcraft`; `upstream` =
  `tangency-labs/solidcraft`, **fetch only** (its push URL is deliberately invalid).
- Commit identity in both: `CAMCarve <camcarve@users.noreply.github.com>`.
- After the go-ahead (phase 11) the owner creates a public CAMCarve fork of SolidCraft for the
  upstream PRs; until then nothing is pushed anywhere else.

## 1. Goal

Rebuild Carvepath, today a SolidCraft plugin plus an exporter plugin, as a **Routing** specialty
tab inside SolidCraft, at the level of Sheet Metal and Weldments:

- Native commands (`routing.*`), each with schemas, callable from the ribbon, scripts, MCP and
  other plugins.
- Native dialogs with live preview and picking in the 3D view, built from the UI kit.
- Toolpaths as design data: a Toolpaths folder in the browser, drawn as an overlay in the 3D view,
  stale when what they were made from changes, regenerated in the background.
- Native Toolpaths and Tool Database panels.
- A built-in G-code export.

The cutting results must match Carvepath's, which have been tested on a real machine. The design
must pass SolidCraft's review rules, so that it can later be sent upstream as a series of PRs.

### Out of scope for this plan

- The laser sender app (`apps/laser`, `crates/sender` in Carvepath): it stays a separate program.
  Laser toolpaths (`laser-profile`) are phase 8, behind a decision.
- Rotary jobs, simulation of material removal, and nesting: later plans.
- Changing the existing projects. They keep working, unchanged, until the owner retires them.

## 2. What exists today (the sources)

All read-only (see `AGENTS.md`, section 2).

| Source | What to take from it |
|---|---|
| `~/projects/carvepath/crates/engine` (about 7,900 lines) | The toolpath maths and the job model. `ops.rs`: profile, pocket, drill, chamfer, V-carve operations, inlay, quick engrave, fluting, prism, thread milling, ramps, tabs, arc fitting, the G-code writer (`job_gcode_post`, `Out`, `Syntax`). `lib.rs`: medial-axis V-carve from a constrained Delaunay triangulation. `clearing.rs`: pocket clearing. `relief.rs`: heightmaps and 3D roughing and finishing. `image.rs`: photo V-carve and image reliefs. `setup.rs`: Job and Machine Setup, posts, controller dialects, double-sided placement, warnings. `job.rs`: toolpath definitions, cutting order, sources fingerprints. `library.rs`: the tool database format and the researched starter set. `estimate.rs`: cut-time estimates. `laser.rs`. Dependencies: `cavalier_contours`, `spade`, `png`, `jpeg-decoder`, `miniz_oxide`. |
| `~/projects/carvepath/crates/engine/tests` | Unit tests, and `gcode_golden.rs` with 15 golden programs in `tests/data/gcode/`. These are the parity oracle. |
| `~/projects/carvepath/crates/plugin` | What each form asks for, its defaults, units and hints (`form.rs`, `units_table.rs`); the forms' dynamic behaviour (`lib.rs`, `update_fields`); the panels (`toolpaths_panel.rs`, `tooldb.rs`). Read for behaviour; don't port the plugin plumbing. |
| `~/projects/carvepath/packaging/plugin/plugin.json` | Every form's fields, defaults and descriptions (`python3 tools/manifest.py` there expands the `$ref`s). |
| `~/projects/carvepath/crates/exporter` | Export planning: a file per toolpath, per run of a tool, or one for the job; names after toolpaths; zip (`file_plan`). |
| `~/projects/carvepath/README.md`, `CHANGELOG.md` | User-facing behaviour and its history. |
| `~/projects/carvepath-addon`, `~/projects/easymdfdoor`, `~/projects/easyhinge` | How add-ons drive Carvepath today, and what they need from a native API (section 9). |
| `~/projects/tooldb` | The standalone tool database manager; shares the file format (`src/db.rs`). |

The Carvepath forms, the ribbon commands and the panels:

| Carvepath entry | Kind | Native home (section 5) |
|---|---|---|
| `job-setup`, `material-setup` | Setup forms | `routing.job_setup`, `routing.machine_setup` |
| `profile`, `pocket`, `drilling`, `chamfer`, `quick-engrave`, `fluting`, `prism`, `thread-milling` | 2D toolpaths | `routing.toolpath.<kind>` |
| `v-carve`, `v-carve-inlay`, `photo-v-carve` | V-carve toolpaths | `routing.toolpath.<kind>` |
| `3d-roughing`, `3d-finishing` | 3D toolpaths | `routing.toolpath.<kind>` |
| `laser-profile` | Laser (experimental) | Phase 8, if decided |
| `toolpaths`, `toolpath-edit/up/down/delete/redraw/redraw-changed`, `toolpaths-manage` | Toolpaths panel and its actions | Toolpaths panel; `routing.toolpath.edit/move/delete/regenerate/list` |
| `tool-library`, `tool-database`, `tool-new/copy/delete/edit/settings` | Tool Database | Tool Database panel; `routing.tool.*`, `routing.library.*` |
| Exporter `carvepath-exporter.gcode` | File › Export | `routing.export_gcode`, plus a File › Export format |

## 3. The plugin impediments, and how the native design removes each

Every row must be true of the finished tab. The reviewer checks them in phase 10.

| Plugin impediment | Native behaviour required |
|---|---|
| Toolpaths can't be drawn in the 3D view, so they are 3D sketches with a drawing budget | Toolpaths draw as a viewport overlay (cuts, plunges, rapids, direction), never as sketches, and never cost design features |
| Dropdowns can't list the design's names (fixed T1–T99) | Tool pickers list the tool database with names, sizes and cutting data; export lists the design's toolpaths |
| Panel buttons can't be greyed out | Every command has an `enabled` rule; buttons grey out with a tooltip saying why |
| Panels open at 320 px and don't fit their content | Panels use the shared panel runtime and report their content size |
| Panels refresh only when the plugin runs | Panels read the document on every frame; status follows every edit |
| No row highlight, no choosing a panel's open tab | Native selection: picking a toolpath row selects it, highlights its overlay, and the reverse |
| Form sections always start open | Dialog sections start folded or open as each dialog chooses, and remember the user's choice |
| Every command opens a dialog | Commands with no settings act at once |
| Preview checkbox in every dialog | Live preview of the toolpath while the dialog is open, computed in the background |
| Hidden fields, user-storage snapshots, hooks that can't write | Dialog state is plain Rust state |
| A renamed toolpath becomes a copy | Toolpaths have stable ids; the name is a property |
| Manifest size limit, `$defs` | Gone: no manifest |
| Exporter must be a separate plugin | One built-in export |
| Folder grants, re-approval after updates | Tool libraries are app data; no grants |
| Add-ons need Carvepath's hash and folder, nested runs reach no folder | Add-ons call `routing.*` commands by id like any host command |
| Out-of-date check only when a panel refreshes | Each toolpath's inputs are fingerprinted; a design edit marks it stale at once |
| Toolpaths are one metadata blob | Toolpaths are typed document data with their own format version |

## 4. SolidCraft rules that shape the design

From `solidcraft/AGENTS.md` and its skills. Each is a hard rule there.

1. **Geometry maths lives in `solidcore/`.** "All geometry maths is solidcore's, from every
   SolidCraft crate … A `crates/feature-*` crate keeps choices" (`solidcraft-layers`;
   `solidcore/docs/layers.md`, owner's ruling of 2026-12-07). Toolpath generation from 2D loops,
   medial axes, offsets, clearing patterns, arc fitting, ramps on loops, tab placement along a
   path, heightmap sampling, scallop and stepover geometry, and cut-time integration are all maths
   on coordinates. They go in solidcore: plain maths on loops and polylines in an open maths crate,
   work on bodies through the kernel. **This needs a decision with SolidCraft's maintainers**
   (decision D1, section 11) before the maths moves; until then, the plan assumes a new open maths
   crate `solidcore/crates/solidcore-toolpath`.
2. **One implementation of one job.** SolidCraft already depends on `cavalier_contours` (2D offsets
   and booleans) and `spade` (triangulation). Use those through whatever wrapper SolidCraft uses;
   don't add parallel copies. Look for existing image decoding (the workspace has `image` and `png`)
   before porting Carvepath's decoder use.
3. **Everything is a command with schemas** (`solidcraft-commands`): contracts in
   `crates/engine/src/schema/`, labels `cmd.<id>` and help `help.<id>` in pending locale files,
   ribbon commands in `DOCUMENTED` (`crates/ui-egui/src/command_help.rs`).
4. **Command families can live in their own crate**: `crates/engine-cam` is the model. It is
   registered in `crates/engine-app/src/lib.rs` (`install`), its key is listed in `FAMILY_KEYS`
   (`crates/engine/src/cmd/mod.rs`), and `xtask/src/layers.rs` places it at layer 4. Note:
   `engine-cam` is the *lift cam* feature, unrelated to CAM; the `cam` key is taken.
5. **Command ids**: `route.*` is taken by cable and hose routes. Use **`routing.*`**.
6. **UI kit only, theme tokens only, one container** (`solidcraft-ui`); `cargo xtask ui-containers`.
7. **Design-format changes**: one file per change in `crates/doc/src/format/pending/`.
8. **Never crash; hostile input** (`solidcraft-crash-safety`; `hostile_params_never_panic`).
9. **Builds for wasm** (`cargo xtask wasm`): nothing may assume a filesystem in the core path.
   Tool libraries and exports go through SolidCraft's I/O layer.
10. **Clean room**: no other product's names, wording, labels, layouts or file templates.
    Carvepath's UI text was written in Vectric's style; rewrite labels in SolidCraft's own voice
    (`solidcraft-ui-text`). Reading Vectric's `.vtdb` tool files is decision D5.
11. **Specialty tabs**: `SPECIALTY_TABS` in `crates/ui-egui/src/workspace.rs` (Sheet Metal and
    Weldments today), with ribbon `Section` entries, `tab_style`, `tab_icon`, contextual selection
    in `sync_context`, and tests in the same file. New modes and title-bar items are forbidden
    without the owner's yes; the go-ahead on #30411 is that yes for this tab only.

## 5. Target architecture

```
solidcore/crates/solidcore-toolpath   (new, open maths; D1)  loops/polylines in, paths out
crates/feature-routing                (new)  choices: job, setups, machines, tools, operation
                                             parameters, posts and dialects as data, cutting order
crates/engine-routing                 (new, L4)  the `routing` command family: run, validate,
                                             call solidcore-toolpath, write document data
crates/engine/src/schema/routing.rs   (new)  contracts and reply types
crates/doc/src/routing.rs             (new)  document data: RoutingJob, Toolpath, ToolSnapshot
crates/doc/src/format/pending/routing-*.rs   one per format change
crates/io/src/gcode.rs                (new, if D3 says io)  writing programs and zips
crates/ui-egui/src/routing/           (new)  dialogs, panels, overlay, browser folder
assets/locales/pending/routing-*.json, attribution/pending/routing-*.md, icons
skills/solidcraft-routing/SKILL.md    (new)  how agents drive Routing over MCP
```

### 5.1 Document data

`Document` gains `routing: Option<RoutingJob>` (beside `welds`). Sketch:

```rust
pub struct RoutingJob {
    pub setup: JobSetup,          // material size, thickness, units, XY datum, Z zero, sides
    pub machine: MachineSetup,    // safe and home heights, controller dialect, spindle, rapids
    pub material: Option<String>, // the job's material, picking each tool's cutting data
    pub tools: ToolSnapshot,      // the tools this design uses, copied from a library
    pub toolpaths: Vec<Toolpath>, // in cutting order
}
pub struct Toolpath {
    pub id: ToolpathId,           // stable; the name can change
    pub name: String,
    pub kind: ToolpathKind,       // Profile(ProfileParams), Pocket(..), VCarve(..), ...
    pub sources: Vec<SourceRef>,  // what it cuts, by persistent reference (below)
    pub tool: ToolRef,            // a tool in `tools`, or an explicit bit for "no library tool"
    pub side: Side,               // for double-sided jobs
    pub enabled: bool,            // left out of export while off
    pub inputs: Option<Digest>,   // fingerprint of everything it was last computed from
}
```

- **Computed paths are a derived cache**, not saved by default (decision D2). They are recomputed
  in the background when a design opens or a toolpath goes stale. A design saves definitions only.
- **Sources follow the design** by persistent reference, the way welds follow their picks by name
  (`crates/doc/src/weld_follow.rs`, `weld_build.rs`): a sketch profile or curve, a body, or an
  image. A source that can't be found makes its toolpath "needs attention", never silently
  retargeted. Look at how sheet metal and welds name their picks, and at RFC 0020's `GeoRef` for the
  outcomes (exact, missing) before choosing; record the choice in D2.
- **Units**: the document stores millimetres. Inches are a display choice of the Job Setup, as in
  Carvepath.

### 5.2 Commands (`routing.*`)

| Id | Does | Group |
|---|---|---|
| `routing.job_setup`, `routing.machine_setup` | Set the job and machine settings (any subset) | none |
| `routing.toolpath.<kind>` | Create or update a toolpath of that kind (`id` to update) | none |
| `routing.toolpath.edit`, `.rename`, `.move`, `.delete`, `.enable` | Change toolpaths | none |
| `routing.toolpath.regenerate` | Recompute one, the stale ones, or all | none |
| `routing.list` | The job: setup, tools, toolpaths with status, time and warnings (read) | none |
| `routing.toolpath.paths` | A toolpath's computed moves, for scripts and tests (read) | none |
| `routing.tool.add`, `.edit`, `.copy`, `.delete` | Change the design's tools | none |
| `routing.library.open`, `.save`, `.new`, `.import`, `.list` | Tool libraries in app data | `file` for import |
| `routing.export_gcode` | Write programs: per toolpath, per tool run, or whole job; folder or zip | `file` |
| `routing.import_carvepath` | Convert a design's Carvepath plugin data (section 10) | none |

- Every command validates first and fails without changing the design. Changing commands are
  undoable, one step each.
- Read commands return everything an agent needs to check a toolpath without looking: depths,
  extents, pass counts, tool, feeds, time, warnings.
- No command opens a dialog. The ribbon starts the dialog (`ui.start`), which runs the command.
- Plugins may call every command in a group they hold; the design commands need none (section 9).

### 5.3 Ribbon: the ROUTING tab

Entry in `SPECIALTY_TABS` with its own icon and accent. Sections (labels to be written in
SolidCraft's voice; the owner approves them in phase 5):

| Section | Commands |
|---|---|
| SETUP | Job Setup, Machine Setup, Tool Database |
| 2D | Profile, Pocket, Drill, Chamfer, Engrave, Fluting, Thread Mill, Prism |
| V-CARVE | V-Carve, Inlay, Photo V-Carve |
| 3D | Roughing, Finishing |
| TOOLPATHS | Toolpaths panel, Regenerate stale |
| OUTPUT | Export G-code |
| SKETCH, CONFIGURE | As on Sheet Metal and Weldments |

### 5.4 Dialogs

One dialog per toolpath kind, in `crates/ui-egui/src/routing/dialogs_*.rs`, modelled on the
Frame Member and Sheet Metal dialogs (`dialogs_frame.rs`, `dialogs_sheet.rs`): picks in the 3D
view, a live preview of the toolpath drawn as the overlay while values change (background job,
cancelled on each change), collapsible sections whose open state is remembered per dialog, a tool
picker listing the design's tools that suit the operation (with size and cutting data), fields in
the job's units with fractions ("3/4", "1 1/2 in"), and warnings shown under the fields they
concern. OK runs `routing.toolpath.<kind>`; editing a toolpath opens its dialog filled in.

### 5.5 Overlay, browser and panels

- **Overlay**: each toolpath's moves drawn in the viewport, from the cached result: cuts in the
  toolpath's colour, plunges and rapids distinct, direction ticks, the selected toolpath
  highlighted. Hidden for disabled toolpaths, and per toolpath from the browser eye. Uses the
  viewport's overlay path (study how dialog previews draw centrelines in `dialogs_frame.rs` and the
  viewport overlay tests), never sketch features. Large paths are decimated for display only; the
  export uses the full result.
- **Browser**: a Toolpaths folder listing toolpaths in cutting order, with status (up to date,
  stale, needs attention, failed, computing) as a word plus an icon, never colour alone.
- **Toolpaths panel** (panel runtime, `docs/panel-foundation.md`): order (drag or Move up and
  down), name, tool, time, status; buttons Edit, Duplicate, Delete, Regenerate, Export, each
  greyed with a reason when it can't act; a total row.
- **Tool Database panel**: the library and the design's tools; groups; find; New, Copy, Edit,
  Delete; the job's material and machine. Editing a tool opens a native dialog.

### 5.6 Export

`routing.export_gcode` and a File › Export format. Behaviour as Carvepath's exporter (file per
toolpath by default, per tool run, or one file; names after toolpaths; numbering in cutting order;
folder or zip), the writer ported byte for byte (section 7, goldens). The program header carries
the estimated time and the job's warnings as comments, as Carvepath's does.

### 5.7 Background work and staleness

Toolpath computation can take seconds (3D finishing, photo V-carve). It runs as a background job
(`solidcraft-performance`; find how jobs and previews run today), one per toolpath, on a snapshot of
its inputs. A finished result is adopted only if the inputs' fingerprint still matches; otherwise
the toolpath stays stale and is queued again. Undo restores earlier results by fingerprint without
recomputing. The window thread never computes a toolpath.

## 6. Phases and work packages

Each work package (WP) is one PR into `routing` (see `AGENTS.md`, section 5). Packages within a
phase can run in parallel where they don't touch the same files. "Accept" lists what the reviewer
checks, beyond `cargo xtask ci` passing.

### Phase 0: groundwork (no product code)

- **P0.1 Build and run.** `scripts/setup.sh`; build SolidCraft from `routing`; run
  `cargo xtask ci` once and record its time and any failures that exist on upstream `main` already
  (so they aren't blamed on us). Accept: `docs/STATUS.md` has the baseline.
- **P0.2 Code map.** `docs/CODE_MAP.md` in this repo: for every hook point in section 5, the file
  and function in today's SolidCraft, verified by reading the code (specialty tab, family crate
  registration, schemas, document fields, format files, viewport overlay, panel runtime, browser
  folders, background jobs, export formats, app-data storage, persistent references, plugin
  command groups). Accept: every row names a real symbol; nothing guessed.
- **P0.3 Carvepath inventory.** `docs/CARVEPATH_INVENTORY.md`: every public function and test of
  Carvepath's engine, tagged *maths* (goes to solidcore), *choice* (feature-routing), *writer*
  (G-code output), or *plugin workaround* (not ported); every form field with its default and unit.
  Accept: complete against `cargo test -p carvepath-engine -- --list` and the expanded manifest.
- **P0.4 Decisions.** D1–D6 (section 11) were decided on 2026-12-10 as recommended
  (`docs/DECISIONS.md`). Check them against the code map (P0.2); if the code shows one won't work,
  raise a `question` issue with the evidence before building on it.

### Phase 1: toolpath maths in solidcore

- **P1.1 Crate and 2D primitives.** `solidcore-toolpath` (or D1's home): loops and polylines in
  `cad-values` types, offsetting via the existing offset implementation, tolerances; ramps on open
  and closed loops; pass depths. Port Carvepath's tests for these. The crate is registered on both
  sides of the seam: a layer in `solidcore/layers.toml` (solidcore's own check), and a place in
  `NEUTRAL_CRATES` or the public-crates list in `xtask/` (SolidCraft's), consistent with the
  open-maths layer in `solidcore/docs/layers.md`.
- **P1.2 Profile and pocket paths.** Inside, outside, on; climb and conventional; final pass;
  tabs (count or spacing, flat or ramped, avoiding corners and curves); pocket clearing (offset and
  raster), staying down between rows, islands.
- **P1.3 V-carve geometry.** Medial axis from the triangulation, depth from width and angle, flat
  clearing; inlay pocket and plug geometry; prism; chamfer.
- **P1.4 Drilling, fluting, engraving, thread milling.** Peck and dwell positions; fluting ramps
  and tapers; engrave and fill; helical thread paths.
- **P1.5 Arc fitting and simplification.** `fit_arc` (G2/G3 direction from the turning sense, not
  three points; Carvepath v0.1.4's fix), helical arcs, simplification, direction ticks.
- **P1.6 Heightmaps and 3D.** Heightmap from a body and from an image; roughing levels;
  finishing rasters; border past the body (v0.1.5's fix); photo V-carve line depths. How a body is
  sampled (exact kernel queries, or the display mesh) is an open question: SolidCraft's rule is
  exact geometry for depths and meshes only for display, export and previews
  (`cargo xtask mesh-decisions`). Don't sample a mesh until it is decided in `docs/DECISIONS.md`.
- **P1.7 Time estimates.** Integration of feeds, arcs, rapids and dwells over a program.

Accept for every P1 package: no SolidCraft dependency (`cargo xtask layers`); Carvepath's tests
ported and passing with the same numbers (tolerances stated); new tests for any case Carvepath
lacked; panic-site rules met.

### Phase 2: the feature crate and the G-code writer

- **P2.1 Models.** `crates/feature-routing`: job and machine setup, sides, materials, tools
  (end mill, ball nose, bull nose, V-bit, tapered ball nose, drill, engraving; cutting data per
  material and machine), operation parameter types with their defaults and limits, cutting order.
  Serde for the document. Unit tests for validation and defaults.
- **P2.2 Tool library format.** Read and write Carvepath's library JSON unchanged (tooldb
  compatibility); the researched starter set; the design's tool snapshot.
- **P2.3 G-code writer.** Port `Out`, `Syntax`, `Dialect` (GRBL, Mach/UCCNC, Masso, LinuxCNC,
  Marlin), spindle start and pauses, tool changes without a changer, units, comments without
  brackets, estimated time in the header, warnings. **All 15 Carvepath goldens reproduced byte for
  byte** from equivalent inputs. A new golden for each dialect × units case not covered.
- **P2.4 Export planning.** Files per toolpath, per tool run, or one; names; numbering; zip. Port
  `file_plan` and its tests.

### Phase 3: document data and format

- **P3.1** `Document.routing`, its serde, the format pending file, round-trip tests, a design with
  no routing data unchanged byte for byte, and an older SolidCraft opening a design with it (the
  pending README says what it must do).
- **P3.2** Source references (per D2) and their outcomes; tests with sketches edited, profiles
  reordered, bodies split.
- **P3.3** Fingerprints of a toolpath's inputs (sources' exact geometry, its parameters, tool,
  setups) and the stale and needs-attention rules; tests that an unrelated edit leaves a toolpath
  up to date and a relevant one makes it stale.

### Phase 4: the command family

- **P4.1** `crates/engine-routing`, registered as family `routing` (engine-app, `FAMILY_KEYS`,
  layers). `routing.job_setup`, `routing.machine_setup`, `routing.list`. Schemas, labels, help.
- **P4.2** Tool commands and libraries (app data through SolidCraft's storage, wasm-safe).
- **P4.3** Toolpath commands, one kind per PR or a few related kinds per PR, each with engine tests
  measuring the result through `routing.toolpath.paths`.
- **P4.4** Background regeneration and `routing.toolpath.regenerate`; cancellation; adoption rule.
- **P4.5** `routing.export_gcode`; goldens through the command, from a design built by commands.

Accept: `hostile_params_never_panic` covers every new command; every command's failure leaves the
design unchanged; MCP lists them with schemas; `docs/features.md` regenerates (don't commit it).

### Phase 5: the tab and dialogs

- **P5.1** The ROUTING specialty tab: `SPECIALTY_TABS`, sections, accent, icons (original SVGs,
  `assets/AGENTS.md`), hide and show like Sheet Metal, tests beside the Weldments ones in
  `workspace.rs`. The owner approves the labels and icons (screenshots in the PR).
- **P5.2** Job Setup and Machine Setup dialogs.
- **P5.3** Toolpath dialogs, one family per PR (2D; V-carve; 3D), with live preview, picks,
  remembered folds, tool pickers, fractions, units.
- **P5.4** UI scenarios (`crates/ui-egui/tests/scenarios/`) for each dialog's main flow.

Accept: UI kit only (`cargo xtask ui-containers`), strings in pending locales, 1280×720 and
small-window screenshots in each PR, no work on the window thread.

### Phase 6: overlay, browser, panels

- **P6.1** Viewport overlay, with selection highlighting both ways and decimation for display.
- **P6.2** Browser Toolpaths folder with status, visibility and context menu.
- **P6.3** Toolpaths panel.
- **P6.4** Tool Database panel and Edit Tool dialog.

### Phase 7: export UI and agent docs

- **P7.1** File › Export entry and the Export G-code dialog (lists the design's toolpaths to pick).
- **P7.2** `skills/solidcraft-routing/SKILL.md` and the user guide page (`docs/book`), with their
  checks (`cargo xtask skills`).

### Phase 8: laser (only if D4 says so)

- **P8.1** Laser profile toolpaths and the laser post, ported from `laser.rs` and its golden,
  marked experimental exactly as Carvepath is.

### Phase 9: add-on API

- **P9.1** Check that a plugin can drive the whole job through `routing.*` (a test plugin in
  SolidCraft's plugin test fixtures): set the job, add tools, make toolpaths over its own sketches,
  regenerate, read results. No `plugin.run`, no hashes, no folders.
- **P9.2** `docs/ADDON_MIGRATION.md` in this repo: how `carvepath-addon` becomes a thin wrapper of
  `routing.*` (version 1.0, a new release of that crate, done later by the owner's decision), and
  what CAMCarve Cabinet Door and CAMCarve Euro Hinge change. **Don't change those repositories.**

### Phase 10: migration, parity and readiness

- **P10.1** `routing.import_carvepath`: read `org.carvepath.job`, `org.carvepath.setup`,
  `org.carvepath.tools` (and the older `org.vcarve-plugin.job`) from a design's metadata into
  `Document.routing`; offer to delete the plugin's `"<name> toolpath"` 3D sketches. Tests with
  designs saved by Carvepath 0.4.x (make them with the installed plugin on scratch designs only,
  never the owner's).
- **P10.2** Parity report `docs/PARITY.md`: every Carvepath feature and form field → its native
  home, tested; every row of section 3 shown true (with a screenshot or test name).
- **P10.3** Machine test plan for the owner: the cutting tests run for Carvepath (phases 0–7 of
  the owner's test doc), regenerated from the native tab, with expected results. The owner runs them.

### Phase 11: upstream (only after the go-ahead)

Split `routing` into an upstream PR series in dependency order: the solidcore maths crate
(design review first, as SolidCraft requires for the first PR of a series), the feature crate and
writer, document data, the command family, the tab, dialogs, panels, export, docs. Each claimed by
draft PR, one topic, rebased on upstream `main`. The owner decides when to start, and creates the
public CAMCarve fork then.

## 7. Testing strategy

| Level | Where | What |
|---|---|---|
| Maths | `solidcore-toolpath` tests | Carvepath's engine tests ported; closed-form cases (a 100 × 50 profile outside with a 6 mm tool is 300 + 6π mm long per pass) |
| G-code | feature-routing writer goldens | Carvepath's 15 goldens byte for byte, plus new dialect and units cases |
| Commands | engine tests | Build designs with commands, measure through `routing.list` and `routing.toolpath.paths`; hostile params |
| Format | doc tests | Round trip; untouched designs unchanged; older-version behaviour |
| UI | scenarios and screenshots | Each dialog's main flow; panels; tab visibility |
| End to end | MCP | A short script per toolpath kind on a scratch design, exported and diffed with its golden |
| Machine | the owner | Phase 10.3 |

## 8. Review protocol

- The reviewer reads every PR in full: correctness first (G-code, depths, units, ordering,
  crash safety), then SolidCraft's rules, then plan conformance, then clarity.
- Every PR has an issue in this repository (a bug or a work package), and the review is posted
  there as a comment by the reviewer: the commit reviewed, the findings, the verdict. Severity:
  **blocker** (wrong output, rule broken, data loss), **important** (missing test, design drift),
  **nit**. The PR merges with no open blockers or importants. (Owner, 2026-12-16: reviews moved
  from `reviews/<wp-id>.md` files to the issues; the folder keeps the earlier reviews.)
- The reviewer may run the app, the tests and MCP scripts on scratch designs to check claims.

## 9. Add-ons after the move

Today's add-ons drive Carvepath through `plugin.run` with a hash and a folder grant. After the move
they call `routing.*` directly: `routing.job_setup`, `routing.tool.*`, `routing.toolpath.<kind>`
with sources they drew, `routing.list` to read back. A plugin needs no command group for design
commands (check `command_group` in `crates/engine/src/plugin.rs` when the family lands), only the
commands listed in its manifest's `runtime.commands`. Phase 9 proves it with a fixture plugin.

## 10. Migration from Carvepath designs

Designs made with Carvepath keep their plugin metadata. `routing.import_carvepath` converts it
once, on request: setup, machine, the design's tool copy, toolpaths with their form values mapped
to native parameters (a table in `CARVEPATH_INVENTORY.md`), sources from Carvepath's picks
(`{"type":"profile","sketch":id,"index":n}` and curve ids) to persistent references. Anything that
can't be mapped is reported, not guessed. The plugin's metadata is left in place, so the plugin
still opens the design.

## 11. Decisions needed

**Decided 2026-12-10: all as recommended** (`docs/DECISIONS.md`). D1–D3 stay provisional until
SolidCraft's maintainers confirm them after the go-ahead, so keep them easy to change.

| Id | Question | Decision |
|---|---|---|
| D1 | Where the toolpath maths lives in solidcore: a new open maths crate (`solidcore-toolpath`), inside `solidcore-geom`, or kernel operations | New open maths crate: it is maths on loops and polylines any CAM client could use, and keeps the kernel untouched |
| D2 | Document model: save computed paths or recompute; how sources are referenced | Save definitions only; recompute in background; references by the same naming welds use, with an explicit "needs attention" outcome |
| D3 | Where writing G-code files lives: `crates/io` or `engine-routing` | `crates/io` (it owns file writing and wasm differences) |
| D4 | Laser toolpaths in the first release | Not in the first upstream series; keep as phase 8 |
| D5 | Importing Vectric `.vtdb` tool files (clean-room rule) | Leave out of SolidCraft; tooldb converts them |
| D6 | Label wording for the tab, sections and operations | Agent proposes in SolidCraft's voice; owner approves with screenshots in P5.1 |

## 12. Risks

| Risk | Mitigation |
|---|---|
| The go-ahead never comes | Phases 0–4 are mostly reusable outside SolidCraft (maths, writer, models); stop after any phase |
| Upstream moves fast (tens of thousands of commits a month) | Weekly sync; small packages; conflicts resolved in `routing` promptly |
| Maintainers want the maths elsewhere than D1 | Keep the maths crate's API small and pure, so moving it is mechanical |
| Behaviour drift from Carvepath | Goldens and ported tests are gates, not guides |
| UI rejected as "bespoke" | UI kit only from the first dialog; screenshots reviewed early (P5.1) |
| Background jobs and staleness get complex | Follow RFC 0020's model (status words, fingerprints, adoption rule); tests for each rule |
