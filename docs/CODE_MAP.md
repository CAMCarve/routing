# Code map: Routing hook points in today's SolidCraft

Written 2026-12-10 for work package P0.2. Every row names a real symbol, verified by reading the
code (grep, line numbers checked against `solidcraft/` at the 2026-12-10 sync of upstream `main`).
Paths are relative to the `solidcraft/` checkout (`CAMCarve/routing-solidcraft`).

Each row says where the Routing work hooks in, per `docs/IMPLEMENTATION_PLAN.md` section 5.

## 1. Specialty tab (plan §5.3, P5.1)

| What | File | Symbol | Notes |
|---|---|---|---|
| Specialty tab registry | `crates/ui-egui/src/workspace.rs` | `pub struct SpecialtyTab` (l.1507), `pub const SPECIALTY_TABS: &[SpecialtyTab]` (l.1512) | Today: `SHEET METAL` (icon `sheet`), `WELDMENTS` (icon `frame_member`). Add the `ROUTING` entry here. |
| Tab icon lookup | same | `fn tab_icon(tab)` (l.~1517) | Falls through to `SPECIALTY_TABS`. |
| Show/hide tabs | same | `fn choosable_tabs()` (l.1534), `fn tab_turned_on` / `fn set_tab_shown` | Persisted in `preferences.hidden_toolbar_tabs`. |
| Ribbon row build | same | `fn visible_tabs(app)` (l.1554, extends at l.1576) | Visible specialty tabs append after `TABS`. |
| Contextual tab selection | same | `fn sync_context(app)` (l.1601+) | "Sketch takes precedence over sheet metal, and sheet metal over weldments"; Routing needs its own rule (e.g. when a design has `Document.routing`). Tests for tabs live in this file (plan §4.11). |
| Body-scoping helpers | same | `fn sheet_body` (l.~1483), `fn frame_body` (l.~1490) | How a tab scopes itself to the body kind it applies to. |

## 2. Command family crate registration (plan §4.4, §5.2, P4.1)

A family crate (`engine-routing`, to be created) is wired in four places; `engine-cam` (lift cam,
unrelated to CAM) is the model in all four:

| What | File | Symbol | Notes |
|---|---|---|---|
| Install into the engine | `crates/engine-app/src/lib.rs` | `pub fn install()` (l.14–15): `solidcraft_engine::cmd::install(&[("cam", solidcraft_engine_cam::COMMANDS)])` | Add `("routing", solidcraft_engine_routing::COMMANDS)`. `mod install_at_load` (l.28–51) runs `install()` for test binaries; test `every_family_is_found_after_install` (l.87) checks lookup. |
| Family key list | `crates/engine/src/cmd/mod.rs` | `const FAMILY_KEYS: &[&str] = &["cam"]` (l.801); `pub fn install(families: &[(&'static str, &'static [CommandSpec])])` (l.813) | `install` panics unless the handed-over keys exactly match `FAMILY_KEYS`; add `"routing"`. `fn gather_command_specs()` (l.843) extends with `family("cam")` (l.877) — a matching `family("routing")` extend sets toolbar order. `pub mod family_support` (l.421) is the sanctioned surface family crates use. |
| Layer placement | `xtask/src/layers.rs` | `CRATES` table: `("engine-cam", Class::Layer(4))` (l.108), `("engine-app", Class::Layer(4))` (l.109); `INTRA_LAYER_ORDER` l.204: `&["engine", "engine-cam", "engine-app"]` | Add `("engine-routing", Class::Layer(4))` and extend `INTRA_LAYER_ORDER` so engine-app may use it. `("feature-route", Class::Layer(1))` (l.81) is the cable-route feature crate — the naming model, and proof the `route` namespace is taken. |
| The model crate itself | `crates/engine-cam/src/lib.rs` | `pub static COMMANDS: &[CommandSpec]` (l.32) | `CommandSpec::new(...)` + `.icon(...)`, `.contract(&CONTRACT)`, `.output(...)`, `.params(...)`; `TypedContract<CamParams>` (l.26); `family_support` imports (l.19). |

## 3. Schemas (plan §4.3, P4.x)

