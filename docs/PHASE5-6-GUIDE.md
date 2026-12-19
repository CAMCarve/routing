# Phases 5 and 6: implementation guide (for an implementing agent new to this project)

Written 2026-12-13 for an implementing agent (OpenCode) taking over the rest of Phase 5 and
Phase 6. It explains **what to build, in which order, where it goes, which existing code to copy,
how to test it, and the rules that get a PR refused**. It does not replace the project's own
documents: read them first, in this order, and follow them where this guide is silent:

1. `AGENTS.md` (this repository): the upstream and secrets rules, identity, branches, checks, review.
2. `docs/IMPLEMENTATION_PLAN.md` §5.4 (dialogs), §5.5 (overlay, browser, panels), Phases 5–6.
3. `docs/DECISIONS.md`: every decision already made. Don't reopen one.
4. `docs/STATUS.md`: where things stand.
5. Inside the SolidCraft checkout: `AGENTS.md`, then the skills this guide names for each step
   (`.agents/skills/solidcraft-*/SKILL.md`). They are the law for every line of code there.

If anything here disagrees with those, they win; say so in the PR's "For the reviewer".

---

## 0. Ground rules you will be held to

These come from `AGENTS.md` and SolidCraft's rules. The reviewer checks every one.

**Stealth and identity**
- Push only to `CAMCarve/routing` and `CAMCarve/routing-solidcraft`. Never write anything to
  `tangency-labs/*` (no PRs, issues, comments, reactions). Never re-enable the `upstream` push URL.
  With `gh`, always pass `--repo CAMCarve/routing-solidcraft`.
- Commit as `CAMCarve <camcarve@users.noreply.github.com>` (check `git config user.email` first).
- No personal data anywhere: no person's name, e-mail, `/Users/<name>` or `/home/<name>` path,
  machine name. Use `~` or `$HOME`.
- Never touch the read-only projects (`~/projects/carvepath`, `carvepath-addon`, `easymdfdoor`,
  `easyhinge`, `tooldb`, `solidcraft-fork`, `vcarve-plugin`). Read them, never write.
- Never touch the owner's SolidCraft, its designs, plugins or settings. Run the app only on a
  scratch design, with a private `HOME` (below).

**Branches and PRs**
- One branch per package: `git switch -c wp/<id>-<name> origin/routing`. PR into `routing`.
- PR text written for upstream (`.agents/skills/solidcraft-file-pr/SKILL.md`): plain English, what
  users see, tests run, screenshots, and a final **"For the reviewer"** section (the plan's
  acceptance criteria, each with how it is met; deviations; open questions).
- **Never merge your own PR.** Ask the owner. Never force-push a branch under review: fix review
  comments with new commits.
- Port from Carvepath only CAMCarve's own code; say which files in the PR.