| What | File | Symbol | Notes |
|---|---|---|---|
| Contract system + module list | `crates/engine/src/schema/mod.rs` | module doc (l.1–48) is the how-to; `pub mod cam;` (l.67) | Add `pub mod routing;`. Every new command needs params + output schemas (`coverage_tests.rs` enforces; the legacy `unconverted.txt` list only shrinks). |
| Shared field types | `crates/engine/src/schema/types.rs` | `FeatureCommon` and helpers | Match the handlers' own readers. |
| Model to copy | `crates/engine/src/schema/cam.rs` | `CamParams`, `CamResult`, ... | serde + `JsonSchema` derives, `deny_unknown_fields`, `#[schemars(schema_with = ...)]` for ranges. |
| Name collision check | `crates/engine/src/schema/routes.rs`, `route_check.rs` | existing cable-route schemas | `route.*` (cable/hose) is taken; **`routing.*` is free** — zero matches for the string `"routing.` in Rust sources and locale files (checked 2026-12-10). `route.*` commands: `crates/engine/src/cmd/motion.rs` l.221–254. |

## 4. Document fields (plan §5.1, P3.1)

| What | File | Symbol | Notes |
|---|---|---|---|
| Document root | `crates/doc/src/document.rs` | `pub struct Document` (l.6737) | Saved as the design file's JSON. |
| The pattern to copy | same | `pub welds: Vec<crate::weld::WeldRecord>` (l.6931) with `#[serde(default, skip_serializing_if = "Vec::is_empty", ...)]` | `routing: Option<RoutingJob>` goes beside it with `#[serde(default, skip_serializing_if = "Option::is_none")]` so designs without routing save unchanged byte for byte. |
| Constructor | same | `Document::new(name)` (l.7294, `welds: Vec::new()` at l.7351) | Add `routing: None`. |
| Pending-format record | same | `format_pending: Vec<String>` (l.6756) | Designs record which pending format changes they carry. |
| Module registry | `crates/doc/src/lib.rs` | `pub mod weld` (l.116) and the `pub mod` block | Add `pub mod routing;` for the new `crates/doc/src/routing.rs`. |

## 5. Design-format changes (plan §4.7, P3.1)

| What | File | Symbol | Notes |
|---|---|---|---|
| The rules | `crates/doc/src/format/pending/README.md` | — | One file per change, lowercase-with-dashes; **adding the file is the format bump** — never edit `FORMAT`, `JSON_STEPS` or another file. Each file starts with a `//!` note (what is saved, what older designs get, what the last release does). Optional `pub fn step(v: &mut serde_json::Value) -> crate::Result<()>` for open-time rewrites; steps run in file-name order. Release folds via `scripts/fold-format-pending.sh`. |
| Docs-only example | `crates/doc/src/format/pending/form-mirror-plane.rs` | — | A new optional field, no `step`: closest model for `routing`. |
| Full-shape example | `crates/doc/src/format/pending/symmetric-thicken-nested-copy-names.rs` | `pub fn step(...)` (l.11) + `#[cfg(test)] mod tests` | When a rewrite is needed. |
| Pickup mechanics | `crates/doc/build.rs` | `FAMILIES` const (l.13); generated `OUT_DIR/format_parts.rs` | Adding a file to `pending/` is picked up automatically. |
| Pending array | `crates/doc/src/format.rs` | `include!(... format_parts.rs)` (l.282); `FORMAT` assert (l.1702); `pub fn pending_names()` (l.340) | Feeds `Document.format_pending` (set at l.1187). |

## 6. Viewport overlay (plan §5.5, P6.1)

Two overlay paths exist. The plan points at the painter path (`dialogs_frame.rs`); the routes
feature is the closest structural model for large polylines (cached result → overlay, on top of
the model, fed by preview geometry).

### Painter path (what `dialogs_frame.rs` does)

| What | File | Symbol | Notes |
|---|---|---|---|
| Centreline preview drawing | `crates/ui-egui/src/dialogs_frame.rs` | `pub(crate) fn draw_tubes(app, painter, proj)` (l.512) | The pattern to copy: `proj.to_screen(...)` → `painter.line_segment([a,b], stroke)`; strokes by state use theme tokens only (`t.hover_edge`, `t.sel_edge`, `t.construction_geom`). |
| Preview line extraction | same | `pub(crate) struct Centreline` (l.243), `pub(crate) fn centrelines(p: &Preview)` (l.256), `fn tubes(app)` (l.337) | Gate: only while the dialog is open and `!app.preview.busy`. |
| Overlay pipeline | `crates/ui-egui/src/viewport.rs` | `fn show_view(app, ui)` (l.11254); ordered overlay passes at l.12855–12893; `fn points_2d(...)` (l.14292, calls `draw_tubes` at l.14355); `fn overlays(...)` (l.14806) | A routing overlay pass joins this ordered list. |
| World↔screen | same | `pub struct Proj` (l.799), `Proj::to_screen` (l.813), `Proj::ray` (l.824) | Every painter overlay projects through `Proj`. |
| Overlay picking | `crates/ui-egui/src/dialogs_frame.rs` | `Hit::Centreline` handling: `centreline_at`, `tube_click` (l.353–397) | How overlay geometry becomes pickable (hover + click + right-click). |

### GPU path (the "routes" mechanism — cached-result overlays)

| What | File | Symbol | Notes |
|---|---|---|---|
| Polyline overlay resolution | `crates/ui-egui/src/viewport.rs` | `fn shown_route_lines(app) -> Cow<[(String, Vec<Vec3>)]>` (l.9362) | Resolves named world-space polylines once per frame from preview/dialog/session; feeds both the invalidation key and the drawing. |
| Highlight scene build | same | `pub(crate) fn build_highlight(app) -> GpuScene` (l.9840); route lines drawn at l.10068–10073 (`sc.line(..., on_top: true)`) | Cached per frame by `highlight_key_with_projection_and_scene` (key hash l.9378, rebuild gate l.11592–11602). |
| GPU line primitive | `crates/viewport-gpu/src/view.rs` | `GpuScene::line(a, b, PaletteIndex, width, on_top)` (l.1550) | Palette-indexed colouring; routes already stream segments (decimation-friendly). |
| Preview carries geometry | `crates/engine/src/lib.rs` | `pub struct Preview` (l.996), `pub routes: Option<Vec<(String, Vec<Vec3>)>>` (l.1013) | How a dialog's live preview delivers geometry to the viewport — the precedent for toolpath preview. |
| Frame scene slots | `crates/ui-egui/src/gpu.rs` | `Frame { scene, highlight, preview }` (l.631–724) | Model/highlight/preview `GpuScene`s side by side. |
| Overlay tests | `crates/ui-egui/src/viewport_overlays_tests.rs`; `dialogs_frame_tests.rs` | headless via `crate::scenario::Harness` (`crates/ui-egui/src/scenario.rs` l.165, `Harness::new()` l.216) | Assert on `build_highlight(&app).merged()`; centreline pick tests at `dialogs_frame_tests.rs` l.1482, l.3864. |

## 7. Panel runtime (plan §5.5, P6.3–P6.4)

Docs: `docs/panel-foundation.md` — public contracts are `solidcraft_engine::panels`
(`crates/engine/src/panels/mod.rs`, re-exports `solidcraft_panel_layout::*`) and
`solidcraft_ui_egui::panel_runtime` (`crates/ui-egui/src/panel_runtime/mod.rs` l.30 re-exports
`solidcraft_ui_kit::panel_runtime::*`).

| What | File | Symbol | Notes |
|---|---|---|---|
| Placement zones | `crates/panel-layout/src/model.rs` | `pub enum Zone` (l.116), `pub struct PanelSpec` (l.222), `PanelRegistry::register` (l.277) | App-neutral placement core. |
| Declarative fields | `crates/panel-layout/src/form.rs` | `pub struct Field` | Role, identity, choices, range, units, availability. |
| Panel content contract | `crates/ui-kit/src/panel_runtime/runtime.rs` | `pub trait PanelController` (l.132): `availability` (grey-out with reason), `measure`/`measurement_revision`, `render`/`render_inline`, `prepare_action`/`action` | A Toolpaths / Tool Database panel implements this. |
| Runtime | same | `pub struct PanelRuntime` (l.297), `::register` / `::register_panel` (l.381, l.393) | Binds `PanelKind` → `ControllerBinding`. |
| Frame-scoped content | `crates/ui-kit/src/panel_runtime/host.rs` | `pub trait FramePanelContent` (l.226), `ContentSlot` (l.213), `PanelHost` (l.249), `EguiPanelHost` (l.291) | Production panels borrow their owner per paint; bounded paint slots. |
| Content-size protocol | `crates/ui-kit/src/panel_runtime/layout.rs` | `pub trait HostContentMetrics` (l.351): `measure`, `revision` | The "report their content size" rule. |
| Production catalogue | `crates/ui-egui/src/panel_runtime/production.rs` | `production::Product` (l.24), `production::registry()` (l.1368), `impl FramePanelContent for ProductionFrame<'_>` (l.1885), `enable_production` / `refresh_production` (l.568) | **New Routing panels add entries here.** |
| App integration | `crates/ui-egui/src/panel_runtime/app.rs` | `SolveApp::enable_panel_runtime` (l.1365), `enable_universal_panel_host` (l.1341), `run_panel_command` (l.1310), `panel_contextual_disabled_reason` (l.1299) | Command/dispatch entry points; the grey-out-with-reason path. |
| Layout persistence | `crates/ui-egui/src/panel_runtime/preferences.rs` | `PanelLayoutSnapshot`, `panel_layout_snapshot` | App-level `panel_layout` preference key — never in the design file. |