**Checks (owner's rules of 2026-12-13, in `AGENTS.md` §5)**
- While developing: **focused dev builds**, each finishing in **under 20 minutes**:
  `cargo test -p <crate>`, `cargo clippy -p <crate> --all-targets -- -D warnings`, and for the
  big crates a narrow filter, e.g.
  `cargo nextest run -p solidcraft-ui-egui --lib -E 'test(/routing_/)'`.
  If one would take longer, narrow it. Name the commands you ran in the PR.
- Every test command runs with a **private, empty `HOME`** and the real toolchain folders:
  ```sh
  T=$(mktemp -d); export HOME=$T CARGO_HOME=/path/to/real/.cargo RUSTUP_HOME=/path/to/real/.rustup RUSTUP_AUTO_INSTALL=0
  # ... cargo commands ...
  rm -rf "$T"
  ```
  (Set the two real paths once from your own environment; after `HOME` changes, `~` points at the
  temporary folder, so use absolute paths.)
- `scripts/check.sh` runs **only once at the end of each phase**, over everything the phase merged.
  A phase is not complete until it passes. Never run `cargo xtask fast` or `cargo xtask ci`
  yourself, nor a hand-picked subset of `check.sh`.
- Full CI (`scripts/ci.sh`) runs **only overnight, after midnight**, and only at a phase's end.
- Don't edit files in a checkout while cargo is building in it.
- **Your checkout** (owner, 2026-12-13): the existing implementer worktree,
  `~/projects/routing-solidcraft-p22`, from when Phase 4 is complete. The implementer before you
  hands it over clean, on `routing`. Before your first edit, check that:
  - `git status` is clean;
  - no cargo, `check.sh` or `ci.sh` is running on it (`pgrep -fl cargo`);
  - its `target/` is warm (keep it: a cold build costs about 30 minutes and 80 GB).

  Never move, rename or delete it.

**Code rules (SolidCraft's; clippy enforces most)**
- No `unwrap`, `expect`, `panic!`, indexing (`v[i]`, `&s[1..]`) or `unsafe` outside tests. Use
  `.get(i)`, `split_first()`, `?`, `let ... else`.
- Clippy disallows `f64::powi`, `sin`, `cos`, `tan`, `hypot` (platform maths). Use multiplication,
  or `cad_geom::det::{hypot, ...}`. It also flags `manual_range_contains` (`(a..b).contains(&x)`)
  and `single_match` (use `if let`).
- **All geometry maths goes in `solidcore/`** (`solidcore-toolpath`), never in a feature or UI
  crate. A UI crate only lays out, projects and paints.
- `solidcore/` is Rust **2021**: no `if let ... && ...` chains there (the app crates are 2024 and
  allow them).
- Everything the user does is a command: dialogs only gather values and send the existing
  `routing.*` commands. **Programmatic calls never open dialogs.**
- UI: the UI kit and theme tokens only (`.agents/skills/solidcraft-ui/SKILL.md`): no hand-painted
  widgets, no hard-coded colours, one container.
- Every visible string goes in `assets/locales/pending/routing-*.json`, in all six catalogs
  (en, ar, he, ja, vi, zh), sorted (`cargo xtask lists`). UK English.
- Never change a test expectation just to make a check pass. Change one only when the behaviour
  legitimately changed, and say why in the commit.
- New icons: `assets/AGENTS.md`; never mark your own artwork final; `cargo xtask icons`.

---

## 1. Where things stand (2026-12-13)

**Done and merged** (`routing` branch):
- Phases 1–4: the maths (`solidcore-toolpath`), the model (`feature-routing`), the document data
  (`doc`), every `routing.*` command (`engine-routing`), background regeneration, G-code export.
- Every toolpath kind is computed: Profile, Pocket, Drill, Chamfer, Quick Engrave, Fluting, Thread
  Mill, Prism, V-Carve, Inlay, 3D Roughing, 3D Finishing (from a body or a canvas picture), Photo
  V-Carve. Double-sided jobs (`material_side: 2`), sketches on any plane parallel to the top.
- P5.1: the ROUTING tab (sections, icons). P5.2: Job Setup and Machine Setup dialogs.

**In progress (the implementer before you; merged or in review before you start):**
- **P6.1, the toolpath overlay** (branch `wp/P6.1-toolpath-overlay`), moved ahead of P5.3 by the
  owner (DECISIONS 2026-12-13). It draws every computed, enabled toolpath in the 3D view (cuts,
  plunges, rapids; stale ones faint; side 2 drawn where it was drawn). The same bundle adds
  `routing.toolpath.duplicate` and the #31 review's fixes. **Wait for it to merge before starting
  P5.3**: P5.3's live preview draws through it.

**Still to do, in this order** (sections 3–8 below):

| # | Package | Branch | Depends on |
|---|---|---|---|
| 1 | P5.3a 2D toolpath dialogs | `wp/P5.3-2d-dialogs` | P6.1 merged |
| 2 | P5.3b V-carve dialogs | `wp/P5.3-vcarve-dialogs` | 1 |
| 3 | P5.3c 3D and picture dialogs | `wp/P5.3-3d-dialogs` | 1 |
| 4 | P5.4 UI scenarios (any not already landed with 1–3) | `wp/P5.4-scenarios` | 1–3 |
| — | **Phase 5 end**: `check.sh`, then full CI overnight | | |
| 5 | P6.2 Browser Toolpaths folder | `wp/P6.2-browser-toolpaths` | Phase 5 done |
| 6 | P6.5 adoption tick: the P4.4 gap — a tick that adopts finished regenerations | `wp/P6.5-adoption-tick` | 5 |
| 7 | P6.1 follow-up: selection highlighting both ways, direction ticks (the per-toolpath eye moved to P6.2, see DECISIONS) | `wp/P6.1-selection` | 5 |
| 8 | P6.3 Toolpaths panel | `wp/P6.3-toolpaths-panel` | 5, 6 |
| 9 | P6.4 Tool Database panel and Edit Tool dialog | `wp/P6.4-tool-database` | — |
| — | **Phase 6 end**: `check.sh`, then full CI overnight | | |

Why this order: the dialogs (P5.3) are what a user needs first to make toolpaths without a
script, and their preview needs the overlay. The browser folder (P6.2) comes before the panel
(P6.3) and before selection highlighting, because both select toolpaths through the browser's
rows. The adoption tick (P6.5) comes straight after P6.2 — without it a finished background
regeneration is adopted only by the next Regenerate click (the P4.4 gap, DECISIONS) — and the
panel (P6.3) and the Phase 6 end check depend on it. The Tool Database panel (P6.4) is independent
and can go last.

---

## 2. Where code goes

```
crates/ui-egui/src/routing_overlay.rs        P6.1 (exists after P6.1 merges)
crates/ui-egui/src/dialogs_routing_setup.rs  P5.2: THE MODEL FOR P5.3; read it first
crates/ui-egui/src/dialogs_routing_<family>.rs   P5.3: new, one file per family
crates/ui-egui/src/routing_browser.rs        P6.2: new
crates/ui-egui/src/routing_panel.rs          P6.3: new (Toolpaths panel)
crates/ui-egui/src/routing_tools_panel.rs    P6.4: new
crates/ui-egui/tests/scenarios/routing_*.json    P5.4
assets/locales/pending/routing-*.json        every new string (existing files:
                                             routing-commands.json and the setup's; add to the
                                             one matching your area, or a new routing-<area>.json)
```

The plan names a `crates/ui-egui/src/routing/` folder. P5.2 and P6.1 put their files at the crate
root, named `dialogs_routing_*` and `routing_*`, as the crate's other dialogs are. Keep to that, so
the code reads as SolidCraft's. If you want the folder, ask the owner first.

The UI crate reaches routing data only through the engine:
- `app.session.doc.routing`: `Option<RoutingJob>` (`setup`, `tools`, `job.toolpaths`).
- `app.session.routing_paths`: the computed results (`get(id, &inputs)`, `computations()`).
- `solidcraft_engine::feature_routing::*`: the model types (`ToolpathDef`, `Kind`, `Segment`,
  `Stroke`, `display::display_lines`, `setup::*`). Re-exported for the UI by P6.1.
- `solidcraft_engine::doc::routing_fingerprint::{toolpath_state, ToolpathState}`: status.
- Commands: `app.session.execute("routing.…", &json!({...}))` in tests; in the UI, a dialog's
  `commands()` returns `(id, params)` pairs that OK runs (and the preview runs on a scratch copy).

**The window thread never computes a toolpath** (`solidcraft-performance`). Reading the cache is
fine; computing is not. Previews and regeneration run in the background already.

---

## 3. P5.3a: the 2D toolpath dialogs

**Kinds:** Profile, Pocket, Drill, Chamfer, Quick Engrave, Fluting, Thread Mill, Prism.
**File:** `crates/ui-egui/src/dialogs_routing_2d.rs` (or one per kind if it grows past ~800 lines).

### 3.1 Study first
- `dialogs_routing_setup.rs` (P5.2): the whole pattern. A table of `Row`s (engine key, label key,
  `Input`, when shown), a `Kind::RoutingSetup(...)` variant in `dialogs.rs`, `start()` hooked in
  where the ribbon starts a dialog (`dialogs.rs` near line 1924:
  `.or_else(|| crate::dialogs_routing_setup::start(app, id))`), `rows()` drawing through the
  `ToolBody` host (`dialogs_dense.rs`), `commands()` returning what OK runs, and `title()`.
- `dialogs_frame.rs` (Frame Member) and `dialogs_sheet.rs`: **picks in the 3D view** and a
  **live preview**. Frame Member's preview is the model for showing what the dialog will make.
- `Dialog::previews()` in `dialogs.rs` (~line 2368): the setup dialogs return `false`; the toolpath
  dialogs return `true`.
- `tool_form.rs` (`Field`, `Numeric`): number fields, units and fractions ("3/4", "1 1/2 in").
- `selection.rs` (`SelInput`), and `Sel::Profile { sketch, index }` and `Sel::SketchCurve` in
  `crates/engine/src/lib.rs`: what a pick in the view gives you.

### 3.2 One dialog per kind, one shared structure
Make one `RoutingToolpath` dialog state with the kind as data (as `RoutingSetup` covers two
forms), not thirteen copies:
- `kind: &'static str`: the command id, e.g. `"routing.toolpath.profile"`.
- `id: Option<u64>`: `Some` when editing an existing toolpath (then OK sends `"id"`).
- `name: String`: empty means the engine's next free name.
- `tool: String`: the tool's name, from the design's tools.
- `picks: Vec<Sel>`: the sources picked in the view.
- `material_side: u8`: 1, or 2 on a double-sided job (show the row only then).
- `values: Map<String, Value>`: the kind's fields, by the engine's keys.

Each kind is a static row table, like the setup's. The engine's keys, from
`crates/engine/src/schema/routing.rs`:

| Kind (command) | Sources | Rows (engine keys) |
|---|---|---|
| `profile` | profiles | depth, side (inside/outside/on), direction (climb/conventional), allowance, ramp_angle_deg, final_pass; **Tabs** section: tabs, tab_spacing, tab_shape, tab_avoid_corners, tab_length, tab_thickness |
| `pocket` | profiles | depth, style, raster_angle_deg, allowance, ramp_angle_deg, final_pass |
| `drill` | circles (profiles or curves) | depth, peck, full_retract, dwell_s, min_diameter, max_diameter |
| `chamfer` | profiles | width, side, direction |
| `quick_engrave` | curves | depth, fill, fill_stepover, raster_angle_deg |
| `fluting` | curves | depth, ramp, ramp_length, smooth |
| `thread_mill` | circles | pitch, length, internal, right_hand, major_diameter, thread_depth, radial_passes, min_diameter, max_diameter |
| `prism` | profiles | height, direction |

Every kind also has: `name`, `tool`, `sources`, `material_side`, and `step` (the flattening step;
leave it out of the form, as the engine's default). Read each command's `params` help in
`crates/engine-routing/src/lib.rs` for the meaning and range of each key, and the engine's
defaults in `crates/feature-routing/src/ops.rs` (`impl Default for <Kind>Params`).

### 3.3 Sources: from picks to the command's `sources`
The commands take `sources` as a list:
- profiles: `{"type": "profiles", "sketch": <sketch feature id>, "loops": [[curve ids], ...]}`.
  `"loops": []` means every closed profile of the sketch.
- curves: `{"type": "curves", "sketch": <id>, "curves": ["<curve id>", ...]}`.

A view pick is `Sel::Profile { sketch, index }`: convert the index to the profile's curve ids
through the solved sketch (`model.sketch(sketch)` → `profiles[index].outer_curves`). Several
picks on one sketch become one source with several loops. Look at how
`crates/engine-routing/src/toolpaths.rs` reads sources (`regions_of`, `picked_curves`) to be sure
you send what it reads. Drill and Thread Mill take circles: a profile pick of a circle, or curve
picks of circle curves.

### 3.4 The tool picker
A drop-down of the design's tools (`doc.routing.tools.tools`) that suit the kind:
- profile and pocket: end mills, ball noses, bull noses;
- drill: drills;
- chamfer and prism: V-bits;
- thread mill: thread mills;
- the V-carve family: V-bits (P5.3b).

Each entry shows the name and diameter in the job's units, with the cutting data's feed for the
job's material when it has one. Look at `routing.list`'s tool rows (`tools::tool_states` in
`engine-routing`) for what is already worked out. A kind with no suitable tool shows a line under
the picker saying so, and points to Tool Database (P6.4) or `routing.tool.add`. It never invents
a tool. **The engine refuses a wrong tool kind; the picker only saves the user a refusal.**

### 3.5 Units and fractions
Lengths show and are typed in the Job Setup's units (`setup.job.units`: mm or in); the commands
take mm. Convert at the edge (×25.4), as `tool_form` `Numeric` length fields do. Fractions
("3/4", "1 1/2 in") are `tool_form`'s; don't write a parser. Angles, counts and seconds are not
lengths.

### 3.6 Live preview
- `previews()` returns `true` for the toolpath dialogs.
- `commands()` returns the kind command plus a `routing.toolpath.paths` for the same toolpath, by
  name. The preview runs them on a scratch copy of the session, in the background. The computed
  result lands in the session's shared cache, which the copies share ("a command tried on a
  scratch copy keeps what it computed": `feature-routing/src/paths.rs`).
- Draw the previewed toolpath through P6.1's overlay. Add to the preview's result (the `Built`
  struct in `preview.rs`, as Frame Member adds `centrelines`) the previewed toolpath's lines,
  worked out from the preview's `doc` and the shared cache with
  `feature_routing::display::display_lines`. Have `routing_overlay::draw` paint them highlighted
  while the dialog is open, and leave out the toolpath being edited (by `id`), so it isn't drawn
  twice.
- A refusal from the preview (no tool, no sources, a value out of range) shows under the field it
  concerns, as P5.2 shows the engine's reason; OK stays enabled, and the engine says no again.
- Each change of a value restarts the preview; the old one is cancelled by the preview system.

### 3.7 Sections, remembered folds
Group rows in sections with the UI kit's collapsible sections: **Cut** (depth, side, direction),
**Entry** (ramp, final pass), **Tabs** (profile), **Holes** (drill/thread filters), **Side**
(material side, on double-sided jobs). The open state is remembered per dialog kind, using what
the kit already offers (search `ui_kit` for remembered folds; if it doesn't offer it, ask before
building one).

### 3.8 Edit
A toolpath opens its own dialog filled in from its definition (`ToolpathDef.kind` serialised;
its keys are the commands' keys). P5.3 adds the entry point that P6.2 and P6.3 call:
`pub(crate) fn edit(app, toolpath_id) -> Option<(Kind, Vec<SelInput>)>`. OK sends `"id"`, so the
toolpath is updated in place: its order, its enabled state and its side are kept (#30 fixed that).

### 3.9 Tests (in the file's `#[cfg(test)] mod tests`, using `crate::scenario::Harness`)
Copy `dialogs_routing_setup.rs`'s tests. For each kind at least:
- **Opens from the ribbon** (`h.app.start("routing.toolpath.profile")`) on the engine's defaults.
- **OK writes what the form shows:** pick a rectangle, set the depth, OK. Then `routing.list` has
  the toolpath with those values, and one undo removes it.
- **Edit reopens it filled in.** OK changes only what was changed, and keeps `enabled` and
  `material_side`.
- **Units:** an inch job shows 0.25 for a 6.35 mm depth, and typing "1/4" sends 6.35.
- **A refused value keeps the form open** with the engine's reason.
- **The tool picker** lists only suitable tools.
- **Hostile values never panic** (NaN, negative, huge), using the project's
  `hostile_params_never_panic` style.

Run: `cargo nextest run -p solidcraft-ui-egui --lib -E 'test(/dialogs_routing_/)'`.

### 3.10 Screenshots
Each dialog PR needs 1280×720 and small-window screenshots of each dialog, taken on a scratch
design with the app driven through its control channel (`.agents/skills/solidcraft-agent-tools/
SKILL.md`), with a private `HOME`. Never screenshot the owner's designs.

---

## 4. P5.3b: the V-carve dialogs

**Kinds:** V-Carve, Inlay. Photo V-Carve is a picture kind and goes in P5.3c.
**File:** `dialogs_routing_vcarve.rs`, using the same `RoutingToolpath` state.

| Kind | Rows |
|---|---|
| `vcarve` | tool (a V-bit), max_depth, **Clearing** section: clear_tool (optional end mill), stepover, stepdown, floor_ridge, ramp_angle_deg |
| `inlay` | tool (V-bit), part (female/male/both), pocket_depth, start_depth, male_depth, margin, then the same Clearing section |

- Two tool pickers: the V-bit, and the optional clearing tool, which can be "none".
- The flat-bottom explanation (where max depth flattens the carve and the clearing tool clears the
  floor) belongs in the field's help, not a paragraph.
- Inlay with part "both" previews the plug beside the pocket (the engine places it). The preview
  shows both.

Tests as in 3.9, plus:
- a V-carve with a clearing tool OKs with `clear_tool`;
- "none" leaves it out.

---

## 5. P5.3c: 3D and picture dialogs

**Kinds:** 3D Roughing, 3D Finishing, Photo V-Carve.
**File:** `dialogs_routing_3d.rs`.

**Sources** (DECISIONS 2026-12-13):
- **A body**: `{"type": "body", "name": "<body name>"}`, picked in the view (`Sel::Body`).
- **A canvas** (a picture in the design): `{"type": "canvas", "canvas": <canvas id>}`. There is no
  view pick for a canvas: offer a drop-down of `doc.canvases` by name, as the tool picker does.
- Roughing and Finishing take either. Photo V-Carve takes a canvas only.

| Kind | Rows |
|---|---|
| `roughing_3d` | tool, allowance, ramp_angle_deg; **Model** section (body source): scale, z_scale, top_offset, resolution; **Picture** section (canvas source): `image` = {width, x, y, invert, depth} |
| `finishing_3d` | tool (ball nose), direction, allowance, tolerance, and the same Model/Picture sections |
| `photo_vcarve` | tool (V-bit), width, x, y, invert, line_spacing, max_depth, min_depth, direction, lift_length |

- Show the Model section for a body source and the Picture section for a canvas source, never both.
- `image` is an object for the 3D kinds; Photo V-Carve's are top-level keys. Read
  `RoutingImageRelief` and `ToolpathPhotoVcarveParams` in `schema/routing.rs`.
- **3D computes are slow** (body sampling can take a minute or more on a curved body). **These three
  dialogs do not preview by default** (owner, 2026-12-13). Each has a **Preview** toggle, off when
  the dialog opens: `previews()` returns the toggle's state, so nothing computes until the user
  asks. While a preview computes, show the preview system's busy state; never block the window.
  Test that opening and editing values runs no preview, and that turning the toggle on runs one.

Tests as in 3.9, plus a canvas source: insert a small picture with `canvas.insert` (see
`crate::tests::image_file` and the engine's `picture_session` helper in
`crates/engine/tests/unit/cmd/routing_tests.rs`).

---

## 6. P5.4: UI scenarios

Scenarios are JSON step files in `crates/ui-egui/tests/scenarios/`, driven like a user: `start` a
command, `click` in the view (`{"world": [x, y, z]}`, `{"sketch": [x, y]}`, `{"plane": "XY"}`),
`key`, `call` (UI calls such as `ui.set {"tab": "ROUTING"}`, `ui.camera`), `expect`. Read
`s22_sheet_metal_fold.json` and the scenario runner (`crate::scenario`) for the step vocabulary.

One scenario per dialog family's main flow, named `routing_<flow>.json`:
1. `routing_profile_and_export.json`: ROUTING tab, Job Setup, add a tool, draw a rectangle,
   Profile from the ribbon, pick it, OK, regenerate, then expect one toolpath, up to date.
2. `routing_pocket_with_tabs.json`, `routing_drill_holes.json`.
3. `routing_vcarve_lettering.json` (a closed shape as lettering is fine).
4. `routing_3d_from_body.json`, `routing_photo_vcarve.json`.

If `expect` can't check toolpaths yet, add the check to the runner (`toolpaths: n`, a state),
not a workaround in the scenario. Land each scenario with its dialog's PR where you can; P5.4
then only fills gaps.

---

## 7. Phase 5 end

1. All of P5.3a–c and P5.4 merged, plus P6.1 (DECISIONS: Phase 5's end covers it).
2. On `routing`: `CHECK_BASE=<the commit Phase 5 started from> ~/projects/routing/scripts/check.sh`,
   run from the checkout. Fix what fails, in PRs, and run it again until it passes.
3. Record `CHECK EXIT: 0 (in N min)` in `docs/STATUS.md`, and mark Phase 5 complete.
4. Ask the owner to schedule the full CI after midnight.

---

## 8. Phase 6

### 8.1 P6.2: the Browser's Toolpaths folder
- **Study:** `browser.rs` (`folder_items`, `toggle_folder`, `bodies_folder_shown`,
  `sketches_folder_shown`), and how a specialty adds rows (search `browser.rs` for Sheet Metal's
  and Weldments' rows).
- **The folder:** a "Toolpaths" folder, shown when the design has a routing job, listing toolpaths
  in cutting order.
- **Each row:** the toolpath's name; its **status as a word plus an icon**, never colour alone (up
  to date, stale, needs attention, never computed, computing); its tool; and an **eye** (the
  overlay's per-toolpath visibility, kept in the session, not the design: it is a view choice).
- **Status:** `toolpath_state` once per design change, cached, as the overlay caches its lines.
  Computing comes from the running regeneration (`routing_paths` running state).
- **Context menu:** Edit (P5.3's `edit`), Duplicate (`routing.toolpath.duplicate`), Rename
  (`routing.toolpath.rename`), Turn Off/On
  (`routing.toolpath.enable`), Move Up/Down (`routing.toolpath.move`), Regenerate
  (`routing.toolpath.regenerate {"toolpath": id}`), Delete (`routing.toolpath.delete`).
- **Double-click** opens Edit.
- **Tests:**
  - rows in cutting order with the right status words;
  - a design change makes a row stale;
  - the menu's commands, through the harness;
  - the eye hides the toolpath's overlay lines.

### 8.2 P6.1 follow-up: selection both ways, direction ticks
- Picking a toolpath row selects the toolpath, and its overlay lines draw highlighted (thicker,
  `sel_edge`). Clicking a drawn toolpath in the view selects its row.
- Hit-testing the drawn lines is projection maths on the window thread. It is fine when done over
  the decimated lines with a screen-space distance, as `dialogs_frame::tube_near` does.
- Selection needs a selection kind for a toolpath. Look at how `Sel` variants are added in
  `crates/engine/src/lib.rs`. A new `Sel` variant is a contract change across the engine: keep it
  minimal (`Sel::Toolpath { id }`), and check with the owner first if it touches saved data. It
  shouldn't: selection isn't saved.
- **Direction ticks:** small arrowheads along cuts at a fixed screen spacing. The arrow geometry
  is UI painting; where along a path to put them is maths, so add a `solidcore-toolpath` function
  (points and directions at a spacing along a polyline) with tests.

### 8.3 P6.3: the Toolpaths panel
- **Study:** `docs/panel-foundation.md` (the panel runtime) and `bom_panel.rs` (a production panel
  in the shared host). Register the panel kind as Bill of Materials is.
- **Columns:** order (drag, or Move Up and Move Down), name, tool, estimated time
  (`feature_routing::estimate_ops` over the cached result; blank when not computed), status
  (word plus icon). A **total** row: the total time.
- **Buttons:** Edit, Duplicate (`routing.toolpath.duplicate`, owner 2026-12-13: a copy under the
  next free name, right after the original in the cutting order, one undo step), Delete, Regenerate, Export (opens the export; P7 builds its dialog, so
  until then run `routing.export_gcode` with a folder chosen through the app's file dialog). Each
  button is **greyed with a reason** when it can't act (nothing selected, nothing stale, no job).
- The ribbon's TOOLPATHS section button shows the panel.
- **Tests:**
  - rows and the total;
  - Move Up changes the cutting order (`routing.list`);
  - greyed buttons say why;
  - one undo per action.

### 8.4 P6.4: Tool Database panel and Edit Tool dialog
- **Commands exist:**
  - tools: `routing.tool.add`, `routing.tool.edit`, `routing.tool.copy`, `routing.tool.delete`;
  - libraries: `routing.library.list`, `routing.library.new`, `routing.library.open`,
    `routing.library.save`, `routing.library.import`.
  - Read their help in `engine-routing/src/lib.rs`.
- **The panel:** the design's tools, grouped by kind, with a find box, New, Copy, Edit and Delete,
  and the job's material and machine (from the setups).
- **The library actions:** Open, New, Save and Import, through the app's file dialogs. Libraries
  live in app data through SolidCraft's storage (P4.2's design), never a hard-coded path.
- **Edit Tool:** a native dialog in the `dialogs_routing_setup.rs` row-table style. Rows: name,
  kind, diameter, angle, tip diameter, flutes, flute length, corner and tip radius, number, notes,
  and the cutting data per material (feed, plunge feed, rpm, pass depth, stepover). OK runs
  `routing.tool.edit`.
- **Tests:**
  - New, then Edit, then OK changes the tool;
  - Copy gives a new name and number;
  - Delete of a tool in use is refused with the engine's reason;
  - find filters the rows.

### 8.5 Phase 6 end
Same as section 7, for Phase 6.

---

## 9. Pitfalls already met (don't repeat them)

- **Saved field names.** A toolpath's kind parameters are saved flattened beside its own fields,
  so a new `ToolpathDef` field must not reuse a parameter's name (profile and chamfer already save
  `side`). That is why the face is saved as `material_side`.
- **Format changes.** Any change to what a design saves needs a file in
  `crates/doc/src/format/pending/`, and older designs must load unchanged (skip the field when it
  is the default).
- **Command updates.** An update through a kind command must keep what it doesn't name:
  `enabled`, `material_side`, order.
- **Locale catalogs** must stay sorted, and every key must be in all six. `cargo xtask lists` checks.
- **Icons.** A new command needs an icon. `aliases.toml` maps it to an existing shape, and
  `requested_icons.txt` is regenerated by
  `UPDATE_ICON_MANIFEST=1 cargo nextest run -p solidcraft-ui-egui --test icon_audit`. Then run
  `cargo xtask icons`.
- **Clippy.** `f64::hypot` in a test fails it too: compare squared distances.
- **Big crates.** Engine and UI tests build slowly. Filter them, and keep each run under 20 minutes.
- **Edition.** `solidcore/` is Rust 2021: no let-chains there.
- **The overlay reads; it never computes.** A toolpath that was never computed draws nothing until
  it is regenerated.
- **Side 2.** It is computed turned over, then drawn and previewed turned back
  (`feature_routing::display::shown`).
- **A face-down sketch** is placed where it lies, then turned for side 2. Both mirrors are
  intended (DECISIONS 2026-12-13).

---

## 10. When you are unsure

- Anything visible to users that this guide or the plan leaves open (labels, defaults, which
  rows show, the order of sections) is the **owner's** to decide. Propose, with screenshots, and
  mark it provisional in "For the reviewer".
- A SolidCraft rule you can't pass honestly: stop that part and ask. Never game a check.
- Scope found along the way goes into `docs/STATUS.md` as a new work package, not into the open PR.
- At the end of every working session, update `docs/STATUS.md`: done, in review, in progress,
  next, open questions. Be truthful about what failed or was skipped.