## 8. Browser folders — the Toolpaths folder (plan §5.5, P6.2)

No "Toolpaths" folder exists yet (searched). Two flavours: **persisted** `BrowserGroup`s limited to
`BROWSER_FOLDERS`, and **synthetic UI-composed** folders (Analysis, Origin, Joints, Features) drawn
with `node_row` from session state. Toolpaths are design data, so the `analysis_rows` pattern plus
`browser.visibility` for eyes is the hook; a persisted folder would extend `BROWSER_FOLDERS` with a
pending format file.

| What | File | Symbol | Notes |
|---|---|---|---|
| Saved groups | `crates/doc/src/document.rs` | `pub struct BrowserGroup` (l.7111), `pub enum BrowserEntry` (l.7130) | `id`, `name`, ordered `items`. |
| Persisted-folder whitelist | same | `pub const BROWSER_FOLDERS: [&str; 4] = ["bodies", "sketches", "construction", "components"]` (l.7168); `MAX_GROUP_NESTING = 8` (l.7165) | Extending it is a format change; `browser_pruned` (`crates/doc/src/browser_tree.rs` l.152) checks membership. |
| Tree queries | `crates/doc/src/browser_tree.rs` | `browser_group`, `browser_pruned` (l.152), `ordered_entries` (l.7–213) | Pruning drops groups/items that no longer exist. |
| Tree composition | `crates/ui-egui/src/browser.rs` | `fn component_rows_inner(...)` (l.2271); persisted folders loop l.2414–2420; synthetic sections l.2861–3197 | **A Toolpaths folder hooks in here.** |
| Folder-row renderer | same | `fn folder_rows_at(...)` (l.3980) | Drag sources/targets, group context menu. |
| Best template | same | `fn analysis_rows(...)` (l.3197) | Synthetic folder with eye toggle and per-item rows (`Row { fold, eye, icon, label, dim, status, status_tip, ... }`) built from session state — status words + icons, never colour alone. |
| Reveal/scroll-to-row | `crates/ui-egui/src/browser/features.rs` | `features::reveal` (l.27) | `app.tree.open_row` + `expanded.insert(...)` — the "select toolpath → highlight, and the reverse" pattern. |
| Per-frame row cache | `crates/ui-egui/src/browser_model.rs` | `browser_model::Model` (l.33) | Where toolpath counts/status would be indexed. |
| Visibility state | `crates/engine/src/occurrences.rs` | `Session::folder_scope` (l.1203), `folder_hidden` (l.1208), `item_folder_hidden` (l.1223), `joint_drawn` (l.1197) | The folder-eye + item-eye composition. |
| Visibility command | `crates/engine/src/cmd/browser.rs` | `browser.visibility` CommandSpec (l.185); neighbours `browser.opacity` (l.206), isolate/restore (l.225, l.233) | Show/hide, saved with the design, undoable. |

## 9. Background jobs (plan §5.7, P4.4)

"solidcraft-performance" is a skill (`.agents/skills/solidcraft-performance/SKILL.md`), not a
crate. There is no shared job framework: the pattern is per-feature jobs.

| What | File | Symbol | Notes |
|---|---|---|---|
| Cancel/progress primitive | `crates/doc/src/progress.rs` | `pub struct Progress` (l.16), `cancel` (l.76), `is_cancelled` (l.80), `watch_nested` (l.184) | Every background job uses this. |
| Thread spawner | `crates/ui-egui/src/worker.rs` | `spawn`, `spawn_or_run`, `spawn_with_main_stack` | Named threads; graceful refusal at the thread limit. |
| Live preview (dialogs) | `crates/ui-egui/src/preview.rs` | `pub struct PreviewState` (l.286), `PreviewState::wait_for_worker` (l.423) | Keys inputs (`shown_key`), computes on a worker, cancels obsolete jobs, drops stale results — exactly the dialog live-preview behaviour plan §5.4 wants. |
| Off-window-thread work | `crates/ui-egui/src/save_job.rs` | `struct Saving` + worker | Long work on a session copy; progress + Cancel; outcome taken up on the window thread. |
| Ticked job | `crates/ui-egui/src/verify_job.rs`, `thickness_job.rs` | `Verifying::start()/tick()`, `Measuring::tick()` | Per-frame tick adopts finished results; partial results consumed as they arrive. |
| Engine-side job (closest analogue) | `crates/engine/src/cmd/surface_analysis.rs` | `Session::start_thickness_job` (l.714), `struct ThicknessJob` (l.753) | Snapshots shared state (`Arc<ModelState>`), named thread pool, results through `Arc<Mutex<..>>`, cancellable, wasm-safe stub. |
| Job handles + retained results | `crates/engine/src/render_jobs.rs` | `LiveJob`, `RetainedResult` | Second pattern if the toolpath cache needs "adopt only if still current". |

## 10. Export formats (plan §5.6, P7.1; D3: writer in `crates/io`)

| What | File | Symbol | Notes |
|---|---|---|---|
| Format registry | `crates/io/src/formats.rs` | `pub static FORMATS: &[FormatSpec]` (l.279) | One table; UI pickers, dialog filters and the web `accept` list derive from it. **Add the G-code row here.** |
| Row types | same | `pub struct FormatSpec` (l.114), `pub struct ExportSpec` (l.61), `Role`, `ExportScope`, `OptionSpec` | `ExportSpec { command, format, options, scope, lossless }` names the engine command and its parameters. |
| Lookups | same | `find`, `for_path`, `importable`, `exportable`, `import_filters`, `design_save_filters` (l.516–624) | UI enumeration and path→format mapping. |
| UI consumers | `crates/ui-egui/src/lib.rs` (l.3813, l.5172), `crates/ui-egui/src/import_options.rs` (l.74–334) | `formats::import_for_path`, `formats::find`, `formats::importable` | Where a File › Export entry surfaces. |
| Writer homes | `crates/io/src/` (`glb.rs`, `obj.rs`, `svg_out.rs`, `dxf_out/`, `safe_zip.rs`, `safe_write.rs`) | `write_*` functions | The registry only describes; writers live here. `safe_zip.rs`/`safe_write.rs` cover the "folder or zip" export. New `crates/io/src/gcode.rs` matches D3. |

## 11. App-data storage — tool libraries (plan §5.2, P4.2)

| What | File | Symbol | Notes |
|---|---|---|---|
| App-data root | `crates/engine/src/recovery.rs` | `pub fn data_dir()` (l.57); `cache_dir()` (l.72) | Platform app-data dir; every store joins a subfolder (plugins, parts libraries, view memory, tickets). Routing libraries: e.g. `data_dir()/tool-libraries`. |
| Installer template | `crates/ui-egui/src/workshop/library.rs` | `library::root()` (l.27), `install()` / `install_file()` (l.33, l.40) | Parts libraries in `<data>/parts-libraries` with hostile-zip refusal (no symlinks/scripts, size caps, atomic rename). |
| Read-only library format | `crates/io/src/library.rs` | `MANIFEST_SUFFIX`, `FORMAT`, `BUILT_IN_ID`, `Limits`/`LIMITS`, `Place` | `<name>.sclibrary.json` + entries; explicit "nothing dropped quietly" refusals — the model for reading a tool-library folder without folder grants. |
| Convention examples | `crates/engine/src/plugin.rs` (l.260), `crates/engine/src/generator/installed.rs` (l.19), `crates/ui-egui/src/view_memory.rs` (l.39), `crates/ui-egui/src/tickets/queue.rs` (l.17) | — | Each store is a named subfolder of `data_dir()`. |

## 12. Persistent references — how toolpath sources follow the design (plan §5.1, D2, P3.2)

Welds are the model D2 chose: picks saved with persistent names; re-found by name after edits; a
lost pick is never silently retargeted.

| What | File | Symbol | Notes |
|---|---|---|---|
| Follow-by-name pass | `crates/doc/src/weld_follow.rs` | `pub enum WeldStatus` (l.41): `Built`, `NoLongerFits`, `Lost(String)`, `Ambiguous`, `Failed(String)`, `Suppressed(String)`; `follow_document(doc, state)` (l.121); `follow_weld` (l.75) | The outcomes enum to mirror; "lost keeps its last good shape with a notice" = the plan's "needs attention". Called from `crates/engine/src/cmd/weld.rs` l.129. |
| Builder | `crates/doc/src/weld_build.rs` | `fn build_weld(settings, parts) -> Result<BuiltWeld>` (l.183); pick-reading table l.18–32 | Single dispatch point for creation and rebuild. |
| Saved data | `crates/doc/src/weld.rs` | `struct WeldPick` (l.103) with `name: Option<String>` (l.118, the persistent name, e.g. `F2:+z`), `from_edges` (l.163); `WeldSettings` (l.227); `WeldRecord` (l.621, `#[serde(try_from = "WrittenRecord")]` validates on load) | The record pattern for `RoutingJob`. |
| Name grammar | `crates/doc/src/persistent_name.rs` | `FaceName` / `EdgeName` / `FeatureId` | Bounded, non-panicking parse (`F2:top`, `Body1:face:3`, ...). |
| Name generation | `crates/doc/src/naming.rs` | — | Exact history when available, geometry-sampled fallback marked unverified. |
| Name re-location | `crates/doc/src/name_lookup.rs` | `locate_face` / `locate_edge` / `faces_with_stem` | Used by `weld_follow`. |
| Sketch/geometry references | `crates/doc/src/construct.rs` | `pub enum GeoRef` (l.27): `SketchCurve { sketch: u64, curve: String }` (l.74), `SketchPoint` (l.72), `SketchPlane` (l.77), `PlacedEdge` (l.49), `Face`/`Edge` with name-with-point-fallback | The natural basis for `SourceRef` (sketch profiles/curves, bodies, images). **Correction to the plan's §5.1 citation**: the tree's `GeoRef` carries reference *variants*, not outcomes; the outcomes that exist are `weld_follow::WeldStatus`. Recorded here for P0.4 and for the D2 note in `docs/DECISIONS.md`. |

## 13. Plugin command groups (plan §9, P9.1)

| What | File | Symbol | Notes |
|---|---|---|---|
| Group mapping | `crates/engine/src/plugin.rs` | `pub fn command_group(id) -> Option<&'static str>` (l.539) | Family-prefix based: `plugin`→plugin; `doc`→doc; `file`/`library`/`markup`→file; `settings`/`ui`/`diagnostics`→app; anything else → `None`. **`routing.*` design commands need no group** (plan §9); `routing.library.*` already lands in `file` via the `library` prefix. |
| Grantable groups | same | `pub const COMMAND_GROUPS: &[&str] = &["app", "doc", "file", "plugin"]` (l.395) | Closed set. |
| Request vs grant | same | `Runtime.permissions.command_groups` (l.62), `Grants.command_groups` (l.128); validation l.359–382; call-time intersection l.996, application l.1246–1274 (incl. `input_only_command` carve-out) | How effective groups are computed. |
| Grant persistence | `crates/engine/src/plugin/grant_store.rs` | l.41–42 | Where approved grants are stored/validated. |

## Notes for P0.4 (decisions vs code)

- **D1** (new `solidcore-toolpath` crate): no obstacle found; `solidcore/crates/` is the vendored
  kernel subtree and a new open maths crate slots in beside `solidcore-offset` etc. Integration
  mechanism (verified in P0.4; this corrects an earlier note — there is no generic `CRATES` list):
  vendored solidcore crates are not workspace members and count as external, so no `TABLE` entry in
  `xtask/layers.rs` is needed; but `is_solidcore_name` (layers.rs:691) puts any new `solidcore-*`
  crate under the seam rule, so app crates may use it only if it joins the public-crates list
  (`xtask/solidcore-public.txt`; `solidcore/public-crates.txt` does not exist in this checkout) or
  `NEUTRAL_CRATES` (layers.rs:658, the open-maths precedent: `solidcore-numerics`,
  `solidcore-nurbs`, `cad-geom`). Which one is a P1.1 decision and an upstream question, because
  the subtree is vendored. Recorded in DECISIONS.md under D1.
- **D2** (definitions only; weld-style references): the weld machinery above supports it directly.
  The plan's RFC 0020/`GeoRef` "outcomes" citation is imprecise (see §12); D2's substance stands.
- **D3** (writer in `crates/io`): consistent with the registry/writer split in §10; `safe_zip.rs`
  and `safe_write.rs` already exist for the zip/folder output.
- **D4–D6**: nothing in the code bears on them beyond §13 (`routing.library.*` grouping) and §1
  (labels pending owner approval in P5.1).
- One flag for review later: a G-code export command id must land in the `file` group deliberately
  (via the `file.` prefix or a `FILE_COMMANDS`-style entry), not by accident of the prefix scheme.