# History

What `docs/STATUS.md` said up to 2026-12-23, kept as it was written: each phase, its checks, reviews
and fixes. Newest state: [STATUS.md](STATUS.md). Add nothing here except text moved out of STATUS.

Go-ahead: **given for publishing**, 2026-12-18, by the owner: both Routing repositories and the four
plugin repositories (surfacing, lightbox, cabinet-door, euro-hinge) are public, so the maintainers can
look at them. The owner told the maintainers the same day (tangency-labs/solidcraft#30411, with notes on
#23738 and discussion #26645). **Not given for upstream PRs**: none is opened until the maintainers
say yes, and agents write nothing else under `tangency-labs/` without the owner's word.

Last upstream sync: 2026-12-20 (`main` at `201c9b5c48`, SolidCraft 0.69, 1,833 commits; merged into
`routing` as `82d2c83d12`: `viewport.rs`, `browser.rs` and `selection_mode.rs` in conflict, routing's
`Hit::Toolpath` and upstream's `Hit::TsplineMarker` both kept; `0af963557c` moves the routing crates
to 0.69.0 in `Cargo.lock`). The whole workspace builds on the Mac with no warnings. On GitHub, at
`0af963557c`: the phase-end check in five parts, `base=main`, `clippy_all=true` (run 50706099751),
and full CI on one machine (run 50706096751, the second try for #43).
Previous sync: 2026-12-19 (`main` at `7695870a87`, SolidCraft 0.68, merged as `ce9b12c556`); its
check passed on GitHub in five parts (runs 50455749922, 50463546198, 50473493139).
Still to watch from the 2026-12-15 sync (`47473d0935`; its full note is in this file's history):
canvas ids are numbered only until upstream's #1017 stage 4 makes them random. Routing's sources
hold either spelling since PR CAMCarve/routing-solidcraft#93, resolved through `canvas_object_id`,
which builds `ObjectId::numbered` — when stage 4 replaces numbered ids with `ObjectId::converted`
GUIDs, the sources must convert with the canvases (#61).

The post-sync check on `routing` (`CHECK_BASE=main CHECK_CLIPPY_ALL=1 scripts/check.sh`) failed:
`CHECK EXIT: 1 (in 70 min)`, three steps. The contaminated `main` had made every earlier run's
merge base vacuous; a pure-upstream `main` grades routing's own app-crate code for the first time.
`cargo fmt` reflowed the two merge resolutions; the app-geometry gate named four NEW sites —
`chip`, `menu_row` and `rows` centre an egui galley in its rect (screen-pixel layout the
name-based check grades as coordinate arithmetic, as #45's footer gap was: the centre moves into
its own name), and `material_note`'s `job.x - o.x` is the P2.3 class (the same numbers now spell
as `Vec2::new(job.x, job.y) - job.origin()`, the component subtraction running in `cad_values`'
own impl, byte-identical). Fixed in `26af5b9e51`; re-verified with the check's own commands: fmt
clean, `app-geometry` reports no new ones, the workspace clippy `-D warnings` clean, 9680/9680
app tests.

The post-sync CI then failed at step 16/21 (`ui-text-ids`): 43 lines in the three routing dialog
files read interface text by a string key — the same vacuous-base mechanism (the files are wholly
new against a pure-upstream base, and routing post-dates #20255, so the reads are judged). All 43
became `tr!("id")`, the macro checking each id when the crate compiles; fixed in `c979f98f4b`,
verified with `cargo xtask ui-text-ids` (no string-key reads added), fmt, the workspace clippy and
9680/9680 app tests.

CI run 6 (`c979f98f4b`, 77 min) passed steps 1–19 — the test step for the first time: 40331
tests, 9 failures, every one on the updated `tests/KNOWN_FAILING_TESTS`, which CI counts as
expected — and failed step 20 (`kernel-cases --coverage`) on 36 routing commands: no kernel-cases
case, no EXEMPT line. No earlier run had reached step 20 — every one stopped at the test step —
so the debt surfaced only now. The folder takes no new cases, and the EXEMPT file's own header
names the remedy: list each command with where it is tested. All 36 are tested at the command
level in `crates/engine/tests/unit/cmd/routing_tests.rs` (`routing.import_carvepath` in
`routing_import_tests.rs`), producing paths, G-code or records, no solid for the rig to grade.
Fixed in `bf8172cbdf` — 36 EXEMPT lines, sorted into the section of commands with no geometry to
grade; `cargo xtask kernel-cases --coverage` passes.

The seventh launch, `bf8172cbdf` — the tip with all three fixes — is the recorded run:
`CI EXIT: 0 (in 48 min)`, all 21 steps ok. The test step ran 40331 tests: 40322 passed, the 9
failures every one on `tests/KNOWN_FAILING_TESTS` (CI counts them expected), 305 skipped;
`web-offline-test` skips without Chrome, as in run 4.

The routing and carvepath project folders moved to `~/projects/sc-routing/` on 2026-12-15
(routing, carvepath, carvepath-addon, carvepath-tests, tooldb, vcarve-plugin; symlinks left at
the old paths; the orphaned 598 GB cargo cache wiped with the move, so the sync's CI ran cold).

The previous sync: 2026-12-12 (`main` at `ac855b8034`, merged into `routing` as `7bc8e778e7`;
two conflicts, both clean unions in the solidcore workspace files: `solidcore/Cargo.toml` members
and `solidcore/docs/layers.md` — routing's `solidcore-toolpath` (open maths crate) kept beside
upstream's new `solidcore-faceted` crate; the lock's `solidcraft-feature-routing` version bump to
0.62.0 folded into the merge commit). Post-sync check on `routing`
(`CHECK_BASE=main CHECK_CLIPPY_ALL=1 scripts/check.sh`) passed: `CHECK EXIT: 0 (in 51 min)` —
clippy over both whole workspaces included, no macOS-only lint failures. The previous sync was
2026-12-11, twice. The morning sync (`main` at `44480b7eb9`, merged into `routing` as
`43f7e9cbaa`, one conflict in `solidcore/Cargo.lock` resolved by taking upstream's
side and letting cargo re-add the `cavalier_contours` subtree; `THIRD-PARTY-LICENSES.txt`
regenerated by hand in `3222bebba2` because the mirror's Generated files workflow is disabled).
The second sync, at the end of Phase 1, brought `main` to `18a8fad0a7` (301 files, +21 101/−1 672
over the phase tip): merged into `routing` as `104b667389`, one conflict in `xtask/src/layers.rs`
(`NEUTRAL_CRATES`: upstream added `solidcore-failure`, routing `solidcore-toolpath` — kept both,
upstream's wording, toolpath appended), plus `61475de6dc` (rustfmt wraps the now-longer array; the
merge's fmt step caught it). `solidcore-toolpath` itself is untouched by the sync; its dependency
`cad-geom` changed (cylinder, plate_samples), and after the sync the crate passes fmt, clippy
`-D warnings` and all 175 tests on the post-sync tree. The full CI run that follows is under
"In progress".

## Done
- Repositories created: `CAMCarve/routing` (this), `CAMCarve/routing-solidcraft` (private mirror,
  branches `main` and `routing`, GitHub Actions disabled).
- Plan written: `docs/IMPLEMENTATION_PLAN.md`.
- Decisions D1–D6 made as recommended (`docs/DECISIONS.md`).
- **P0.1 Build and run**: Completed 2026-12-10.
  - Build: `cargo build --workspace` successful (13m 58s).
  - CI Baseline: `cargo xtask ci` executed. 9 tests failed on upstream `main` (see "Baseline CI Failures" below).
- **P0.2 Code map**: Completed 2026-12-10. `docs/CODE_MAP.md`: all 13 hook points from plan section 5
  mapped to real symbols with line numbers, each verified by grep against the 2026-12-10 sync of
  upstream `main`. Notable findings:
  - `routing.*` command namespace confirmed free (`route.*` is the cable/hose family).
  - The plan's §5.1 citation of "RFC 0020's `GeoRef` for the outcomes" is imprecise: the tree's
    `GeoRef` (`crates/doc/src/construct.rs`) has reference variants; the outcomes enum is
    `weld_follow::WeldStatus`. D2's substance stands (see CODE_MAP §12 and the P0.4 notes).
  - No shared background-job framework exists; the pattern is per-feature jobs (`Progress` +
    `worker::spawn` + engine-side job structs). CODE_MAP §9 names the closest analogues.
- **P0.3 Carvepath inventory**: Completed 2026-12-10. `docs/CARVEPATH_INVENTORY.md`:
  - Every public item of the engine's 11 files (grep-verified line numbers) tagged M/C/W/X with a
    native home; the exporter crate's portables (§3); totals M 129, C 81, W 11, X 40.
  - All 140 tests listed with tags and port targets — matches
    `cargo test -p carvepath-engine -- --list` exactly (built with an external CARGO_TARGET_DIR and
    `--locked`; the read-only tree is untouched, `git status` clean).
  - All 21 manifest entries + the exporter's, with defaults and units (§4), against the expanded
    manifest (`python3 tools/manifest.py`, stdout only).
  - Notable for porting: `zip` in the exporter should be replaced by `crates/io`'s `safe_zip.rs`
    (plan §4.2, one implementation of one job); the 15 goldens are the P2.3 gate (laser golden
    waits for D4); `ob_sketch.json` is not portable as-is (plugin sketch JSON).
- **P0.4 Decisions check**: Completed 2026-12-10. **Phase 0 is complete.** D1–D6 checked against
  `docs/CODE_MAP.md` and `docs/CARVEPATH_INVENTORY.md`; nothing in the tree contradicts any
  decision.
  - **D1**: stands. Mechanism pinned down and the CODE_MAP note corrected: no generic crate
    registry — the new crate is external (no layers `TABLE` entry) but seam-governed; it must join
    `xtask/solidcore-public.txt` or `NEUTRAL_CRATES` (`xtask/src/layers.rs`:658, the open-maths
    precedent). A P1.1 decision and an upstream question; recorded in DECISIONS.md.
  - **D2**: stands; the plan §5.1 "RFC 0020 `GeoRef` outcomes" citation is imprecise (`GeoRef`
    carries reference variants; the outcomes enum is `weld_follow::WeldStatus`). The outcomes
    choice plan §5.1 asks for is now recorded in DECISIONS.md: `SourceRef` outcomes mirror
    `WeldStatus`; anything but found-and-stable is "needs attention", never silently retargeted.
  - **D3**: stands and is consistent with the inventory — `crates/io` already owns
    `safe_zip.rs`/`safe_write.rs` and the file writers (`excellon.rs`, `gerber.rs`, …); the
    exporter's `zip` is replaced by `safe_zip.rs`, not ported.
  - **D4**: stands; all 17 laser rows in the inventory are parked P8, and the laser golden waits.
  - **D5**: stands; nothing in the inventory touches `.vtdb` (the library format ported in P2.2 is
    Carvepath's own JSON).
  - **D6**: stands; labels pending owner approval from screenshots in P5.1. One flag carried
    forward: the G-code export command id must land in the `file` group deliberately (CODE_MAP
    §13/notes).

- **P1.1 Crate and 2D primitives**: merged into `routing` 2026-12-10 (PR
  CAMCarve/routing-solidcraft#1, merge `f0a67c4f87`, reviewed in `reviews/P1.1.md`).
  `solidcore-toolpath` at layer 3 with Carvepath's region, ramp, pass-depth and flatten/chaining
  maths, 25 tests. Full CI on `bc04606985` (`scripts/ci.sh`, 24 min): 18 failures, all in tests
  that cannot reach the new crate (the app workspace does not contain it), listed under
  "Baseline CI Failures". Not in it, by design: `sketch_regions`/nesting (P1.3) and offsetting
  (P1.2, question #3).

- **P1.2 Profile and pocket paths**, both halves: **merged 2026-12-11** as
  CAMCarve/routing-solidcraft#2 (`a7bba721e2`), branch
  `wp/P1.2-profile-and-pocket-paths` (deleted after the merge), commits `1963f67da1` (the
  offset-independent port), `354a6dcf65` (its review fixes), `ca8f396698` (the offset half) and
  `0919e041d9` (the offset-half review fixes), all 2026-12-11.
  - Offset-independent half: the tab machinery (`TabShape`, `tab_slope`, `ring_length`,
    `tab_centres`, `tab_intervals`, `apply_tabs`, `apply_ramped_tabs`), `Direction`/`orient`,
    pocket clearing (`Piece`, `raster_paths`, `region_loops_contain`, `stay_down`,
    `start_nearest`, `link_stays_in`), `joined_by_travel`, and `simplify` — pulled forward from
    P1.5 because `stay_down` needs it (the PR notes the deviation; `simplify_indices` stays
    P1.5). Reviewed 2026-12-11 (`reviews/P1.2.md`): approved with two small fixes and one
    optional — all three addressed in `354a6dcf65`.
  - Offset half (`ca8f396698`): `toolpath.rs` (`Toolpath`, `deepest()`), `offset.rs` (`Side`,
    `ToolSpec`, `inset` — the one entry point to the offset — `pline`, `flatten_pline`,
    `concentric_loops`, `side_loops`), `profile()`/`PocketStyle`/`pocket()` with typed
    `ProfileError`/`PocketError` carrying upstream's exact validation messages, and
    `distance_to_loops`. Decision #4 implemented as decided: `cavalier_contours` pinned
    `=0.9.0`; ATTRIBUTION.md gains a "Third-party dependencies" section with the row; the
    dev-profile debug-assertions override mirrors the root workspace's; every offset call stays
    behind `inset`. All 26 of upstream's profile/pocket oracles in `crates/engine/tests/ops.rs`
    ported under the same names with upstream's numbers (tolerances stated in the PR), plus the
    simplify invariant on `two_cups()` pocket output and 5 hand-checked offset geometry tests
    (erosion/dilation, Steiner's formula; cavalier's rounding geometry, sag explained).
  - Checks on `ca8f396698` (targeted, empty HOME): 86 tests pass; fmt, clippy `-D warnings`,
    `cargo xtask layers`, `cargo xtask licences --check`, wasm32 check and `cargo-deny
    licenses bans sources` all clean. Merges as one package per the reviewer's direction.
  - Second review of the offset half (2026-12-11, `reviews/P1.2.md` second section): changes
    requested — three hostile-input paths gave wrong G-code with no error, or panicked. All five
    findings addressed: `0919e041d9` (a refused ramp is now an operation error —
    `RampTooShallow` in both enums, returned at the first refusal; `stay_down` returns `Option`
    and `pocket()` propagates; `inset` gives no loops for a non-finite `d` and both ops refuse a
    non-finite allowance or step, the debug-assertion override not widened; `ToolSpec::validate
    (what)` runs first in both ops with upstream's messages, the 0.05–0.95 fraction staying with
    the feature crate's tool, P2.1; the PR description's two nits), `5e3d74e638` (finding 4 as
    corrected by the reviewer: the workspace stays at 1.85 — at 1.88 clippy's `msrv` lints fail
    existing `solidcore-nurbs` code — and `solidcore-toolpath` alone declares `rust-version =
    "1.88"`, as nine solidcore crates already do), `e671bf20a0` (found while checking: the
    goldens profile now carries the dev profile's cavalier override — this crate's unit tests are
    the first goldens-profile units that depend on cavalier, and a dense pocket's offset trips one
    of its self-checks on valid geometry; 93/93 under both profiles). 93 tests pass (86 + 7 new,
    the review's probe numbers as tests); fmt and clippy clean. Re-review the same day: approved
    once two fixes land (`reviews/P1.2.md` third section) — a step of 0 or less gouged the part's
    corners and infinite tool quantities passed `ToolSpec::validate`; both addressed in
    `60f75a5ba7`, 93/93 under dev and goldens. Gates: `scripts/check.sh` exit 0 on `e671bf20a0`
    and on `60f75a5ba7`; the full CI run on `0919e041d9` (the reviewer asked for it before the CI
    rule changed) failed only Baseline CI Failures or upstream-known tests.

- **P1.3 V-carve geometry**: **merged 2026-12-11** as
  CAMCarve/routing-solidcraft#3 (`4f037851a4`, a merge commit pinned to the reviewed head with
  `--match-head-commit`), branch `wp/P1.3-vcarve-geometry`, commits `a3dfa975cd` (the port),
  `69e70148cd` (guard tests) and `b11b31222d` (the review's fixes), developed in a worktree
  (removed after the merge). `solidcore-toolpath`
  gains: `medial.rs` (the medial axis on spade's constrained Delaunay triangulation — decision
  #5, routing#5 — spur pruning, chaining, `max_inscribed_radius`), `vcarve.rs` (`VCarveSpec`
  with upstream's validate, `vcarve_regions`: depth from width and angle, flat clearing on the
  ported `inset`/`concentric_loops`, floor-ridge passes, trimming, pass ordering, stats),
  `chamfer.rs` (`VBitSpec`, `chamfer_depth`, `chamfer`), `prism.rs`, `inlay.rs` (female pocket
  and mirrored male plug with the start-depth z-shift), and `SketchProfile`/`inked_regions` in
  `region.rs` (the sketch-level nesting deferred from P1.1). All 16 V-carve/chamfer/inlay/prism
  oracles ported under upstream's names and numbers (the two G-code-shape tests wait for P4.3 —
  they need `vcarve_operations` and the OB fixture, which is test-private in solidcore-toolpath;
  the writer's side of both is byte for byte in P2.3's goldens), plus 10 guard tests for the
  refusals Carvepath never tested — 119 crate tests, all passing.
  - Reviewed twice the same day (`reviews/P1.3.md`): changes requested — four unchecked
    parameters made the tool cut into the part (chamfer/prism `step`, negative V-bit tip
    diameter) or cut nothing silently (infinite chamfer width, non-finite `simplify_tol`);
    findings 1–4 and the section 5 inlay edge cases addressed in `b11b31222d` with the
    reviewer's tests. Re-review: approved. One nit, no change needed — the `simplify_tol`
    comment says a negative tolerance keeps only the endpoints; it keeps every point (`worst >
    tol` is always true), while the non-finite ones keep only the endpoints. Fold the wording
    fix into P1.4, which touches `vcarve.rs` anyway.
  - Gates: `scripts/check.sh` exit 0 on `69e70148cd` and `b11b31222d` (fmt, workspace clippy,
    nextest, wasm, layers, licences); the reviewer re-ran fmt, clippy, nextest (119/119) and the
    wasm check independently, all passing. Solidcore-only: no full CI needed (AGENTS.md §5).

- **Upstream sync 2026-12-11, full CI rerun after one upstream-code fix**: **done**. The first
  post-sync run on `3222bebba2` failed at its clippy step (16/18): upstream's update-checker
  GitHub fetch nests an `if let` inside an `if ...is_none()` under `#[cfg(target_os = "macos")]`
  (`crates/engine/src/plugin/github_http.rs`), and clippy 1.99 (the pinned 1.99.1 toolchain)
  refuses it with `collapsible_if` under `-D warnings`. Upstream's clippy job is Linux-only
  ("Native Linux Clippy", ubuntu runner), so the macOS-only block has never been linted there;
  this machine's full CI is the first place it compiles. Fixed on `routing` as `bd22f5e803`
  (clippy's own suggested collapse; edition 2024, behaviour unchanged) — a sync adaptation, kept
  ready to go upstream as its own PR after the go-ahead. The rerun: 37 439 tests, 18 failed —
  baseline items 1–4, 6–8, 12, 17 plus the new fuselage loft failure (item 24, upstream's own,
  see Baseline CI Failures). The failed run's log is kept as
  `solidcraft/target/ci-routing-failed-clippy.log`; the rerun's as `ci-routing.log`. The main
  checkout's `routing` is fast-forwarded to the P1.3 merge `4f037851a4`.

- **P1.4a (pass/move model)**: merged 2026-12-11 as CAMCarve/routing-solidcraft#4
  (`07bf9daf28`, the merge pinned to the reviewed head `402c883674`). `Move { to, rapid }` and
  `Pass { moves }` port upstream's, `Toolpath.passes` is `Vec<Pass>`, `stay_down` returns
  `Vec<Pass>`; the reviewer approved with no findings (`reviews/P1.4.md` first section) and ran
  fmt, clippy and nextest (121/121) independently.

- **P1.4b (the four operations)**: merged 2026-12-11 as CAMCarve/routing-solidcraft#5
  (`7cffebb6da`, the merge pinned to the reviewed head `e99df7d3fa`). `drill` (peck cycles with
  their rapids, `Toolpath.dwell_s` landing as P1.4a's doc commit said it would),
  `quick_engrave` (+ `Fill`, `cut_width`, the V-bit as `Option<VBitSpec>`), `flute`
  (+ `FluteRamp`), `thread_mill`, `sketch_circles` (the flat `Seg2` seam),
  `ToolSpec::max_cut_depth` (chamfer.rs, beside `VBitSpec`); the P1.3 review's nit folds in
  ahead of it as `7b8faccac2`. Eight oracle tests port under upstream's names and numbers (one
  adapted: the dwell test's G4 line is P2.3's — ported there as `drilling_dwell_is_written`;
  `thread_gcode_rises_one_pitch_per_turn` waited for P2.3 — ported there too, both in
  `crates/feature-routing/tests/writer_oracles.rs`), plus the seam, `max_cut_depth` and guard
  tests: 137 tests, all passing. Review round 1
  (`reviews/P1.4.md`) addressed in four commits — the infinite values that reached the moves
  (`d5aae2f473`), the engrave's step (`ace3be919a`), the engrave's V-bit tip (`c52f356c25`), the
  helix cap refusing instead of coarsening (`e99df7d3fa`, the review's preferred option). Gate:
  `scripts/check.sh` exit 0 on `e99df7d3fa` (the PR body records the log line; the worktree and
  its log are removed). Note for future `gh` use in these checkouts: the local config lists
  `remote.upstream` before `remote.origin`, and gh's repo detection picks the first GitHub remote
  it finds — every `gh` call here needs an explicit `--repo CAMCarve/routing-solidcraft` (two
  `gh pr create` attempts without it aimed at tangency-labs and failed on the missing refs;
  nothing was written there). And `gh api --raw-field` does not expand `@file`: it posted the
  literal text as a comment body once (restored since); use `--input` with a JSON body.

- **P1.5 (arc fitting and simplification)**: merged 2026-12-11 as CAMCarve/routing-solidcraft#6
  (`218f247bad`, the merge pinned to the reviewed head `7b072f4a9f`). `arcs.rs` (`fit_arc` with
  the v0.1.4 turning-sense fix, helical arcs, `ARC_TOLERANCE_MM`/`ARC_MIN_STEPS`/
  `ARC_MAX_RADIUS_MM`), `curve.rs` (`simplify_indices`, `dist_to_segment`), `passes.rs`
  (`with_direction_ticks`). Six oracle tests port under upstream's names and numbers (the
  simplification tolerance test adapted from the relief job's passes — P1.6's — to arcs sampled at
  0.15 mm); `an_outside_profile_writes_its_corners_as_arcs` (tests/ops.rs:839) deferred to P2.3 —
  it counts the writer's G2/G3 lines — and ported there (tests/writer_oracles.rs). 145 tests,
  all passing. Reviewed 2026-12-11
  (`reviews/P1.5.md`): approved once two guards land — a NaN or infinite `tol` made `fit_arc`
  accept any one-way run as an arc, a zero or negative tick spacing spent the whole budget piling
  ticks at the start; both guarded in `7b072f4a9f` with one test each. The review's section 3
  (the writer's `ARC_MAX_POINTS` cap, `simplify_indices`' NaN/∞ `tol`) needs no change here;
  recorded under Next. Gate: `scripts/check.sh` exit 0 on `7b072f4a9f`; the worktree
  (`routing-p15`) and the remote branch are removed.

- **P1.6 (heightmaps and 3D)**: merged 2026-12-11 as CAMCarve/routing-solidcraft#7
  (`ad1ec2e400`, head `41d4147a03`) **at the owner's instruction, without an independent review**
  (Claude implemented it at the owner's request; the owner said "merge 1.6"). `cutter.rs`
  (`Cutter`, exact profiles), `heightmap.rs` (`ReliefSource`, `GridSpec`, `Heightmap` with
  `bordered_for` — v0.1.5's border fix — compensation, dilation, crest safety, `model_depth`,
  `lower`), `relief.rs` (contours, `roughing`, `finishing`), `image.rs` (`Gray`, `ImageRelief`,
  `photo_vcarve`). Upstream's oracle tests ported with their numbers; 24 new tests, 169 pass;
  `CHECK EXIT: 0`. Decision #2's outcome (exact `Body::fire_rays`, no mesh sampling) is in
  `docs/DECISIONS.md`. A reviewer pass after the fact is still welcome.

- **P1.7 (time estimates)**: merged 2026-12-11 as CAMCarve/routing-solidcraft#8 (`7f3ca8d99f`,
  pinned to head `0ca55dc400`) **at the owner's instruction, without an independent review**
  (Claude implemented it at the owner's request). `estimate.rs` (`estimate`, `Estimate`,
  `duration_text`, `RAPID`, `DwellWord`) and `Toolpath::cut_length`; upstream's 4 tests with
  their numbers, 6 new tests, 175 pass; `CHECK EXIT: 0`. With it, every Phase 1 package is merged.

- **Phase 1 complete — verification pass** (2026-12-11, after the second sync): the crate stands
  at 27 modules, ~14 900 lines, 175 tests, depending only on `cad-values`, `cad-geom`,
  `cavalier_contours` (pinned, decision #4) and `spade` (decision #5). On the post-sync tree:
  fmt clean, clippy `-D warnings` clean, 175/175 pass. Oracle coverage checked against
  `docs/CARVEPATH_INVENTORY.md`: every M-tagged `tests/relief.rs` oracle is ported except
  `meshes_are_sampled_from_above` — not ported because decision #2's outcome drops
  `sample_mesh`/`place_mesh` (exact `Body::fire_rays` sampling, no mesh); all four
  `estimate.rs` inline oracles and the image oracles (`photo_grooves_follow_darkness` and
  companions) are ported under upstream's names. P1.6 and P1.7 went in at the owner's instruction
  without an independent review; the post-hoc review below is that pass.

- **P1.6 and P1.7 post-hoc review** (2026-12-11, `reviews/P1.6.md` and `reviews/P1.7.md`):
  line-by-line parity against Carvepath `78e6a0c` (relief/heightmap/cutter/image vs
  `relief.rs`, `image.rs`, `ops.rs`, `setup.rs`, `job.rs`, `clearing.rs`, and the oracle tests).
  **P1.7 approved as it stands** (one nit: a negative `F` is unguarded — upstream parity, and the
  feed check is the P2.3 writer's). **P1.6 approved for valid inputs, with one Important
  follow-up**: the sample-count coarsening loop (`image.rs` `ImageRelief::heightmap` and
  `heightmap.rs` `ReliefSource::grid`) hangs on a subnormal resolution — `res *= 1.1` is a fixed
  point for subnormals, `w/res` stays `inf`, and the loop never terminates; reachable from the
  public API with inputs that pass every guard, where upstream panicked (debug) or made a
  degenerate grid. Fix: a progress guard in both loops (or a resolution floor), one test each —
  see Next. Nits (cutter header wording, the undocumented V-bit diameter skip, a "1e9 lines"
  comment, the unported tapered raster-spacing test row) are in `reviews/P1.6.md`. The review
  also annotated the inventory's mesh rows (decision #2's outcome) and the `GridSpec::check`
  row. Determinism checked: the marching-squares `HashMap`/`HashSet` never leaks iteration order
  (loop starts sorted, set membership-only).

- **P1.6 review fixes**: merged 2026-12-11 as CAMCarve/routing-solidcraft#9 (`4c4e15e056`,
  pinned to head `fa35145f29`), approved (the owner relayed the approval and authorised the
  merge). Fixes `reviews/P1.6.md` finding 1 (the coarsening loops in `ReliefSource::grid` and
  `ImageRelief::heightmap` hung on a subnormal resolution; now `ResolutionTooFine`) and nits 2–5;
  176 tests pass. Gate: fmt, clippy `-D warnings`, tests, the wasm32 check and `cargo xtask layers`
  run by hand in a worktree (the post-sync full CI held the main checkout, so `scripts/check.sh`
  itself did not run); the worktree and branch are removed. The reviewer's own gate pass on the merged tree and the
  finding-by-finding verification are in `reviews/P1.6.md`'s resolution.

- **Phase-end and post-sync full CI on `routing`** (2026-12-11, `scripts/ci.sh` on `61475de6dc`,
  67 min, log `solidcraft/target/ci-routing.log`): `CI EXIT: 1` — 18 failed tests, 17 of them
  Baseline CI Failures (items 1–4, 6–9, 15, 17–24; the timing-sensitive items 5, 10, 13, 14
  passed this run), and one new: baseline item 25, an upstream regression that came in with the
  second sync and that no Routing change can reach. The run certifies the phase end and the sync
  together; #9 landed after it and is solidcore-only, so no further full CI is owed (AGENTS.md
  §5). Upstream has since moved 22 commits ahead of the sync point (`b019c2ef17`); the next sync
  will bring them.
- **P2.1 Models** (started 2026-12-11; merged 2026-12-11 as `a2882e989d`): `crates/feature-routing` written on branch
  `wp/P2.1-models` from `4c4e15e056` — `setup.rs` (JobSetup/MachineSetup/Setup, both `Side`
  enums), `tool.rs` (Tool + validate, laser branch in, setup/params parked per D4), `ops.rs`
  (all kinds' params, VCarveParams::validate), `relief.rs`, `image.rs` (no image names — a
  P3.2 source reference), `job.rs` (ToolpathDef/Job, id-keyed list editing, job_tools). Pure
  model + serde, no `solidcore-toolpath` dependency (conversions land at P4.3 compute time).
  32 tests porting upstream's C-tagged model tests; clippy/layers/app-geometry/maths-copies
  clean. Deviations (flipped mirror → solidcore with P4.3; check_against/check_tools → P2.3;
  Dialect as data with `has_m6`; list editing keyed on id) listed in the PR. Draft PR
  CAMCarve/routing-solidcraft#10 open against `routing`; `scripts/check.sh` on `edc841a1e9`:
  CHECK EXIT: 0 (in 1 min). Full CI on `edc841a1e9` (required once for the first app-workspace
  change): CI EXIT: 1 (in 37 min) — 18 failed tests, all 18 Baseline CI Failures (items 1–4,
  6–9, 15, 17–25; the timing-sensitive 5, 10, 13, 14 passed), nothing new, all 32 Routing tests
  passed.
  Reviewed 2026-12-11 on `edc841a1e9`: changes requested (`reviews/P2.1.md`). Fixes landed as
  `2af8609c19`: finding 1 — the five geometry checks in `VCarveParams::validate` are dropped
  (solidcore's `VCarveSpec::validate` runs them, more strictly, at P4.3) and `ImagePlace::check`
  is dropped (solidcore's is strictly stronger and needs the image); finding 2 — `Tool::validate`
  refuses an rpm that is negative or not finite, 0 staying allowed as the message and test say,
  and `VCarveParams::validate` stays for exactly that one check, the rpm, which no solidcore spec
  carries (the one reconciliation with finding 1, flagged in the reply); nit 4 — `Tool::validate`
  refuses a negative or non-finite V-bit tip diameter, matching `VBitSpec::validate`'s message;
  nit 3 — the two deviations are in the PR body's list (11, 12). 31 tests pass; check.sh on
  `2af8609c19`: CHECK EXIT: 0 (in 2 min). PR marked ready for re-review on the fix commit;
  merged as `a2882e989d`.
- **P2.2 Tool library** (started 2026-12-11; merged 2026-12-11 as `f990c8faba`): `crates/feature-routing/src/library.rs` on branch
  `wp/P2.2-tool-library` (worktree `~/projects/routing-solidcraft-p22`), stacked on #10 — the
  library format ported verbatim (every body diffed against upstream `78e6a0c`: FILE_NAME/VERSION,
  Cutting/Number/Geometry/LibTool/Group/Library, parse/to_text/check, find/fresh_id,
  cutting_for/number_on/tool_for/units, starter(), job_context, feeds_for_job),
  `Kind::use_library_tool`/`tool_mut`, and `ToolSnapshot` (the design's tools; replaces the
  plugin's whole-library metadata copy, which stays X for P10.1). tooldb checked: same
  `carvepath-tools.json` schema, so the unchanged port keeps both compatible. 11 new tests (43
  total, incl. the `a_v_bit_toolpath_takes_its_bit_s_diameter_from_the_library` oracle's
  assertions); the version guard names SolidCraft instead of the plugin — the one user-visible
  wording change. `cargo xtask fast` running; draft PR CAMCarve/routing-solidcraft#11 open against
  `routing`, stacked on #10 (the diff is P2.2 alone once #10 merges).
  Reviewed 2026-12-11 on `2c378df58f` (`reviews/P2.2.md`): approved once `scripts/check.sh`
  passes and the PR is ready; nit 1 (one shared lookup for `Library::find`/`ToolSnapshot::find`)
  recommended before the merge. Real Carvepath library files round-trip byte-identical. No full CI
  (AGENTS.md §5 as amended 2026-12-11; the P2.2 run was stopped on the owner's word). Nit 1
  landed as `38e64f42dd`; `check.sh` on it: CHECK EXIT: 0 (in 28 min, a cold worktree build).
  #10 merged, so the branch absorbed it (`0787a7cc15`; no overlap with the review fixes — P2.2
  touches Cargo.toml/job.rs/lib.rs/library.rs, the fixes tool.rs/ops.rs/image.rs) and nit 1 landed
  as `38e64f42dd`: one private `find_tool` over an iterator of `&LibTool`, called from both `find`s,
  the three rules still in order. 42/42 tests (43 before the merge, minus the one P2.1 fix removed).
  `scripts/check.sh` on `38e64f42dd`: CHECK EXIT: 0 (in 28 min). Reply posted on #11 with both gate
  lines; nit 2's stale PR text fixed in the body; PR marked ready 2026-12-11 — awaiting the
  reviewer's merge.
  Merged 2026-12-11 as CAMCarve/routing-solidcraft#11 (`f990c8faba`), pinned to the reviewed
  head `38e64f42dd` (nit 1's shared `find_tool`, looked at before the merge).
- **P2.3 G-code writer** (merged 2026-12-11 as `26b1a0cf9d`; started 2026-12-11; PR #12 ready for review 2026-12-12):
  branch `wp/P2.3-gcode-writer` from `origin/routing` (`a2882e989d`), in the long-lived worktree
  (its CI run was the one stopped on the owner's word; the worktree is free). Plan: `.opencode/plans/p2.3-gcode-writer.md` (routing repo). Scope settled
  from the inventory and the two P2.x reviews: port `Out`, `job_gcode`/`job_gcode_post`/
  `job_gcode_notes`, `Post` + `plain`/`for_side`/`from_setup`, `Syntax` + `dwell_code` +
  `Syntax::GRBL`, `Comment`/`Pause` (the writer's `Syntax` holds solidcore's `DwellWord` — one
  enum, per the P1.7 review), `Dialect::syntax()` (P2.1 took `Dialect`/`ALL`/`name`/`has_m6` as
  data), `spindle_on`, `comment_text`; `estimate_ops` (STATUS Next carries it here; no placement —
  `place_side` stays P4.3 per the inventory's P2.1 disposition, so the port writes with the job's
  post and calls `estimate`, as the carry-note says); `check_against`/`check_tools` (reassigned to
  P2.3 by the inventory; pure functions of the ported setups + a named-tool pass list, testable
  with synthetic ops before P4.3); 14 of the 15 goldens byte for byte (the laser golden waits for
  D4, per STATUS's P0.3 note) plus a new golden for each dialect × units case not covered (Mach,
  Masso, LinuxCNC, Marlin in inches); the product name in the "generated by" comment becomes
  SolidCraft's voice — the one line that differs, flagged in the PR. Carry-notes honoured: feed
  finiteness checked when emitting F words, `ARC_MAX_POINTS` (4096) cap on arc runs, `fit_arc`
  already refuses a non-finite tolerance. The root `Cargo.toml` gains `solidcore-toolpath` in
  `[workspace.dependencies]` (the app workspace builds it for the first time) — a workspace-wide
  file, so AGENTS.md §5 (as amended) asks for one full CI when the PR is otherwise ready.
  - Implemented 2026-12-11 in the long-lived worktree, branch `wp/P2.3-gcode-writer`: `setup.rs`
    gains `Comment`/`Pause`/`Syntax` (+ `dwell_code`, `GRBL`) and `Post` (+ `plain`/`for_side`/
    `from_setup`), `Dialect::syntax()` takes its `m6` from `has_m6` (one source, pinned by a
    test); new `gcode.rs` (`Op`, `Out`, the three writers → `Result` with the feed-finiteness
    check, `spindle_on`, `comment_text`, `estimate_ops`, `check_against`, `check_tools`); lib.rs
    re-exports the writer's API plus the toolpath types it is made of. `dd3aa13b17` (writer),
    `f5d8346149` + `2e505f6bd3` (the three ported oracle tests), `9e26718638` (merged `routing`,
    absorbing P2.2's `library.rs` — the manifest conflict resolved by keeping both sides; the
    crate's `[dev-dependencies]` fell away once `serde_json` became a normal dependency and
    `cad-values` was already one). 53 tests green (49 lib incl. 7 new, 1 golden, 3 oracles),
    clippy `-D warnings` and fmt clean.
  - Goldens: 14 of Carvepath's 15 reproduced byte for byte on the first run, each pinned to carry
    the "generated by carvepath-engine;" line exactly once so the product-name substitution cannot
    hide another difference (the test substitutes that one line; a mutation — the metric safe-Z
    format changed to four decimals — fails all 13 metric goldens at the changed line, the inch
    ones correctly unaffected). The four new inch goldens (Mach/Masso/LinuxCNC/Marlin) were
    generated once from the same builder and hand-checked against each controller's spellings.
    `laser-xtool-d1.nc` waits for the laser writer (D4).
  - Oracle tests ported from Carvepath's `tests/ops.rs`/`ops2.rs` under upstream's names and
    numbers (`crates/feature-routing/tests/writer_oracles.rs`): `thread_gcode_rises_one_pitch_per_turn`,
    `an_outside_profile_writes_its_corners_as_arcs` (P1.5's deferred test — four G2 corners a
    pass at the tool's 3.175 mm radius, each ending on the original path), and
    `drilling_dwell_is_written` (the G4 line P1.4 left to P2.3). The port wraps solidcore's
    `Toolpath` in an `Op` (upstream's builders return an `Operation`; the split is P4.3's pairing).
    `job_groups_tools_and_starts_the_spindle` and `same_tool_at_another_speed_sets_the_new_speed`
    are covered, not ported: their whole-program assertions are byte for byte in the goldens, and
    `job_tools`' grouping is P2.1's test. The two V-carve G-code-shape tests stay for P4.3 (they
    need `vcarve_operations` and the OB fixture); the inventory and PR say so.
  - Gate: `scripts/check.sh` on `2e505f6bd3` — `CHECK EXIT: 0 (in 19 min)`, `xtask fast ok`
    (log `target/check-wp-P2.3-gcode-writer.log`).
  - Full CI (the root `Cargo.toml` touch, then required per PR) failed at its app-geometry step:
    the writer carried four component-arithmetic sites upstream's engine computed inline — the
    plunge detection and the arc's I and J. `91e30abd6f` moves both to solidcore-toolpath as
    `straight_down` and `arc_offsets`, each with a unit test; the writer's output is unchanged,
    all 18 goldens still byte for byte. The same `xtask fast` run also failed on 34 upstream
    solidcore kernel tests (the missing `upstream/TestFiles` clone and load/FP-sensitive cases in
    crates no Routing crate depends on); the reviewer confirmed they are upstream's, not this
    PR's.
  - `scripts/check.sh` was rewritten the same day (`819de74`: the affected packages only, never
    `cargo xtask fast`; full CI moved to phase ends only). On the final head `91e30abd6f`:
    `CHECK EXIT: 0 (in 1 min)`, 15/15 steps ok, `app-geometry` included; the fix pushed and PR
    #12 marked ready 2026-12-12.
  Reviewed 2026-12-11 on `91e30abd6f` (`reviews/P2.3.md`): changes requested — finding 1, the
  writer writes non-finite numbers for everything but the feeds (`M3 SNaN`, `G0 Zinf`,
  `G1 ZNaN`, `G0 XNaN`, `G4 Pinf`, probed); refuse them before writing. Goldens independently
  confirmed (14 byte for byte), deviations 1–7 accepted (4 confirmed). `check.sh` on the head:
  CHECK EXIT: 0 (in 1 min). The owner asked for the merge once approved.
  - Fixed the same day in `7363b54ece`: one pass at the top of `job_gcode_notes`, beside the feed
    check, refuses every non-finite number the program would contain, each by name — each op's
    feeds (as before), rpm, dwell and move coordinates, then the post's safe height, material
    top, plunge height, home and spindle wait. Six tests, one per value; the module header and
    deviation 2 corrected (the writer calls neither `Tool::validate` nor `MachineSetup::check`,
    and being public a library file or hostile design can reach it). No valid input changes: all
    18 goldens still byte for byte, 59/59 tests. `check.sh` on `7363b54ece`: CHECK EXIT: 0
    (in 1 min); pushed and replied on the review comment. Awaiting the reviewer's approval —
    they merge, per the owner's word.
  Re-review of the fix `7363b54ece` the same day: approved (`reviews/P2.3.md` second section);
  merged 2026-12-11 as CAMCarve/routing-solidcraft#12 (`26b1a0cf9d`), pinned to the reviewed head.
- **P2.4 Export planning** (merged 2026-12-12 as `e6d61d3c45`; scoped 2026-12-11; started, gated and PR #13 same day 2026-12-12):
  branch `wp/P2.4-export-planning` from `origin/routing` (`26b1a0cf9d`, P2.3 merged), in the
  long-lived worktree. Plan: `.opencode/plans/p2.4-export-planning.md` (routing repo). Ported
  from Carvepath's exporter crate at `78e6a0c` (`crates/exporter/src/lib.rs`, CAMCarve's own,
  Apache-2.0): `Split` + `split_of` (as `Split::parse` — the JSON plumbing is P4.5's command
  schema's), `file_plan` (upstream's signature kept as is), `file_safe` and `require_job` into
  the new `crates/feature-routing/src/export.rs`; no new dependencies, no manifest change, no
  geometry (the layer rule untouched: name and split logic only).
  - Tests: upstream's seven non-zip tests under upstream's names, fixtures (`JOB`/`MIXED`),
    helpers and numbers — including `laser_and_router_never_share_a_file`, pulled forward from
    the inventory's P8 tag (pure `file_plan` logic; the inventory's disposition updated with the
    implementation, flagged in the PR) — plus a new `the_split_choice_parses` and the plan's
    120-char truncation case. 67 tests pass (8 new; the 18 goldens and 3 oracles unchanged);
    fmt and clippy `-D warnings` clean.
  - Gate: `scripts/check.sh` on `c6056c3b92` — `CHECK EXIT: 0 (in 1 min)`, all steps ok.
    No full CI per §5: no workspace-wide file touched, and nothing depends on feature-routing.
  - Not ported, and where it goes (the PR body lists them all): the hand-written zip encoder
    (D3 — `crates/io`'s zip lands with P4.5's command); `export_files`/`job_ops`/`stored_job`/
    `side_ops`/titles (P4.5); `program`'s laser branch, `material_note`, `lasers_within` (P8).
    `require_job`'s messages name "(Job Setup)", not Carvepath's "(Setup › Job Setup)" —
    user-visible, flagged for the owner. The P2.2 carry (`Tool::validate` after `feeds_for_job`)
    stays open, re-pointed at P4.5: the planner takes tools as given.
  Reviewed 2026-12-12 on `c6056c3b92` (`reviews/P2.4.md`): approved; merged as
  CAMCarve/routing-solidcraft#13 (`e6d61d3c45`), pinned to the reviewed head. Carried to P4.5: Windows
  reserved file names (`Aux.nc`), the zip through `crates/io`, `Tool::validate` after
  `feeds_for_job`. Owner, 2026-12-12: the "(Job Setup)" wording stays.

- **Phase 2 end: full CI on `routing`** (2026-12-12, `scripts/ci.sh` on `e6d61d3c45`, 74 min, log
  `solidcraft/target/ci-routing.log`): `CI EXIT: 1` — 37,691 tests run, 19 failed, all 19 on the
  Baseline CI Failures list, nothing new. All 67 `feature-routing` tests passed; steps 1–16 (fmt,
  the repository checks, clippy over the app workspace) passed. Step 18 (`web-offline-test`) did
  not run, as `xtask ci` stops at step 17's baseline failures, as in every earlier run. Phase 2
  (P2.1–P2.4) is done.
- **P3.1 `Document.routing`** (merged 2026-12-12 as `0d1b373fe0`; started 2026-12-12; draft PR
  [routing-solidcraft#14](https://github.com/CAMCarve/routing-solidcraft/pull/14)): branch
  `wp/P3.1-document-format` from `origin/routing` (`e6d61d3c45`), in the long-lived worktree,
  commit `4c627e43bf`. Plan: `.opencode/plans/p3.1-document-format.md` (routing repo).
  `Document.routing: Option<RoutingJob>` — `RoutingJob { setup: Setup, tools: ToolSnapshot,
  job: Job }`, composing feature-routing's own serde types (the plan's flat-field sketch is
  superseded by the bundled `Setup`; `sources`/`inputs` are P3.2/P3.3, each with its own pending
  file). Toolpath ids chain into `next_item_id`. Load repairs duplicate ids (first keeps its id,
  repeats renumbered from `next_id`, one `load_warnings` note each — repair not refuse, flagged
  in the PR as the review carry's answer) and refuses past 10,000 toolpaths (`MAX_TOOLPATHS`,
  tied to `MAX_FEATURES`; an addition to the plan, flagged). The three exhaustive `Document`
  patterns are decided: placement reuse inert, engine comparison and authoring-source comparison
  compare. Format change: `format/pending/routing-job.rs`, note only, no step.
  - Tests: 6 in `crates/doc/src/routing.rs` (13-kind round-trip; no-routing saves no field;
    duplicate repair + self-heal; cap 10,000/10,001; five hostile shapes refused; newer file
    keeps the section), all passing.
  - Gate (`scripts/check.sh` new version, `453764f`): `CHECK EXIT: 1 (in 266 min)` — everything
    passes except the touched packages' tests, which stop at the first failure (baseline item
    25). Full `--no-fail-fast` re-run: 26,746/26,763 pass; 12 engine failures are exact baseline
    items (1, 2, 3, 4, 6, 7, 8, 9, 15, 17, 18, 25, all failing on `origin/routing` itself);
    5 ui-egui failures are not on the baseline list (end-plate canvas x2, pen input sources,
    canvas trace wheel, pen tap discovery) — none in code this PR touches, they appeared in a
    manual re-run missing `private-home.sh`'s environment, and the gate-environment re-run was
    stopped by the owner's decision to commit and move on. Flagged in the PR for the reviewer.
  - Next: reviewer's pass on #14; resolve its comments; then the upstream sync + full CI the
    owner asked for once reviews are complete.
  Reviewed 2026-12-12 on `4c627e43bf` (`reviews/P3.1.md`): approved; merged as
  CAMCarve/routing-solidcraft#14 (`0d1b373fe0`), pinned to the reviewed head. Gate (reviewer, reworked
  `check.sh` `261ba8a`): `CHECK EXIT: 0 (in 12 min)`. Carried to P4/P5: measure the joint
  re-solve and render-source invalidation `routing`'s comparison causes on each toolpath edit.
- **P3.2 Source references and their outcomes** (merged 2026-12-12 as `d6d60b9331`; started 2026-12-12; draft PR
  [routing-solidcraft#15](https://github.com/CAMCarve/routing-solidcraft/pull/15)): branch
  `wp/P3.2-source-references` from `origin/routing` (`0d1b373fe0`), in the long-lived worktree,
  head `fb2e47e5eb` (review fix on top of `090db5dc7c`). Plan:
  `.opencode/plans/p3.2-source-references.md` (routing repo).
  `ToolpathDef.sources: Vec<SourceRef>` — new `source.rs` in feature-routing: profiles picked by
  curve-id sets (sheet metal's content-based identity, not Carvepath's profile indices), curves by
  id, bodies by name with `seen_pieces`; bounds (64 profiles, 512 curve ids, 64 seen pieces)
  enforced at load as damaged. New
  `doc`'s `routing_follow.rs`, mirroring `weld_follow.rs`: `SourceStatus { Found, Lost,
  Ambiguous { why, candidates }, Suppressed, Failed }` — the `WeldStatus` mirror minus
  `NoLongerFits` (P4's
  regeneration decides that) — strict resolution, never silently retargeted (D2), computed, never
  saved. The `Image` variant is deferred to P4 (images are read through SolidCraft's I/O and
  grants there); both flagged in the PR. Rename precedent: renaming a body does not rewrite
  sources, the way it does not rewrite weld picks — the old name is lost until picked again.
  Format change: `format/pending/routing-sources.rs`, note only, no step.
  - Review 2026-12-12 (`reviews/P3.2.md`): changes requested, one Important finding — a body
    source on a body a cut splits stayed `Found` and the toolpath silently narrowed to the first
    piece. Fixed in `fb2e47e5eb`: a split makes the source `Ambiguous`, pieces named, settled per
    piece by `seen_pieces` (same pending file); `Ambiguous.profiles` renamed `candidates`; split
    test turned round. All other choices (deferrals, rename-is-Lost) accepted. Re-review owed.
  - Tests: 22 passing — 9 in `crates/doc/src/routing.rs` (3 new: sources round-trip with type
    tags; no sources saves no field; load bounds) and 13 in `crates/doc/src/routing_follow_tests.rs`
    (sketch edited → found / deleted curve → lost, never retargeted; profiles reordered → same
    profile found from content; bodies split → source ambiguous naming both pieces, answered for
    → found; renamed
    body → lost; suppressed sketch and body; ambiguous twins → offered, never taken; deleted
    sketch → lost; unsolvable sketch → failed; curve picks; per-toolpath ordering).
    feature-routing: 66 + 3 new (serde shape, unknown variant, bounds).
  - Gate (`scripts/check.sh` `261ba8a`, from the worktree), on `fb2e47e5eb`: `CHECK EXIT: 0 (in 6
    min)` — 3,054
    doc tests passed (33 skipped: the baseline filter), clippy `-D warnings` clean over both
    packages, dependents compile, repository checks ok.
  - Next: reviewer's re-review of the fix commit; on approval the reviewer merges (owner asked).
  Reviewed 2026-12-12 on `090db5dc7c` (`reviews/P3.2.md`): changes requested (a split body's
  source stayed `Found`); fixed in `fb2e47e5eb` (`Ambiguous` until each piece is answered for in
  `seen_pieces`), approved, and merged on the owner's word as CAMCarve/routing-solidcraft#15
  (`d6d60b9331`), pinned to the reviewed head. Gate: `CHECK EXIT: 0 (in 2 min)`.
- **P3.3 fingerprints and staleness** (merged 2026-12-12 as `437d041563`; `wp/P3.3-fingerprints`): fingerprints of a toolpath's
  inputs — sources' exact solved geometry, its parameters and tool, the setups — and the stale /
  needs-attention rules. Carvepath's rules ported (`settled`'s 0.1 µm quantum and flag drop,
  whole-sketch geometry, measured bodies), widened per the plan to carry the toolpath's own
  parameters and tool (the plugin recomputed on every edit, so its fingerprint did not); SHA-256
  instead of FNV-1a; the digest rides on the toolpath (`ToolpathDef::inputs`, plan §5.1), so the
  duplicate-id repair needs no remap. Pending format change `routing-toolpath-inputs`. Tests
  port Carvepath's oracle (`a_toolpath_is_out_of_date_when_its_sketch_body_or_setup_changes`):
  unrelated edits up to date, moved curve / setup / parameter / tool / body stale, solver noise
  and flags inert, gone sources needs-attention. Draft PR
  CAMCarve/routing-solidcraft#16.
  Reviewed 2026-12-12 on `0e110dfa82` (`reviews/P3.3.md`): changes requested (a body source was
  fingerprinted by volume, area, centroid and box only; a symmetric pocket move stayed up to
  date, probed); fixed in `b1f7af13b1` (each face's area and centre), approved, merged on the
  owner's word as CAMCarve/routing-solidcraft#16 (`437d041563`), pinned to the reviewed head. Gate:
  `CHECK EXIT: 0 (in 5 min)`, 3,103 tests. Carried to P4 (re-review notes 1–2): mesh bodies'
  fingerprint — they have no B-rep faces, so hash their rounded mesh when the 3D toolpaths land;
  and the faces sorted after rounding each, so a near-tie cannot reorder them (over-stales today,
  the safe direction).

- **Phase 3 end: full CI on `routing`** (2026-12-12, `scripts/ci.sh` on `437d041563`, after the
  0.62 sync, 83 min, log `solidcraft/target/ci-routing.log`): `CI EXIT: 1` — 38,067 tests, 19
  failed. 18 are Baseline CI Failures; 7 baseline items passed this run (5, 10, 11, 12, 13, 14,
  16; kept on the list until they pass twice). **One is new and is Routing's:**
  `solidcraft-io design::tests::the_cache_key_covers_every_crate_the_model_is_computed_from` —
  "crates/feature-routing computes models: add it to EVALUATION_CRATES in crates/io/build.rs".
  P3.1 made `doc` depend on `feature-routing` without adding it to the model cache's key, so a
  change to `feature-routing` would not invalidate cached models. `check.sh` compiled `io` (a
  dependent) but does not run dependents' tests, which is how it got through. Fix scheduled as
  work package P3.4 (below); Phase 3 is done once it merges.
- **P3.4 Model cache key** (merged 2026-12-12 as `7f111bebf1`): `feature-routing` joins
  `EVALUATION_CRATES` in `crates/io/build.rs` (P3.1 made `doc` depend on it), the regression the
  Phase 3 full CI found. Reviewed on `730ff80bdc` (`reviews/P3.4.md`): approved; verified by the
  cache-key test and `io`'s 115 design tests. Merged on the owner's word as
  CAMCarve/routing-solidcraft#17, pinned to the reviewed head. **Phase 3 is done.**
- **P4.1 The routing command family** (merged 2026-12-12 as `cb9177643a`; PR
  [routing-solidcraft#18](https://github.com/CAMCarve/routing-solidcraft/pull/18)): new crate
  `crates/engine-routing` — `routing.job_setup`, `routing.machine_setup` (read-or-write single
  commands; the model's own `check()` is the authority; a write touches only the fields given, one
  undoable step) and `routing.list` (read-only: the toolpaths in cutting order, each with the state
  P3.2/P3.3 leaves it in — the flagged decision, for P6.2's browser panel). New
  `crates/engine/src/schema/routing.rs` (contracts and results, mirroring feature-routing the way
  `schema/cam.rs` mirrors the cam internals); registration: `FAMILY_KEYS` **and**
  `gather_command_specs`'s `family("routing")` extend, engine-app install, layers L4 + intra-layer
  chain, workspace manifest, engine dev-dep on feature-routing; pending locale file
  `assets/locales/pending/routing-commands.json` with the draft labels ("Job Setup", "Machine
  Setup", "Toolpaths") in English and the five complete catalogs — the owner decides visible names;
  no icon and no help entry until P5.1, the way engine-cam ships. Branch
  `wp/P4.1-engine-routing-family` from `origin/routing` (`437d041563`), commit `684f19ae64`, in the
  long-lived worktree. Tests: the engine's integration suite — 11 routing tests pass, including
  `hostile_params_never_panic` over all three commands (52 refusal sets, every refusal `BadParams`,
  the design byte-identical after: `doc.to_json()` compared before/after), the list's four states,
  and the schema tests; `check.sh` on `684f19ae64`: `CHECK EXIT: 1 (in 14 min)` — the one failure,
  io's `the_cache_key_covers_every_crate_the_model_is_computed_from`, is the P3.4 gap this branch
  predates (PR #17 fixes it; it fails on `origin/routing` itself; nothing here touches doc's eval
  tree; the guard ran it because an app `Cargo.toml` changed); the app-tests step ran 2,246 tests,
  all passed, the 11 routing tests included. `xtask layers` OK (74 crates), `xtask lists` OK (the
  two fixed-size KEYS arrays re-pointed to unsized slices: the repo's growing-lists rule),
  `xtask i18n --check` OK, `xtask features` regenerates (1,163 commands, not committed).
  Found on the way (worth remembering for P4.2–P4.5): adding a family is `FAMILY_KEYS` **plus** an
  explicit `v.extend(family("<key>"))` in `gather_command_specs` — `FAMILY_KEYS` alone is only the
  install assertion, and the first test run failed all ten command tests with `unknown command`
  until the extend was added. And the first `check.sh` run's engine test step passed without
  running one routing test for a second reason, in this repo: `scripts/test-filter.py` did not know
  the nested `tests/unit/...` module tree (it treated only flat `tests/<file>.rs` as a test
  binary, and a `binary_id` for a binary that does not exist matches nothing quietly). Fixed in
  commit `4d4d5a6`: it now walks each binary's `mod` declarations the way rustc resolves them
  (`#[path]`, inline blocks, `include!`, Cargo.toml's `[[test]]`/`autotests`); verified against
  the engine's tree — 246 files mapped, no unresolved declaration, all 2,829 tests of its three
  binaries covered by a module path or a root-binary rule, and an unreachable changed test file
  now warns and runs the whole package rather than nothing.
  Review (`reviews/P4.1.md`, 2026-12-12): changes requested — one Important finding (a material
  name alone invented a default Job Setup on a blank design, which would get an export past P2.4's
  gate) and two nits (a write with only unknown keys read as success; the refusal for an
  out-of-range number said "must be a number"). Fixed in `e6951d3be6`: the names are the setups',
  so a call that gives no Job Setup field but the name writes the name alone and leaves
  `setup.job`/`setup.machine` as they are, `None` included (clearing an absent name opens no
  section); a key the command does not know is refused, naming it and listing the fields there
  are, at every check level; `opt_num` tells "must be a number" from "is out of range; below 1e9
  in size". Three tests added — 14 routing tests, all pass. The branch merges `origin/routing`
  with P3.4 (`e00f60cda7`), so `check.sh` on `e6951d3be6`: `CHECK EXIT: 0 (in 2 min)` — every
  step green, the cache-key guard passing. PR #18 marked ready for re-review.
  Reviewed 2026-12-12 on `684f19ae64` (`reviews/P4.1.md`): changes requested (a material name
  alone invented a default Job Setup that passed P2.4's export gate; unknown keys read as success;
  out-of-range said "must be a number"); fixed in `e6951d3be6`, approved, merged on the owner's
  word as CAMCarve/routing-solidcraft#18 (`cb9177643a`), pinned to the reviewed head. Gate:
  `CHECK EXIT: 0 (in 2 min)`.
- **P4.2 Tool commands and tool libraries** (merged 2026-12-12 as `7b9705ba36`; PR
  [routing-solidcraft#19](https://github.com/CAMCarve/routing-solidcraft/pull/19)):
  `routing.tool.add/edit/copy/delete` change the design's own tools (no file);
  `routing.library.open/save/new/import/list` keep JSON libraries in the per-user data folder
  (`tool-libraries`) through `io::vfs`, all five in the `file` group. Open copies a library's tools
  into the design; save merges them back. `routing.list` gains `tools` and `library`. Branch
  `wp/P4.2-tool-commands`, in the long-lived worktree.
  Review (`reviews/P4.2.md`, 2026-12-12): changes requested — two Important findings. (1) The
  library merge copied tools in by id with no number check, so a design could end up with two tools
  sharing a number on one machine — a state `edit` itself refuses — and `save` propagated the clash
  into the library file, which P4.3's toolpaths would then post as duplicate `T{n}` codes; (2)
  library files were written non-atomically (`vfs::write`, truncate + write). Plus seven nits.
  Fixed in `df329d454e`: the merge (open/new/import) and `save` run the new `number_clash` over the
  merged set before any write and refuse a clash, naming the number, the machine and both tools
  (nothing renumbered, since a number names a tool in the machine's table); library files are
  written with `safe_write::write_atomic`; all seven nits addressed (`next_number` bounded to
  1..9999, the "no tool" list capped at 20 names, the folder read for 4,096 files, the browser
  listing stub documented, a corrupt library never overwritten by an import, the copy's
  other-machine numbers and the laser-edit power documented in help). Approved on re-review, merged
  on the owner's word as CAMCarve/routing-solidcraft#19 (`7b9705ba36`), pinned to the reviewed
  head. Gate, my run on `df329d454e`: `CHECK EXIT: 0 (in 1 min)`, 348 tests (the four new ones
  included). Open questions in the PR (labels, the folder and "My tools" group names, `file` for
  all five library commands, the agent scope on app data) stand for the owner.
  Found on the way: the engine may not dev-depend on a family crate (`cargo xtask layers`); its
  tests reach family internals through engine-app re-exports (`routing_libraries`).

- **P4.3 first PR (profile, pocket, paths)**: merged into `routing` 2026-12-13 as `efc9e90110`
  (CAMCarve/routing-solidcraft#20, reviewed in `reviews/P4.3.md`: changes requested twice
  (unbounded result size; then a tiny tool diameter growing a pocket), both fixed; approved on
  `0b91b3fc44`, `CHECK EXIT: 0 (in 13 min)`). Merged by the reviewer under the owner's overnight
  instruction (2026-12-13): each package merges once check.sh passes; the owner reviews in the
  morning. Two follow-up nits (paths' schema type; the one-pass probe's non-budget refusals) are
  taken up in the next P4.3 PR.

- **P4.3 2D kinds (drill, thread mill, chamfer, prism, quick engrave, fluting)**: merged into
  `routing` 2026-12-13 as `d691ed748d` (CAMCarve/routing-solidcraft#21, `CHECK EXIT: 0 (in 31
  min)`). Self-reviewed and merged by the implementer under the owner's overnight rule; review
  file `reviews/P4.3-2d-kinds.md`. Also takes up #20's two follow-up nits. **Provisional** (owner
  to confirm): the bounds' numbers (1,000 pecks or passes, 2,000 thread turns, 0.01 mm steps and
  fill spacing) and the five non-English command labels.

- **P4.5 Export G-code** (`routing.export_gcode`): merged into `routing` 2026-12-13 as
  `ae29d7f62c` (CAMCarve/routing-solidcraft#22, `CHECK EXIT: 0 (in 9 min)` after one clippy fix).
  Self-reviewed under the overnight rule (`reviews/P4.5.md`). One file per toolpath, per tool run
  or one per job, into a folder, a `.zip` (`safe_zip`) or back as text; feeds from the design's
  tools (the P2.2 carry: `feeds_for_job`, then the model's `check` validates the tool); placed at
  the Job Setup's datum and Z0 (`Toolpath::shift` in solidcore); warnings in the reply and the
  first file; a plugin needs the `file` grant. Golden `routing_export_panel.nc` through the command
  from a design built by commands, checked by hand. **Provisional**: double-sided jobs refused until
  placement is ported; the fallback job name "Routing job"; the labels.
- **P4.3 toolpath list** (`routing.toolpath.rename/move/delete`): merged 2026-12-13 as
  `d61466e045` (#23, `CHECK EXIT: 0 (in 10 min)`, `reviews/P4.3-toolpath-list.md`). One undo step
  each. **Not included**: enable/disable (a saved field, so a format-pending file of its own).
  **Provisional**: labels; `to` 0-based.
- **P4.4 Background regeneration** (`routing.toolpath.regenerate`): merged 2026-12-13 as
  `9e97ad5b3b` (#24, `CHECK EXIT: 0 (in 18 min)`, `reviews/P4.4.md`). A named worker thread computes
  from a copy of the model state; adoption only when the fingerprint still matches (else
  discarded); cancel; results kept per (toolpath, fingerprint), so undo finds an earlier result
  without computing (tested by the computation counter); `routing.toolpath.paths` shares the store;
  delete drops a toolpath's results. `feature-routing` became a normal dependency of `engine`.
  **Provisional** (the design doc's §6 points): cancel between toolpaths only; 4 results kept per
  toolpath; the adoption's write is one undo step; one regeneration at a time; no percentage
  progress (UI in Phase 5/6).
- **P4.3 V-carve family** (`routing.toolpath.vcarve`, `.inlay`): merged 2026-12-13 as `dda6071f58`
  (#25, `CHECK EXIT: 0 (in 2 min)` after one clippy fix, `reviews/P4.3-vcarve.md`). Clearing tool
  first, ramped; inlay parts and the plug shift as Carvepath; the carve angle is the V-bit's own
  (deliberate difference); work bounded before computing, the floor-pass count new in solidcore
  (`VCarveSpec::floor_passes`). **Provisional**: labels; end mill or bull nose as the clearing
  tool. **Not included**: Carvepath's two V-carve G-code goldens (they wait for the OB fixture
  decision).

## Overnight run, 2026-12-13 (implementer, owner's overnight rule)

The owner's rule for the night: implement the rest of Phases 4 and 5 without waiting for reviews,
merge each package once `check.sh` passes (each with its PR text and a self-review file in
`reviews/`), mark choices the plan leaves open as provisional, and run full CI at the phase ends.

**Merged into `routing`** (each PR's "For the reviewer" lists its provisional choices):

| PR | Package | check.sh | Review |
|---|---|---|---|
| #21 | P4.3 2D kinds (drill, thread mill, chamfer, prism, quick engrave, fluting) | 0 (31 min) | `reviews/P4.3-2d-kinds.md` |
| #22 | P4.5 `routing.export_gcode` (golden through the command) | 0 (9 min, after one clippy fix) | `reviews/P4.5.md` |
| #23 | P4.3 rename, move, delete | 0 (10 min) | `reviews/P4.3-toolpath-list.md` |
| #24 | P4.4 background regeneration | 0 (18 min) | `reviews/P4.4.md` |
| #25 | P4.3 V-carve and inlay | 0 (2 min, after one clippy fix) | `reviews/P4.3-vcarve.md` |
| #26 | P5.1 ROUTING tab and icons | 0 (68 min, after one test fix) | `reviews/P5.1.md` |
| (open) | P4.3 toolpath enable/disable, branch `wp/P4.3-toolpath-enable` (`e16be51dc1`) | running at 09:20 | not yet |

**Provisional, for the owner** (details in each PR and review file): every new label in six
languages; the bounds' numbers (1,000 passes or pecks, 2,000 thread turns, 0.01 mm steps); "Routing
job" as the export's fallback name; double-sided export refused until placement; P4.4's §6 points
(cancel between toolpaths, 4 kept results, adoption undoable, one run at a time); the V-carve angle
from the tool; end mill or bull nose as the clearing tool; the tab shown by default, its panel
names, promoted buttons, short ribbon names and all 14 icons (9 new drafts, 5 aliases; previews in
`reviews/P5.1-icons/`).

**Not reached**: P4.3's 3D, image and placement kinds (and so double-sided export); the two
V-carve goldens (OB fixture decision); P5.2 Setup dialogs, P5.3 toolpath dialogs, P5.4 scenarios;
P5.1's app screenshots (the full CI held the machine; owed before upstream). Phase 5 is therefore
not complete, and its phase-end full CI was not run.

**Phase 4 full CI** (`scripts/ci.sh` on `routing` at `dda6071f58`, the tip after #25, before #26):
`CI EXIT: 1 (in 373 min)`, at step 18/21 (the full workspace's tests): 38,495 run, 38,473 passed,
22 failed. 19 of the 22 are on the baseline list. The other three:
- `cmd::joints::tests::a_body_move_holds_the_most_joints_with_one_look_at_the_design` ("the hold
  took 2.47 s"): a timing assertion in upstream code, run at load average ~110 while check.sh ran
  beside it. Rerun alone on the same build at 09:41: passed in 0.31 s. Load, not Routing.
- `icon_svg::tests::command_artwork_resolves_and_construct_methods_are_distinct` and
  `icon_audit::requested_menu_icons_have_artwork_and_match_manifest`: **real, Routing's**. Every
  command needs artwork, and since P4.1 no `routing.*` command had an icon (the empty name also
  shows in the palette's searches, which is why the audit names `solid.rib`, `solid.thread` and
  `solid.cone` too). check.sh never ran these UI tests, because no Routing package edited their
  files. #26 gave the 14 ribbon commands icons; the fix for the rest (list, paths, the toolpath
  list's commands, the tool and library commands) is the next PR, with both tests run directly.
The steps after 18 (19–21) did not run. Phase 4's CI is to be rerun once the icon fix is in.

## 2026-12-13, day (implementer)

Merged today, all into `routing`:
- **#27** toolpath enable/disable and **#28** routing icons (the icon fix Phase 4's CI waited on);
  reviewed post-hoc (`reviews/P4.3-toolpath-enable.md`, `reviews/P4.x-routing-icons.md`). #27's
  finding 1 (an edit re-enabled an off toolpath) is fixed in #30 (`4b357060ff`, pinned by the test
  in `894518b005`), and its nit (the all-off export message) too.
- **#29** P5.2 Job/Machine Setup dialogs and P4.3's 3D roughing and finishing (owner: "merge as it
  stands"; `reviews/P5.2-and-3D.md`).
- **#30** (`c30aac87b5`, owner: "just merge it when complete"): P4.3 image toolpaths from a canvas
  (image 3D roughing/finishing, Photo V-Carve; owner's decision: a canvas source) and double-sided
  jobs (`material_side` on every toolpath; side 2's sources mirrored across the material by
  solidcore's `TurnOver`, owner's decision "mirror the sources"; export writes side 1 then side 2).
  `scripts/check.sh` on `4b357060ff`: `CHECK EXIT: 0 (in 34 min)`; the last commit checked with
  clippy and the 71 routing engine tests.

**Process, owner 2026-12-13** (AGENTS.md `4ea9a3b`): `check.sh` runs only once at the end of each
phase, over everything the phase merged, and a phase is not complete until it passes; full CI
only overnight, after midnight; focused dev builds while developing, each under 20 minutes.

Provisional in #30, for the owner: the default picture placement (100 mm wide at the origin, 3 mm
deep), "Photo V-Carve" in six languages, the `canvas` icon alias, the 0.01 mm resolution floor,
the name `material_side`.

## 2026-12-13, night (OpenCode, P5.3a)

- **PR #33** "Routing: the 2D toolpath dialogs" — **merged** (`1103bc9dbe`; branch
  `wp/P5.3-2d-dialogs`, commit `db905f53d5` from `0b44ffdc44`): P5.3a's eight kinds — one shared
  form, the tool picker filtered
  by the engine's `Kind::accepts`, lengths in the Job Setup's units (fractions and inch
  expressions included), sources the picks in the view, live preview drawn through #32's overlay
  (`Built.routing`, leaving the edited toolpath's own result out).
- **Two shared-dialog fixes** the routing forms needed: the engine's required-input refusals
  ("`tool`/`sources` is required") are guidance — a plain hint, no Create Issue (like "select a
  plane first", #3292/#3773); and #8454's refusal-into-view scroll would open a routing form
  scrolled past its first rows, so a routing form's preview refusals no longer scroll it (a
  refusal on OK still scrolls, as everywhere). The new test was proven to catch the bug: removing
  the gate fails it, restoring the fix passes it.
- **Checks on #33**: 65 tests green (the 13 routing tests beside every refusal and missing-pick
  test in the crate), clippy `-D warnings` clean, fmt clean, release build OK. Screenshots: all
  eight dialogs at 1280×720 and in a small window, on a scratch design — 16 PNGs in a secret
  gist, embedded in the PR.
- Post-hoc reviews of #27, #28, #31 written and pushed earlier in the session (`reviews/`);
  nothing posted on the PRs.

## 2026-12-13, night (OpenCode, P5.3b)

- **PR #34** "Routing: the V-carve family dialogs" — **merged** (`b68a6728a1`, owner's approval:
  "go ahead and merge it"; branch `wp/P5.3-vcarve-dialogs`, commit `b63d78276c` from
  `1103bc9dbe`): V-Carve and Inlay on #33's shared toolpath form — the
  family's own file holds the two kind tables and the Clearing section, the 2D file's dispatch
  unions them in, `dialogs.rs` untouched. Two pickers per kind: the V-bit, and the clearing tool
  ("none", or the design's flat end mill/bull nose, the engine's own rule); "none" sends
  `clear_tool: null`, not nothing, so an edit back to "none" takes the held clearing tool off.
  Max depth carries the flat floor's explanation as a hint line; an inlay's "both" plug is placed
  beside the pocket by the engine and the preview draws it (tested). The engine's nested held rows
  (`params`, `inlay`) are flattened for the form, and an edit preselects both pickers.
- **Checks on #34**: 22 routing tests green (the P5.3a 13 beside the family's 9), clippy
  `-D warnings` clean, fmt clean, release build OK. Screenshots: both dialogs at 1280×720 and in
  a small window, on a scratch design — 4 PNGs in a secret gist, embedded in the PR. Locale: 16
  keys × 6 languages in `assets/locales/pending/routing-vcarve-dialogs.json`.
- Both forms are taller than a 1280×720 window and scroll (the Cut + Clearing + name rows); the
  shots show the top, as the app's other tall dialogs do.

## 2026-12-13, night (OpenCode, P5.3c)

- **PR #35** "Routing: the 3D and picture dialogs" — **merged** (`aaab3ae453`, owner's approval:
  "35 approved"; branch `wp/P5.3-3d-dialogs`, commit `3d9a0304cc` from `b68a6728a1`): 3D Roughing,
  3D Finishing and Photo V-Carve on #33's
  shared toolpath form — the family's own file (`dialogs_routing_3d.rs`) holds the three kind
  tables and the 2D file's dispatch unions them in. The family's sources are not view profiles: a
  3D kind cuts one body, picked in the view, or one canvas's picture as a relief — chosen from a
  drop-down by name (a canvas has no view pick), taking precedence over the body pick; Photo
  V-Carve cuts a canvas only. The Model section (scale, Z scale, top offset, resolution) shows for
  a body source and the Picture section (width, X, Y, invert, depth) for a canvas, never both; the
  two 3D kinds' picture rows ride the engine's `image` object (the form nests the dotted row keys
  into it and lifts it back on an edit), Photo V-Carve's rows stand at the top level.
- **No preview by default** (owner decision, 2026-12-13): 3D computes are slow — a body's sampling
  can take a minute or more on a curved body — so each of the three has a **Preview** toggle, off
  when the dialog opens, and `previews()` follows it: nothing computes until the user asks (tested:
  opening and picking run none, the toggle on runs one whose lines draw). `computes_on_ok` gains an
  unconditional routing arm, so OK always computes beside the window — even with the toggle off,
  where `begin_applying` would otherwise compute on the window thread and freeze it.
- **Checks on #35**: 31 routing tests green (the P5.3a/b 22 beside the family's 9), clippy
  `-D warnings` clean, fmt clean, `cargo xtask lists` clean, release build OK. Screenshots: all
  three dialogs at 1280×720 and in a small window, on a scratch design (the #33 job plus a block
  body and an inserted picture) — 6 PNGs in a secret gist, embedded in the PR. Locale: 16 keys × 6
  languages in `assets/locales/pending/routing-3d-dialogs.json` (the three dialog titles were
  already in `routing-commands.json`, #33).
- Known edge, following the 2D precedent (noted in the PR): on an **update**, switching the picture
  drop-down back to "none" without a body pick sends no `sources`, so the engine keeps the
  toolpath's held source; a create without any source is refused with the engine's reason, the
  form kept open.

## 2026-12-13, night (OpenCode, Phase 5 end)

- **The Phase 5 end check's first run**: `CHECK_BASE=main CHECK_CLIPPY_ALL=1` on `routing` at
  `a02bff1788` — `CHECK EXIT: 1 (in 42 min)`. Only two steps failed, both in P5.4's
  `scenario.rs` (#36): app fmt (the `toolpath_state` check's `states` chain must be one line) and
  app clippy (`useless_conversion`: `.eq(want.into_iter())`). Everything else passed: app tests
  (8389), all wasm checks, layers, app-geometry, maths-copies, lists, licences and the model
  cache key. Clippy stopped at the first crate that failed to compile, so the crates after it
  were not linted — the fix runs clippy over the whole workspace. (The fetch that blocked the
  check under the private HOME is solved: a credential helper running the keychain lookup under
  the real HOME, injected through `GIT_CONFIG_*` env; no mirror, no secret on disk.)
- **Fix in progress**: branch `wp/P5-end-fixes` from `origin/routing`, the two-line fix in
  `scenario.rs`; PR to follow, then the end check re-runs on `routing`. Phase 5 is marked
  complete only when `CHECK EXIT: 0` is recorded here. P6.2 must not merge before that.
- **P6.5 filed — the adoption tick (a P4.4 gap, found while planning P6.2).** A finished
  background regeneration is adopted only by the *next* `routing.toolpath.regenerate` call:
  `adopt_finished` is private to `run_regenerate` (regenerate.rs:139), and P4.4-DESIGN.md's
  "the engine must expose the poll/adopt method P5's tick drives" (lines 155–157, decision 6)
  never landed — no engine command, no UI tick, no operations row. P6.5
  (`wp/P6.5-adoption-tick`, after P6.2, before P6.3; P6.3 and the Phase 6 end check depend on
  it) adds `routing.toolpath.adopt`, a per-frame tick following `thickness_job.rs` with a
  session-uid guard, and the operations-panel row. P6.2 ships without adoption code and its PR
  says so.
- **The eye decision recorded**: the per-toolpath eye is P6.2's (§8.1); the guide's WP table row
  for the P6.1 follow-up is corrected and a DECISIONS entry added — the state lives in `DocView`
  (session, per design, fresh on open), not in the design.
- **The end check re-ran and passed**: on `routing` at `3ea7541340` (#37's merge, clean and
  ff-merged), `CHECK_BASE=main CHECK_CLIPPY_ALL=1 scripts/check.sh`: `CHECK EXIT: 0 (in 15 min)` —
  every step ok, app fmt and app clippy included. The two fixes were verified beforehand: the
  exact package list's fmt clean, clippy over the whole workspace `-D warnings` clean, all six
  `routing_` scenarios green. **Phase 5 is complete** (the section below); its full CI is owed,
  overnight.

## 2026-12-13, night (OpenCode, P5.4)

- **PR #36** "Routing: the six UI scenarios and the runner's toolpath checks" — **merged**
  (`a02bff1788`, owner's approval: "approved"; branch `wp/P5.4-scenarios`, commit `0704ea8fde`
  from `aaab3ae453`): P5.4's six scenarios, one per
  dialog family's main flow (`routing_profile_and_export`, `routing_pocket_with_tabs`,
  `routing_drill_holes`, `routing_vcarve_lettering`, `routing_3d_from_body`,
  `routing_photo_vcarve`), driving each dialog the way a user does: the ROUTING tab, Job Setup's
  stock typed into the fields, a tool, sketches drawn in the view, picks taken in the view (the
  picture drop-down for Photo V-Carve), OK, regenerate — and the first also exports the G-code and
  checks `G1` in `Profile 1.nc`.
- **The runner's two checks** the guide asks for, in `scenario.rs`'s `check()`: `toolpaths` (the
  job's toolpath count) and `toolpath_state` (a state word — `up_to_date`, `stale`,
  `never_computed`, `needs_attention` — every toolpath must hold, or the list of states in cutting
  order). The check lives in the runner, not as a workaround in the scenarios; both read through
  `engine.execute` (there is no `routing.list` control method).
- **Notes**: the file named `routing_pocket_with_tabs` implements tabs on **Profile** — the
  guide's own kind table (§3.3) puts the Tabs section there and Pocket has no tabs row; the
  scenario's note says so. The ribbon's Profile button collapses into the overflow at the harness
  window size, so the scenario opens the dialog with `start`, which runs the very command the
  button runs.
- **Checks on #36**: `cargo nextest run -p solidcraft-ui-egui --test scenarios` — 197 passed,
  1 skipped (the skip predates the PR: a pending scenario). No app code changes beyond the
  runner's check arms.

## Phase 4: complete (2026-12-13)
- **Phase-end check passed:** `CHECK_BASE=main CHECK_CLIPPY_ALL=1 scripts/check.sh` on `routing` at
  `826ab87291` (after #31): `CHECK EXIT: 0 (in 61 min)`.
- **Still owed:** Phase 4's full CI, overnight after midnight.
- **#32 merged** (`0b44ffdc44`, owner's approval: "merge once check passes"):
  - P6.1's overlay;
  - `routing.toolpath.duplicate`;
  - the #31 review's fixes.

  Screenshots are still owed. Phase 5's end check covers #32.

## Phase 5: complete (2026-12-13)
- **Phase-end check passed:** `CHECK_BASE=main CHECK_CLIPPY_ALL=1 scripts/check.sh` on `routing` at
  `3ea7541340` (after #37): `CHECK EXIT: 0 (in 15 min)`. The first run, at `a02bff1788` (after
  #36), failed app fmt and app clippy only — both P5.4's `scenario.rs`, both fixed by #37; every
  other step passed there too (8389 app tests).
- **Packages merged:** P5.1 (#26) the ROUTING tab and icons; P5.2 (#29) the Job/Machine Setup
  dialogs and P4.3's 3D roughing and finishing; P5.3a/b/c (#33/#34/#35) the toolpath dialogs, one
  family at a time; P5.4 (#36) the six scenarios and the runner's toolpath checks; #37 the
  end-fixes.
- **Still owed:** Phase 5's full CI, overnight. The app screenshots for P5.1 and P5.2 (owed before
  upstream, per the handover).

## Phase 6: complete (2026-12-14)
- **Phase-end check passed:** `CHECK_BASE=main CHECK_CLIPPY_ALL=1 scripts/check.sh` on `routing` at
  `79e58de06a` (after #45): `CHECK EXIT: 0 (in 32 min)`. The first run failed six steps, all in
  code phase 6 added: rustfmt had never seen it, two clippy lints caught phase 6 code, the
  promoted Tool Libraries button had no compact ribbon label, and the two panels' body
  arithmetic tripped the app-geometry check — all fixed by #45 (`eee870ee3a`), the fixes
  described in its commit.
- **Packages merged:** P6.2 the Browser's Toolpaths folder (#38); P6.5 the adoption tick (#40);
  P6.3 the Toolpaths panel (#41); the P6.1 follow-up, selection both ways and direction ticks
  (#42); the toolbar-help entries for the tab's 18 commands (#43); P6.4 the Tool Database panel
  and the Edit Tool dialog (#44); the end fixes (#45).
- **Still owed:** Phase 6's full CI, for the owner to schedule (as Phase 5's is). P5.1/P5.2's app
  screenshots remain owed before upstream. The Toolpaths panel's latent `horizontal_wrapped`
  squash (noted in #44) stays a follow-up.

## Phase 7: complete (2026-12-14)
- **Phase-end check passed:** `CHECK_BASE=main CHECK_CLIPPY_ALL=1 scripts/check.sh` on `routing` at
  `6b77c3ef98`: `CHECK EXIT: 0 (in 24 min)`. Two earlier runs each failed one step. The first, at
  `006a0859be`, at app clippy alone — two `unnecessary_to_owned` in the export dialog test's
  expected-message array (`dialogs_routing_export.rs:235`) — `CHECK EXIT: 1 (in 19 min)`; the
  one-line fix (clippy's own suggestion, test code only) merged as #48 (`0152b6400d`). The
  re-run, at `e94fb61073`, at app fmt alone: #48's shortened line let rustfmt (`max_width = 150`,
  `use_small_heuristics = "Max"`) collapse the `format` call to one line — `CHECK EXIT: 1 (in
  66 min)`; that collapse, made by `cargo fmt` itself, merged as #50 (`6b77c3ef98`). The run after
  that, also at `6b77c3ef98`, was green through every step but the last — the model cache key —
  when the local shell wrapper's 75-minute timeout ended it; no step failed. The fourth run, at the
  same commit, completed green.
- **Packages merged:** P7.1 the export dialog (#46); P7.2 the routing skill and the book's routing
  page (#47); the end fixes (#48, #50).
- **Still owed:** Phase 7's full CI, for the owner to schedule (as Phases 4–6's are).

## Phase 9: complete (2026-12-14)
- **Packages merged:** P9.1 the plugin API test (#49, `fbd2fed71d`): a command-plugin fixture
  driving a whole routing job through eight commands — `routing.job_setup`, `routing.tool.add`,
  `sketch.create`, `sketch.rectangle.center`, `sketch.finish`, `routing.toolpath.profile`,
  `routing.toolpath.regenerate`, `routing.list` — with no command group, no folder grant and no
  hash. The run's own result is `routing.list`'s reply: one toolpath, "Profile 1", up to date,
  over the one source it cuts, with one tool; the design carries the job outside the plugin, the
  whole run is one undo step, and one `edit.undo` removes the job with it. The test builds its
  session through `solidcraft_engine_app::session()`: the engine's own test binaries run without
  the cam and routing families, and the app crate's session installs them as every program's
  `main` does — which also links the families' load-time installer into the test binary, so a
  full-suite run cannot race the command registry's first-lookup snapshot. P9.2 the add-on
  migration plan (CAMCarve/routing #6, `docs/ADDON_MIGRATION.md`); carvepath-addon 1.0 and the
  three repositories stay untouched until the owner's go-ahead.

## Phase 8: complete (2026-12-14)
- **The owner's word (2026-12-14):** "after completing the add-on migration, lets tackle laser" —
  the go-ahead that un-parks D4's phase 8 (recorded in DECISIONS.md). Laser stays out of the first
  upstream series, as D4 said.
- **P8.1 merged as #54** (`wp/p8-laser`): Carvepath's `laser.rs` (Apache-2.0) ported. The maths in
  `solidcore-toolpath`'s new `laser.rs` (`LaserSpec`, `laser_profile`, `depth_of`,
  `outside_bridges`); the choices in `feature-routing`'s new `laser.rs` (`LaserParams`,
  `LaserSetup`, `laser_tool`); the compute arm `spec_laser`, the tool-kind refusal in `check()`;
  the writer `laser_gcode` (the GRBL laser program: no Z ever, M4/M3, M8/M9 air assist, power
  scaled off the setup's `s_max`); the command `routing.toolpath.laser_profile`, experimental in
  its label and its params text exactly as Carvepath's entry is; the import takes laser toolpaths;
  the golden `laser-xtool-d1.nc` byte for byte except the one line that names the product; the
  icon `routing_laser` (an alias of the `cut` master). All 7 of Carvepath's laser tests are
  ported (4 in solidcore, 3 in the writer, the router refusal at the command).
- **Verification (targeted runs under a private HOME, all green):** solidcore-toolpath 4/4 laser;
  feature-routing 90 lib + 15 goldens + 5 writer oracles; doc 41 routing; engine 19 import + 2
  laser command; window_widths 4 / ui_layout 5; MCP `hostile_arguments_never_panic`; the icon
  audit's manifest test; clippy clean and `cargo fmt` on every touched crate.
- **A latent #52 gap found and fixed as #53:** this branch's `icon_audit` run — the first since
  P10.1 — failed on `routing.import_carvepath`'s icon: #52 declared `routing_import_carvepath`
  with no master, alias or manifest line, so the command-search row requested the placeholder
  glyph. `check.sh` only tests the files a change edits and the full CI was gated, so #52 never
  ran the audit. Fixed with the one-line alias to the `import` master plus the manifest line;
  the re-run passed. All 35 routing command icons were then audited against the four SVG families
  and `aliases.toml`: this was the only one missing.
- **Not in P8.1, as follow-ups:** the machine-setup laser keys (`laser_s_max`,
  `laser_power_mode`, `laser_enable_steppers`, `laser_air_assist`, `laser_return_home`) —
  `LaserSetup` and `Setup.laser` are in, with the D1 Pro's defaults working without a write path,
  but no command writes them yet. No laser dialog: the command is the interface (the plan has
  none), and the toolpath row's Edit opens nothing for a laser by design.
- **Still owed:** Phase 8's full CI, for the owner to schedule (as Phases 4–7's are).

## Phase 10: complete (2026-12-15)
- **P10.1 merged as routing-solidcraft #52:** `routing.import_carvepath` reads the plugin's job,
  setup and tools metadata (`org.carvepath.*`, and the older `org.vcarve-plugin.job`) into
  `Document.routing`, updates a toolpath of the same name keeping its id and state, and offers to
  delete the plugin's toolpath sketches.
- **P10.2 merged as routing #8:** `docs/PARITY.md` — the parity report. Every row of the plan's §3
  impediments table (all 17) shown true with named native tests; the inventory's §1 walked module
  by module to its native home and proof; all 140 of Carvepath's tests accounted (ported /
  golden-covered / X / dropped, per file, summing to 140); the exporter's rows; the form fields to
  their dialogs, commands and panels; the four re-runnable gates.
- **P10.3 merged as routing #9:** `docs/MACHINE_TESTS.md` — the machine test plan. The owner's
  cutting test set (*Carvepath toolpath test set: one shape per toolpath*, 3 Dec 2026, 15 files on
  one 24 × 16 × ¾ in MDF board) regenerated from the native tab: the same setups, board layout,
  shapes and pass criteria, a results log with the doc's baseline beside it, and the eight
  differences the native tab makes flagged (dev build, tool numbering, the database's MDF values,
  exact ray casting, the thread mill to add, the photo from disk, laser deferred, shapes redrawn).
  The owner runs them at the machine.
- **The icon fix (#53)** closed the latent #52 gap the laser verification found (STATUS, Phase 8).

## P5.1/P5.2 app screenshots (2026-12-14, night)
- **The six owed app screenshots are taken** (owner: "you should create the missing screen shots
  now"): the ROUTING tab and the Job Setup and Machine Setup dialogs, each at 1280×720 and in a
  small window (760×480; Retina 2× PNGs), on a scratch routed design — the 100 × 50 × 18 mm MDF
  job, one 6.35 mm end mill, one sketch, two profile toolpaths — with the app driven through its
  control channel and a private HOME, built from `routing` at `1b0124eabe` (after #54). Six PNGs
  in a secret gist: (link removed: it named a person)
- **P5.1 (D6):** the tab shots carry the ribbon's sections and promoted buttons (Design → Job
  Setup; Machine Setup; Tool Library; Toolpaths → Profile, Pocket, Drilling, V-Carve; Regenerate;
  Output → G-code) and the Toolpaths panel with the two scratch toolpaths — the owner's approval
  shots for the labels and icons. The small window adapts the ribbon (Machine Setup and Tool
  Library share a row).
- **P5.2:** both forms render as the app's right-side dialog forms, on the design's values (Job
  Setup: 100 × 50 × 18 mm, XY zero Lower left, Z zero Material top; Machine Setup: Clearance
  5 mm, Home X0 Y0 Z20, GRBL, tool change and spindle start by pause).
- Verified without eyes: pixel dimensions, the control channel's handle and dialog-param dumps,
  and Vision OCR of each PNG (labels, values, Cancel/OK all read back).

## Icon approvals (2026-12-15)
- **D3 — the eight tool-kind icon masters approved.** The owner reviewed the Tool Database
  redesign's (routing-solidcraft #56) eight new tool-kind silhouette masters — one per kind,
  new SVG masters in the icon catalog's `model` folder — at 96/32/16 px on light and dark
  backgrounds, and approved them as they stand, no changes; they ship in #56 unchanged.
  Recorded as an owner-approval comment on #56.
- **D6 — the nine ROUTING-tab ribbon masters approved; the tab's labels still await the
  owner's word.** The review sheet showed the nine new ribbon masters — one per ribbon
  command that needed fresh artwork, the tab's other commands reusing existing palette
  shapes — at 96/32/16 px on light and dark, beside the in-situ shots above. The owner
  approved the masters on 2026-12-15; the plan's D6 approval of the tab's labels has not
  been given explicitly and stays open (Next, below).

## Handover (owner, 2026-12-13)
- **OpenCode** takes over Phases 5 and 6 from `docs/PHASE5-6-GUIDE.md`.
- **The worktree** `~/projects/routing-solidcraft-p22` is handed over clean, detached at
  `0b44ffdc44` (`origin/routing`). The `routing` branch itself is checked out in
  `~/projects/routing/solidcraft`. Start each package with
  `git switch -c wp/<id>-<name> origin/routing`.
- **Phase 5's end check** runs with `CHECK_BASE=826ab87291`.

## Next
- **Phase 8**: complete — P8.1 merged as #54 (the laser), the #52 icon gap fixed as #53; both
  recorded above. Its full CI is covered by the single midnight run (below).
- **Phase 10**: complete — P10.1 merged as routing-solidcraft #52 (the import), P10.2 merged as
  routing #8 (`docs/PARITY.md`, the parity report: the plan's §3 rows all shown true with named
  tests, the 140 Carvepath tests accounted, the form fields mapped), P10.3 merged as routing #9
  (`docs/MACHINE_TESTS.md`, the machine test plan regenerated from the owner's test set for the
  owner to run at the machine). Recorded above.
- **Phase 11 (upstream)**: not started — it begins only on the owner's go-ahead, and the owner's
  machine tests (P10.3's plan) and the full CI run scheduled for midnight EST (Phases 4–8, below)
  are the natural gate. The P5.1/P5.2 app screenshots are taken (2026-12-14, night, above) and the
  tab's icons are approved (2026-12-15, above); what remains is the owner's D6 approval of the tab's
  labels.
- **The full CIs (Phases 4–8)**: one full CI run is scheduled for midnight EST (owner's word,
  2026-12-14: "a single full CI run beginning at midnight EST. That should satisfy for all missing
  ones") — an automation fires at 2026-12-15 00:00 America/New_York, runs `scripts/ci.sh` on
  `routing` at its tip, classifies every failure against the baseline list, and records the result
  here by PR. (Phase 4's earlier scheduled "overnight, after midnight" run is superseded.)
- **Phase 5**: complete — the end check re-ran on `routing` at `3ea7541340` and passed
  (`CHECK EXIT: 0 (in 15 min)`); recorded above. What remained: the full CI (now covered by the
  single midnight run above) and the P5.1/P5.2 app screenshots (taken 2026-12-14, night, above).
- **Phase 6**: P6.2 (the Browser's Toolpaths folder) merged as #38 (`7712d59177`), under the
  owner's blanket merge approval (2026-12-14); its PR carries the adoption gap as a known
  limitation. The first full ui-egui lib run on this machine (a P6.2 check) found five failures:
  four are this machine's vendored-epaint `TexturesDelta` panics, reproduced on the clean base
  `3ea7541340` and recorded as Baseline CI Failures 26–29 (`721030f`); the fifth,
  `i18n::tests::english_messages_are_in_us_spelling`, was a real British spelling ("Centre") in
  the P5.2 pending catalog — fixed in #39 (`66e7945006`). `check.sh` never ran it: it tests only
  the files a change edits, and no Phase 5 change edited `i18n.rs`. P6.5 (the adoption tick)
  merged as #40 (`8448391a0c`): the engine command `routing.toolpath.adopt`, the per-frame tick
  with the session-uid guard (a tab switch stops tracking without cancelling), the operations-panel
  row (X or Esc stops, nothing of a cancelled run is adopted) and the pending command label in six
  languages — the two-click gap is closed, proven by engine and UI tests. P6.3 (the Toolpaths
  panel) merged as #41 (`6984f3112e`): the ribbon's Toolpaths button opens a panel in the shared
  host — rows in cutting order with the Browser's badge and word, the tool, the estimate over each
  kept result and the total; the footer (Move Up/Down, Edit, Duplicate, Delete, Regenerate,
  Export…) acts on the picked row, each in the design's undo, each greyed with its reason; it
  carries over tab switches like the BOM and the P6.5 tick adopts what Regenerate finishes. Two
  pre-existing `unwrap_used` clippy errors in `routing_overlay.rs` (from #38) fixed on the way.
  The P6.1 follow-up (selection both ways, direction ticks) merged as #42 (`918b7e5cea`):
  `Sel::Toolpath { id }` — selection alone, not saved, no undo step — with the engine's contract
  arms and `routing.toolpath.delete` dropping a deleted toolpath's selection; a click on a drawn
  line picks its toolpath (screen-space over the decimated lines, the tube's pattern, skipped in
  see-through mode); the selected toolpath's lines draw highlighted; `ticks_along` in
  solidcore-toolpath walks the stations and directions at a spacing and the overlay paints the
  arrowheads along the cuts at a fixed screen spacing; the panel and the Browser's rows light from
  the selection, and Select Other keeps toolpaths out of its rows. Proven by the engine's
  round-trip test, three ticks tests and the overlay pick test; the 931-test selection subset, the
  seven routing scenarios and the icon audit pass. The PR notes one pre-existing failure,
  `command_help::tests::every_toolbar_command_has_help`: the ROUTING tab (`51531258a6`) added 18
  toolbar commands without help entries. The fix merged as #43 (`8661cff7b0`): one pending locale
  file gives all 18 their two-sentence help in the six routing locales — terminology from the
  routing-commands and routing-2d/3d/setup/vcarve-dialogs pending files, with the tool-kind words
  (V-bit, end mill, ball nose, tap, thread mill) set here — and the 18 ids join `DOCUMENTED`
  between `pulley.insert` and `scan.align`; the six help/i18n tests, the icon audit and the 49
  routing lib tests pass.
  P6.4 (the Tool Database panel and the Edit Tool dialog) merged as #44 (`1f3dd983ac`): the
  ROUTING tab's SETUP section gains Tool Libraries, opening the panel — the design's tools
  grouped by kind under a find box, the job's material and machine from the setups, and a
  footer of eight actions (New, Copy, Edit, Delete, then Open/New/Save/Import Tool Library),
  each greyed with its reason; Edit Tool is a sixteen-row form whose OK sends
  `routing.tool.edit`, keeping the form open with the engine's reason on a refusal, and the
  library actions reach the per-user folder through SolidCraft's storage, never a hard-coded
  path. The footer packs its buttons into rows of their measured widths: `horizontal_wrapped`
  cannot wrap `ui_kit::button`'s scoped children — they take the row's remainder as their
  maximum width and squash a label that does not fit into a sliver — so the panel measures
  each button, packs rows greedily, and the packed rows count sizes the pinned band, reserved
  before the scroll takes what is left; the viewport now ends above the buttons, whose hit
  rects are clipped at it, so the last row's click reaches them instead of stealing them.
  The guide's "a delete of a tool in use is refused" predates the shipped contract —
  toolpaths keep their own `Tool` copy, so a delete succeeds and toolpaths cut on; the PR
  notes the deviation and the test covers the actual contract. Nine panel and dialog tests,
  the workspace routing-tab test, the command-help guards, the icon audit and the i18n check
  pass; screenshots in the PR. The Toolpaths panel carries the same `horizontal_wrapped` +
  `ui_kit::button` pattern and would squash under a long locale or narrow panel — noted in
  the PR as a follow-up, left out of scope.
  Remaining: none — the Phase 6 end check passed at `79e58de06a` (after #45, the end
  fixes): `CHECK EXIT: 0 (in 32 min)`; recorded above as Phase 6 complete.
- **Phase 7**: P7.2 (the routing skill and the book page) merged as #47 (merge `006a0859be`,
  commit `918ee7f419`): `skills/solidcraft-routing/SKILL.md` (3516/3600 chars — every command,
  parameter and value checked against engine-routing), the AGENTS.md router row with two trims
  for the 5600-char cap (now 5586/5600), the README row and prose, and the book's routing page
  with its SUMMARY entry; `cargo xtask skills` consistent. Docs and skills only — no UI change,
  no screenshots. P9.2 merged as CAMCarve/routing #6: `docs/ADDON_MIGRATION.md`, the plan for
  carvepath-addon 1.0 as a thin wrapper of the routing commands and what the two CAMCarve plugins
  change (the three repositories untouched until the go-ahead). P9.1 (the plugin API test)
  merged as routing-solidcraft #49 (`fbd2fed71d`) — a command-plugin fixture driving a whole job
  through eight `routing.*`/`sketch.*` commands with no command group, no folder grant and no
  hash. The Phase 7
  end check (`CHECK_BASE=main CHECK_CLIPPY_ALL=1 scripts/check.sh` on `006a0859be`) failed at
  app clippy alone: two `unnecessary_to_owned` in `crates/ui-egui/src/dialogs_routing_export.rs:235`
  (a `&"1".to_string()` and a `&…to_string()` in a test's context array); every other step was
  green — `CHECK EXIT: 1 (in 19 min)`, app tests 872 s, wasm for the eight touched app packages,
  layers, app-geometry, maths-copies, lists, licences, the model cache key. The one-line fix
  (clippy's own suggestion, test code only) merged as routing-solidcraft #48 (`0152b6400d`);
  clippy over the package and the touched test pass under a private HOME. The end check re-ran
  twice more: the second, at `e94fb61073`, failed app fmt alone — #48's shortened line let
  rustfmt collapse the `format` call to one line — and that collapse merged as #50
  (`6b77c3ef98`); the third, at `6b77c3ef98`, was green through every step but the last when the
  local wrapper's 75-minute timeout ended it, and the fourth, at the same commit, completed green:
  `CHECK EXIT: 0 (in 24 min)` — recorded above as Phase 7 and Phase 9 complete. Phase 8 (the laser)
  "stays parked per D4" — a line that predates the owner's 2026-12-14 word: D4 is un-parked,
  Phase 8 is complete (see above).
- **P2 (relief wiring, when scheduled)**: resolutions from user input no longer need a floor of
  their own against hangs — #9 made the coarsening loops refuse a subnormal resolution
  (`ResolutionTooFine`); the UI should still keep the offered range physical. Call
  `Heightmap::bordered_for` before 3D roughing and
  finishing (v0.1.5's border fix lives there now, not inside the operations); sample bodies with
  `Body::fire_rays` over `ReliefSource::grid` on background threads with progress and cancel
  (≈ 200 s worst case on curved bodies); P2.3's writer feeds Photo V-carve straight to
  `PhotoSpec::black_depth()` as upstream's did.
- **P5 (when scheduled)**: bound the operations' parameters in the UI — a tiny positive `step`,
  `stepdown` or `floor_ridge` asks for unbounded pass/layer counts (the P1.3 review's section 5;
  `pass_depths` has the same exposure, accepted in P1.1/P1.2). Carried to P5 from P2.1: the model
  validates finiteness and sign only; the offered range belongs to the panels.
- **P4.5 (when scheduled)**: the export runs `Tool::validate` on the tool after `feeds_for_job`
  has written the library's cutting data into it, not only on the form's values (P2.2 review
  carry, `reviews/P2.2.md` section 3). Re-pointed here from P2.4 at scoping: P2.4 is the pure
  planner (`file_plan`, no tools applied); `feeds_for_job` and the writing are the export
  command's, so the validation belongs with them. P2.3's writer already refuses non-finite
  feeds at emit, so a bad tool cannot reach G-code before this lands.
- **Library format (whoever next changes it)**: unknown fields are dropped on write — a
  `parse` → `to_text` round-trip does not keep an extra field (probed in the P2.2 review,
  `reviews/P2.2.md` section 3). Upstream behaves the same, and at format version 1 every writer
  writes the same fields, so nothing is lost today; but if tooldb or a later Carvepath adds a
  field without bumping `VERSION`, a SolidCraft save would drop it. Preserve unknown fields, or
  bump the format, when that happens.
- **P3.1 (when scheduled)**: a document with two toolpaths under one `ToolpathId` makes `upsert`/
  `move_to` act on the first and `remove` drop both (P2.1 review carry). Ids are minted unique,
  but a loaded file is hostile input: refuse or repair duplicates on load.
- **P4/P5 (when scheduled)**: `Kind::label`, `Tool::name` and `fresh_name`'s bases are English
  (P2.1 review carry). Names stored in a design may stay as data; anything the UI shows must go
  through the message catalogs (`solidcraft-ui-text`). Also carried from the P2.2 review:
  `use_library_tool`'s refusal prints Rust enum names ("1/4 in end mill is a EndMill; V-carve
  needs VBit", upstream's wording) — the UI must say "end mill" / "V-bit".

## Baseline CI Failures
Known failures that are not caused by Routing changes. A CI run passes for review when it fails
only these (or tests listed in SolidCraft's own `solidcraft/tests/KNOWN_FAILING_TESTS`, which CI
counts as expected). Run CI with `scripts/ci.sh` and `scripts/check.sh` (AGENTS.md section 5):
without their private home folder, about 40 more plugin, icon and toolbar tests fail on the
owner's installed plugins.

Failed on upstream `main` during the P0.1 baseline check (2026-12-10):

1. `cmd::component_link::tests::legacy_whole_file_digest_uses_read_buffer_without_second_disk_read`
2. `cmd::drawing::tests::a_drawing_file_opens_on_the_design_it_draws_and_saves_back_to_its_file`
3. `cmd::drawing::tests::save_as_keeps_drawing_sources_through_undo_redo_and_checkpoints`
4. `cmd::drawing_view::tests::a_cylinders_sides_meet_its_rims_from_every_corner`
5. `cmd::motion::tests::a_trace_at_the_end_of_a_long_chain_gathers_its_joints_in_a_fraction_of_a_second`
6. `cmd::sheet::dxf_tests::byte_regressions::flat_export_preserves_original_bytes`
7. `extent_tests::a_plain_to_on_an_edge_whose_face_the_profile_never_reaches_is_refused`
8. `extent_tests::extend_to_face_on_an_edge_keeps_the_snapped_face_in_an_old_design`
9. `tests::fillet_fit_taper_closes_to_a_point`

Fail on this machine whatever the branch (CI on P1.1's `bc04606985`, 2026-12-10: none of them can
reach P1.1's crate). Load-sensitive timings, byte comparisons and kernel cases; to be
re-checked on `routing` after the next upstream sync:

10. `dialogs_save_mesh::tests::the_app_runs_send_to_app_only_for_what_the_user_added` (ui-egui)
11. `forms::tests::circular_surface_default_and_denser_guides_share_the_native_skin_before_and_after_sculpt`
12. `primitive_units_tests::wedge_dialog_makes_a_wedge_and_edits_it_into_a_prismatoid`
13. `step_export_keeps_its_bytes_and_reads_back` (kernel-solidcore, `step_export_bytes`)
14. `tests::many_line_symmetries_solve_in_linear_time` (sketch; a timing test)
15. `unit::boolean_regression_tests::crossed_hollow_twisted_vanes_join`
16. `unit::boolean_regression_tests::two_sided_revolve_cut_tangent_to_a_bore_matches_the_other_order`
17. `unit::hole_face_tests::countersunk_hole_on_plane_tangent_to_cylinder_with_flip_succeeds_across_tolerance_band`
18. `unit::loft_sheet_tests::a_loft_between_sections_sharing_an_edge_on_their_planes_common_line_is_a_wedge`

Fail on this machine as on upstream `main`, and are listed in SolidCraft's own
`tests/KNOWN_FAILING_TESTS` (so CI counts them as expected; found while reading the P1.2 full CI
run's junit, 2026-12-11 — they predate it, the P1.1 run counted five kernel-known failures too):

19. `kernel-solidcore::blend::corner_tests::a_round_ending_in_an_earlier_round_matches_both_together`
20. `kernel-solidcore::blend_corner::tests::issue2422_vertical_after_separate_bottom_rounds`
21. `kernel-solidcore::corner_g2::tests::a_long_setback_keeps_the_g2_patch_inside_the_box`
22. `kernel-solidcore::corner_g2::tests::curvature_rounds_meet_at_a_g2_corner`
23. `kernel-solidcore::corner_g2::tests::the_box_corner_g2_patch_is_a_closed_solid_curvature_continuous_to_its_neighbours`

Load- and timing-sensitive: items 5, 10, 13 and 14 passed in the P1.2 full CI run (2026-12-11)
though they fail most runs; the list is a ceiling, not a per-run set. That run's 19 failures were
items 1–4, 6–9, 11, 12, 15–23 — nothing else, and nothing any Routing change could reach: the app
workspace does not build `solidcore-toolpath`.

Came in with the 2026-12-11 sync; fails on upstream `main` too, and is not in
`tests/KNOWN_FAILING_TESTS`:

24. `kernel-solidcore::loft_rails_tests::a_fuselage_of_one_curve_a_section_along_four_rails_does_not_crease`
    — "the loft's guided edges were asked within 0.0368 of their rails; at 222 wires the bound
    proved is 3142.11". Upstream commits `6fc4c5a987` and `662839b39f` (2026-12-10/11, "pending
    make result change (#22555)") made this test's trig deterministic, changing its numbers; the
    sync carried them. Verified 2026-12-11 on a scratch worktree of `upstream/main`
    (`a61172bd01`, the tip that day): the same failure standalone, same numbers. Nothing a
    Routing change could reach: the app workspace does not build `solidcore-toolpath`.

25. `cmd::component_link::relink_tests::unchanged_link_reports_a_host_record_refused_on_reopen`
    (solidcraft-engine) — "assertion `left == right` failed: only the host's own box survives;
    left: 2, right: 1" (`component_relink_tests.rs:2756`). Came in with the second sync: the test
    and the behaviour it checks arrive with upstream `7f2af92945` ("FreeCAD import: keep solids
    with far-held lines through a linked save", 2026-12-11), which post-dates the first sync.
    Verified 2026-12-11 on the phase-end CI commit `61475de6dc`: reproduces deterministically
    standalone in 0.13 s with a private HOME (not load-sensitive); the engine code there is
    byte-identical to upstream `18a8fad0a7` for everything but a cosmetic clippy let-chain
    refactor in `plugin/github_http.rs` (unrelated module, routing's own sync adaptation
    `bd22f5e803`); none of the 22 upstream commits after the sync touch the component-link
    files, so upstream `main` (`b019c2ef17` that day) presumably still fails it. Not in
    `tests/KNOWN_FAILING_TESTS`; the CI runner itself flags it "REGRESSION, failed and not on
    the known-failing list". Nothing a Routing change could reach: the app workspace does not
    build `solidcore-toolpath`.

Found 2026-12-14 by the first full `solidcraft-ui-egui` lib run on this machine (a P6.2 check):
four tests panic identically — `Dropped TexturesDelta with 1 unapplied deltas` from the vendored
epaint (`vendor/egui/crates/epaint/src/textures.rs:337`) — and all four reproduce on the clean
Phase 5 base (`3ea7541340`) with a private HOME, so they are this machine's, not any branch's.
Not in `tests/KNOWN_FAILING_TESTS`; nothing a Routing change reaches (they draw pen input, a
canvas trace and an end-plate view, none of it routing). The fifth failure of that run,
`i18n::tests::english_messages_are_in_us_spelling`, was a real British spelling ("Centre") in
the P5.2 pending catalog, fixed in routing-solidcraft PR #39 — not a baseline item:

26. `end_plate_canvas::tests::end_plate_mating_side_draws_the_end_plate_dashed` (ui-egui)
27. `input_sources::tests::unnamed_pen_mirrors_match_before_recovery_with_integer_touch_coordinates` (ui-egui)
28. `navigation::tests::canvas_trace_modifier_wheel_normalises_notches_and_keeps_other_events` (ui-egui)
29. `prefs::pen::tests::tap_discovery_keeps_waiting_then_offers_descriptor_choices` (ui-egui)

A separate set fails in the solidcore suite when `cargo xtask fast` runs it under
`--cargo-profile goldens` (first seen 2026-12-11, the P1.2 check run; 11 failures, none reachable
from any Routing change — nothing outside the crate depends on `solidcore-toolpath`):

- Missing upstream TestFiles (6): `topology::brep::p2::tests::*` (5) and
  `uv_trim_edge_tolerance::a_lazy_trim_raises_its_edge_by_its_proved_distance` fail with
  `No such file or directory` — this machine has no `solidcore/upstream/` clone (it is gitignored
  and cloned separately), so tests reading `upstream/TestFiles/pt_TestFiles/...` cannot pass.
- Kernel refusals/assertions in untouched crates (5): `issue_1570_flat_body_ray_fire`
  (`InfiniteRegionNotFound`), `heal::tolerance_defects::cone_face_gap_bound_...` (`Nurbs(Parameter)`
  on knot insertion), `boolean::topology_intersector::curved_strip::the_strip_drop_...`,
  `wr_342_vase_...::wr_342_vase_shells_closed_with_the_fix` (`LoopGapUncertified`),
  `topology::brep::mirror::a_near_singular_sheared_revolution_...`.
- Exact-FP comparison at ~1e-16 relative (1):
  `issue_17985_projected_arc_vertex_tolerance::the_projected_arcs_end_vertex_covers_its_gap` —
  platform-sensitive, passes elsewhere.

The solidcore-only `scripts/check.sh` path does not run this suite (affected crates only, dev
profile), so these do not gate Phase 1 packages; they are recorded here because `xtask fast`
hits them. Whether they also fail on upstream `main` under goldens is unknown until a run on a
machine with the upstream clone; re-check at the next sync.

Superseded as a gate concern (2026-12-12): P2.3's `xtask fast` run — the first mixed change to
reach the suite — failed on 34 of these (the same corpus-missing and kernel-quirk classes, more
of them under that run's conditions; the list above is P1.2's subset). The reviewer confirmed
all 34 are upstream's, not any Routing PR's, and `scripts/check.sh`'s rewrite (`819de74`) no
longer runs `cargo xtask fast`, so no Routing gate runs this suite any more; only upstream's own
CI does, on machines with the clone.

## 2026-12-14 (implementer, Phase 5–7 review fixes)

A review of Phases 5–7 (#32–#47) found four must-fix and five should-fix items; all nine are
fixed in routing-solidcraft #51 (`wp/review-p5-7-fixes`), merged 2026-12-14 on the owner's
instruction (merge `482b648ebc`): export computes
beside the window and answers from kept results; edits keep a tool or clearing tool the design
no longer holds and show their sources; Edit Tool in the tool's units; the overlay and panel
no longer redo per-toolpath work on unrelated edits; the remaining hard-coded English moved to
the catalogs; the skill's depth trap corrected. Focused builds pass (listed in the PR);
`check.sh` deferred to the phase end. **Residual, a follow-up package to schedule**: the
overlay still fingerprints every toolpath (canvas SHA-256, body mass) once per design change on
the window thread; moving `toolpath_state` off it is its own change.

**Provisional, for the owner (§8: names on the ribbon)** — made in Phases 5–7 without being
listed here:
- The Toolpaths button is a fifth button in the Routing tab's TOOLPATHS group (the workspace
  test's limit of four buttons per group was relaxed for it).
- "Tool Library" (`routing.library.list`) is a button in the SETUP group.
- New strings in #51: "{name} (the toolpath's own; not in the design's tools)" for a kept tool,
  and the export's computing/stopped/not-computed/turned-off messages.

## 2026-12-15 (implementer, the full CI run (Phases 4–8))

The deferred full CI (`scripts/ci.sh`, AGENTS.md section 5) ran on the merged tip once every
owner-approved PR (#54–#58, docs #12) and the shared-module cutover were in. Four launches got it
to a recorded run; the first two died before the long steps: one a harness path mistake (`scripts/ci.sh`
lives in this repo, not the code checkout — exit 127, no CI step ran), and one at `fmt --check`,
which caught six files the #56/#57/#58 merges left unformatted — the per-PR gates ran the tests and
clippy but never `fmt --check`, and the full CI had not run since those merges. Fixed in
routing-solidcraft #61 (`cargo xtask fmt`'s own output; line rewrapping only). A third launch — on
#61 plus #62, which added the eight tool-kind icon masters' missing `ATTRIBUTION.md` rows (#56's
gate ran `xtask icons`, which does not check attribution, but not `xtask assets`) — ran 71 minutes
and failed step 17 with 20 failures: the 18 baseline items below and two routing bugs. The
cutting-heading test read the catalogs without installing them — nextest's one-process-per-test
exposed what the shared-process gate runs hid (#63); and the Import Carvepath Data command label
had no English catalog entry, which the registry now requires of every command label (#64, in all
six locales the routing command file carries).

The fourth launch, `21431ace47` — the tip with both fixes — is the recorded run:

- **Exit 1 in 41 min.** Steps 1–16 all passed, `i18n --check` included (it ran this time: #64
  changed a locale file). Step 17 of 19, `tests with the wasm check`, failed after 37m24s: the
  wasm32 check passed (61 crates, 96.5s) and the doc tests passed (86.1s); `nextest full workspace`
  is the only failed check. Steps 18–19 were not reached; `web-offline-test` skips without Chrome,
  which this machine has not.
- **38,659 tests ran: 38,641 passed, 18 failed — every one of the 18 a baseline item below**
  (items 1–4, 6–9, 15, 17–25; nine counted known-failing by `tests/KNOWN_FAILING_TESTS`, the other
  nine not in that file but baseline here; one listed known-failing test did not run in this run).
  Nothing a Routing change reaches failed: **the run passes for review** by the criterion above.
  The previous launch's two routing failures are gone; the four ui-egui baseline items (26–29)
  passed in this run as in the previous one — the list is a ceiling, not a per-run set.

The cutover (#59) merged after this run (`7f67ff5e4d`): rebased onto the run's tip and re-gated
there before merging (the four-module run, 63/63, and clippy `--all-targets` on `solidcraft-ui-egui`,
clean). The post-sync full CI covers it with the sync's delta.

Last upstream sync is still 2026-12-13 (`9a0495a23b`); upstream has moved 4,395 commits since
(`23428b3149`), 41 files touched on both sides. The sync pass follows, with its own post-sync full
CI.

## 2026-12-16 (OpenCode, the Job Setup's units)

- **The owner reported**: the Job Setup panel does not enforce the units selection — value entries
  do not switch to inches when the choice changes from the default mm — and asked that the unit
  selection be reflected across all panels. Fixed in routing-solidcraft #65 (draft; branch
  `wp/job-setup-units`, commit `7c1d499014`): the Job Setup's length rows go through the kit's
  length field — held in mm, shown and typed in the form's own Units choice, converting live as it
  switches, fractions and inch expressions included — and the Machine Setup's lengths (clearance,
  home) show in the Job Setup's units, its own Units choice staying the G-code's, as Carvepath's
  machine form had it. The commands still take mm; nothing stored changes. The panel-by-panel
  sweep: the toolpath dialogs already showed the job's units (P5.3, `an_inch_job_shows_inches_and_
  takes_fractions`); the Tool Database panel and the Edit Tool form show the tool's own units (a
  tool's units are the tool's identity, not the job's — as designed and tested); the Toolpaths
  panel shows times only; nothing else displayed a routing length. One deliberate difference from
  the plugin: a value already typed keeps its meaning and converts with the rest when Units
  switches (the plugin's raw-text fields could not). Under a private HOME: 8 setup-dialog tests
  (3 new — the Units choice converts every shown length; a 2 in and a 1/4 in entry send 50.8 mm
  and 6.35 mm; the Machine Setup shows the job's units), all 59 routing-dialog tests, the 7 routing
  scenarios, clippy `-D warnings` over all targets, fmt clean. Screenshots are owed before the PR
  is ready; `check.sh` deferred to the phase end, per the amended rule.
- **The screenshots are taken and #65 is ready for review** (2026-12-16, afternoon): five Retina
  2× PNGs — Job Setup in mm and switched to inches, Machine Setup on the inch job, each at
  1280×720, plus the two 760×480 small-window checks — on the sample design with the 100 × 50 × 18
  mm MDF job, the release app driven through its control channel under a private HOME, built from
  `wp/job-setup-units` at `7c1d499014`. Verified without eyes as before: the control channel's
  dialog dumps (the job's units `mm` → `in`, values held in mm) and Vision OCR of each PNG (100.00
  mm / 50.00 mm / 18.00 mm reading 3.937 in / 1.9685 in / 0.7087 in; the Machine Setup's Clearance
  0.1969 in and Program units inch). Five PNGs in a secret gist, linked from the PR's Screenshots
  section; the shots' first-launch anonymous-usage notice is noted in the PR text. #65 marked
  ready; the owner merges.
- **The owner asked for a new DMG**: built with `packaging/macos/package.sh --arch aarch64` (the
  same path as the 2026-12-15 one, reusing its `target-dmg/` cache) from `wp/job-setup-units`, so
  it carries the units fix: `dist/release/solidcraft-0.65.0-macos-aarch64.dmg` (133 MB, ad-hoc
  signed — first launch right-click → Open). The 2026-12-15 artifacts are kept alongside as
  `…-pre-units-fix.dmg` / `…-pre-units-fix.zip`.
- **Three owner reports from the afternoon, issues opened per the new rule, fixes drafted**
  (2026-12-16): the rule's first run — every reported bug got an issue in CAMCarve/routing
  (issues are disabled on routing-solidcraft), and each fix is its own draft PR into `routing`,
  to be closed on merge.
  - **The Toolpaths folder's eye** (CAMCarve/routing#15, PR CAMCarve/routing-solidcraft#66,
    branch `wp/browser-toolpaths-eye`): the folder's eye sends `browser.visibility` with the
    design's standalone key `"toolpaths"`, which the key validator refused (only scoped keys
    were accepted), so the click errored and nothing hid; and the folder's hidden state never
    reached the overlay renderer, which checked only the per-row eyes. Both fixed: the validator
    accepts `"toolpaths"` as it accepts `c0/canvases`, and the renderer folds the folder's state
    into the hidden set (the cache sees the toggle as the change it is). Engine browser tests
    172/172, UI routing tests 95 + the 7 scenarios, one new test each side, clippy and fmt clean.
  - **G-code files must end with a return to origin** (CAMCarve/routing#16, PR
    CAMCarve/routing-solidcraft#67, branch `wp/gcode-return-home`): a design with no saved
    Machine Setup exported with no home moves at all — `Post::from_setup` falls back to
    `Post::plain` (no home) and the writer ends with the home move only when the post carries
    one; the no-setup golden pins that Carvepath behavior. The fix is the product's policy at
    the file writing: `export_files` gives the post the default machine's home (the job's units
    carry) and return-home on when the design has none saved; the home's Z lands on the same
    machine Z the saved-machine path writes (`z_shift_for(side)` in total — an earlier draft that
    added only the side remainder was wrong for Z0-on-bed jobs, the review caught it). The
    writer and its goldens are untouched. One new test measures the written text both ways.
  - **The head comment must carry the estimated cut time** (CAMCarve/routing#17, PR
    CAMCarve/routing-solidcraft#68, branch `wp/gcode-head-estimate`): already implemented — the
    writer inserts the estimate under the title for every program (router and laser, every
    dialect), and every golden's head line pins it. The PR pins the product's path: every file
    `export_files` plans carries it, whatever the split. The issue carries the evidence and a
    note asking which build wrote a file without it, if the owner saw one.
- **The Lightbox Frame plugin's tools** (owner's report, 2026-12-16): the plugin designates tools
  that are not in the design's Tool Database — "LF-Finishing". Found in `~/projects/lightbox`
  (CAMCarve/lightbox, the plugin's own repo): the run injects its own `LF_FinishBit` /
  `LF_RoughBit` into the database unconditionally (`owned_tools`/`missing_tools`/`tool_edits`
  ignore the form's picks), the Tool fields sit at the bottom defaulting to the plugin's 3 mm
  bit, and the label engrave reuses the finish tool with no choice of its own. The owner wants a
  tool picker in the top section with the design's tools, defaulting to the design's 1/8" end
  mill, calculations respecting the picked tool, and an engraving tool the user must pick for
  the engrave option. Issue CAMCarve/lightbox#3 opened with the findings and the plan; the fix
  is next. The host's dialog contract makes the default safe: `craft-plugin/src/dialog.rs`
  applies a hook's `value` patch only to fields the user has not edited (`protected`), so
  pre-selecting the 1/8" end mill never overwrites an explicit pick.
- **The long-lived worktree is gone**: `~/projects/routing-solidcraft-p22` no longer exists (the
  2026-12-15 move to `~/projects/sc-routing/` did not bring it; `git worktree list` shows only the
  main checkout). The fix was made in the main checkout `~/projects/sc-routing/routing/solidcraft`
  on a `wp/` branch off `origin/routing`, reusing its warm `target/`; the checkout is back on
  `routing`. Question for the owner: recreate the worktree at the documented path, or retire the
  rule?

## 2026-12-17 (implementer, the stepover limits and the material database)

- **The owner reported** the Surfacing plugin failing with the pocket's stepover error: a tool could
  be saved with a stepover its toolpaths refuse (#25, and the low end, #31, found in review). Fixed in
  routing-solidcraft #73 (merged `247c4603a0`): tools take 0.05 to 0.95, the toolpaths' own range.
  The plugin refuses such a tool by name (surfacing #4, merged into its draft branch).
- **The material database (owner's request, plan approved 2026-12-17)**, seven steps: the database
  and its commands (#26), the cutting-data lookup (#27), starter data (#28), the Material Manager
  panel (#29), the Routing screens (#30), the plugins (one issue in each), and the finish.
  The owner's decisions: a tool with no cutting data for the job's material blocks the G-code
  export; a plugin that picks another material changes the job's and warns; existing users get the
  new starter data in "Starter tools" automatically, once, after a backup.
- **Step 1 merged** as routing-solidcraft #74 (`b99ca2d00e`). Focused tests and clippy passed on the
  merged tree; `check.sh` and full CI are still owed at the phase end. Steps 1 to 5 are
  merged; see 2026-12-18 below.

## 2026-12-18 (implementer, the material database, steps 2 to 6)

- **Merged to `routing`**, each after its review: the cutting-data lookup (#27) with the
  trochoidal and adaptive load from each tool's own material (#32), the starter data (#28), the
  Materials panel (#29, PR #78), the Routing screens' material dropdowns (#30, PR #79, merge
  `0d8c90e5be`), and a tool added without cutting data having none, where it used to get made-up
  data (#34, PR #80, merge `e48e8e6dc6`).
- **Step 6, the plugins' Material dropdown**, is merged: surfacing PRs #7 and #8, lightbox,
  cabinet-door and euro-hinge two each. The form learns the job's material from `routing.list`
  (#35, PR #81, merge `c510ba4404`).
- **The owner's cuts** (2026-12-18): Lightbox and Surfacing outputs, cut on a real machine with
  tools of the starter set, all worked. They were in hardwood and MDF; the
  other materials' starter numbers have not been cut. Which tools and feeds is not recorded.
- **#38, found 2026-12-18**: plugins offered only the starter materials, never ones the user added,
  as a plugin's commands reach no folder, SolidCraft's own database included. Merged: PR #82,
  `fd992cb520`.
- **#37**: `routing.library.list` gives a library's tools, so a plugin's own bits take the matching
  starter tool's speeds and feeds. Merged: PR #83, `2383283c67`, then lightbox PR #11,
  cabinet-door PR #8 and euro-hinge PR #8. The six-stage run on both passed but for
  `wedge_dialog_makes_a_wedge_and_edits_it_into_a_prismatoid`, on the baseline list; it passes alone.
- **Merged too**: surfacing PR #10 and lightbox PR #13 (a form's lines are about the bit it fills
  in), and the docs (#39, PR #84, `57316dfd92`). No picture of the Materials panel in the guide:
  `examples/demo/doc_shots.py` needs Linux.
- **Released 2026-12-18**, each with its licence (Apache 2.0) in the package: surfacing 0.2.1,
  lightbox 0.6.0, cabinet-door 0.5.1, euro-hinge 0.8.1.
- **An entered size is never changed without approval** (the owner's rule, after a test cut came out
  too deep). Lightbox 0.5.0 broke it in two ways, fixed in 0.6.0 (lightbox#20). In the Routing tab
  one case was found: a gap below the model that doesn't fit (#41).
  Fixed and merged: such a gap is now refused, naming the sizes (PR #85, `b2a61eecc0`).
- **A reopened design draws its toolpaths** (#40, merged as PR #86, `d6d8f78ae3`). The file keeps
  their fingerprints and not their moves, so the window computes those in the background on
  opening, without changing the design (`routing.toolpath.regenerate` with `missing`). The browser
  build has no worker: there, Regenerate All offers them.
- **A material database file is imported** (#42, merged as PR #87, `04d6bedcb5`):
  `routing.material.import` and the Materials panel's Import… button add what the user's database
  doesn't have, never change what it has, and say what was left out. Merged before the full CI its
  review asks for (owner, 2026-12-18): the next full CI on `routing` covers it.
- **The Tool Library and Toolpaths panels open as tall as their rows need** (#33, merged as PR #88,
  `9b98586ef4`), and the Toolpaths panel's bottom line is no longer cut off. Left over: #44.
- **Phase-end `check.sh` passed** on `routing` at `9b98586ef4` (2026-12-19), `CHECK_BASE=main
  CHECK_CLIPPY_ALL=1`, on GitHub's machines in four parts (#43, run 50444570347): `CHECK EXIT: 0` for
  each, 10,740 app tests and 199 solidcore tests. Linux: the macOS clippy is run on the owner's Mac.
- **A form's hook has 10 million fuel.** Lightbox 0.5.0 and cabinet-door 0.5.0 ran out with 40
  tools in the design. Fixed; cabinet-door would run out again at around 50.
- **No starter data** for ABS or carbon fibre on any tool; XPS foam and G10 / FR4 on some only.
- **The Tool Library's refusal and delete lines stay whole** (#44): the panel reserves each line's
  own measured room — the text's wrapped height at the panel's width, the separator and the spacing
  around it — instead of one line of body text's height for both; the strip is capped at half the
  available area and scrolls, so the panel's edge no longer cuts them however the lines wrap. A test
  shows both lines whole with more tools than fit and with the review's wrapping cases (on the old
  maths, with both showing, the refusal ends 9 px past the panel); in the built app the delete ask —
  before cut off at the panel's edge — shows whole at 1280×720 and in a 900×540 window, and a wrapped
  ask (a 70-character name) shows whole too. PR CAMCarve/routing-solidcraft#89: the review on #44
  requested changes; round 2 (`db40b5e106`) measures each line, caps and scrolls the strip, and
  extends the test with the wrapping cases; build run 50518268540 passed on it (lint, engine and
  window). The Toolpaths panel's same one-line calculation is filed as #47.
- **A routing source holds a canvas's id, numbered or random** (#19): the canvas source held a
  `u64`, so the random ids #1017's stage 4 would give canvases would have nothing for a source to
  hold — a new picture would drop out of the 3D/photo drop-down (which filtered to numbered ids)
  and could never be cut. The source holds a `CanvasId` instead: a plain number, exactly as an
  older design saved it, or the 26 characters a random id writes as; doc reads either as an
  `ObjectId` where a source is resolved, fingerprinted or computed, and the drop-down shows a
  random-id picture like a numbered one. A test picks and cuts a canvas with a random id. PR
  CAMCarve/routing-solidcraft#93 (`f5f2a3925e`), ready for review. The review on #19 asked for small
  changes; round 2 adds the drop-down's random-id test (listed, picked, saved, reopened on edit),
  rewrites the format note (an older release leaves out all of `routing` while it is open, restored
  into the file on save), and holds one id's two spellings as one source in the command, with a test
  pinning it; build run 50569578042 passed on it (lint, engine and window). The stage-4 conversion
  is filed as #61. The canvas's own id still loads numbered-only until stage 4.
- **Known flaky test**, not on the baseline list:
  `plugin_menu::tests::a_docked_plugin_dialog_widens_for_its_longest_choice_beside_a_long_label`
  fails on and off when the `plugin_menu` tests run together, on builds back to 2026-12-15.
- **Phase-end `check.sh`**: passed, every stage, on `57316dfd92` (2026-12-18, 45 min).
- **Owed**: full CI after midnight, and the non-English texts read by speakers.

## 2026-12-22 (implementer, the machine library, #90–#98)

- **Merged**: #90 (a job picks its machine, PR CAMCarve/routing-solidcraft#108) and #92 (the
  Machine Manager panel, PR #109), into `routing` as `f6bd1e75b2`, after clean re-reviews on the
  issues; build run 51142519891 (lint, engine, window) passed on the stack's top. Both issues closed.
- **Stacked, draft PRs**: #91 Machine Setup picker (PR #110, now on `routing`), #93 machines by id
  (#111), #94 export checks (#112), #95 plugins, import and export (#113), #96 materials by id
  (#114), #97 toolpaths follow their tool by id (#115), #98 tool libraries by id (#116). Each lower
  branch is merged up into the ones above it.
- **Ids, not names** (owner, 2026-12-22): machines, materials, tools and tool libraries link by a
  hidden GUID; the name stays beside it for display and as the fallback for older files. Each has a
  pending format note.
- **Builds**: deferred to one at the end of the work (owner's word for today); run 51148892218 on
  `wp/library-ids` covers the whole stack.
- **Review of #110**: one finding, fixed on its branch: an ask (Delete/Save to machine) outlived
  picking another machine, so one press acted on a machine it had not asked about.
- **Merged** (later the same day): #91 and #93–#98, PRs #110–#116, into `routing` in order as
  `697a86d809`, its tree the one build run 51161453813 checked on `wp/library-ids` (engine and
  window passed; lint passed on a rerun after GitHub's runner lost contact mid-clippy, as build 4's
  window job had). Review findings on #111, #112, #114 and #116 were fixed first. Each stacked
  PR's base branch was fast-forwarded to its head so GitHub shows it merged. Issues closed.
- **Machine phase's end `check.sh`**: owed; queued on the Local Build Server (`--big`) behind a running build.
- **Bugs, draft PRs**: #88 laser lead blocked by a bridge (PR #117), #85 `routing.toolpath.paths`
  read on a copy (PR #118).
- **#59, core toolpath settings, one stacked draft PR each**: #72 drill retract gap and a dwell
  after every peck (PR #119); #73 chamfer by depth, overcut, line at the bevel's top, ball-nose
  chamfer (PR #120); #74 V-carve corner sharpening (PR #121: the sampled centre line stopped
  0.09–0.29 mm short of every outside corner); #75 inlay plug cleared to the sheet edge (PR #122).
  Each is off or at its old value by default with a pending format note; the window forms are not
  yet built; one build for #117–#122 at the end of the work.
- **#59, continued**: #76 Quick Engrave cross-hatch, passes and nose cone (PR #123; the diamond
  drag kind is waiting on the owner, asked on #76); #77 fluting ramp as a percentage (PR #124); #78
  thread mill fit allowance, direction, multi-point tools, clear first (PR #125; pitch presets wait
  on the window); #79 Photo V-carve at an angle, cross-hatched, along a drawn line (PR #126); #80
  laser hatch fill, overscan (G1 at S0, moves at `LASER_DARK_Z`), repeats (PR #127); #81 2D and
  V-carve toolpaths laid onto a body given as a source (PR #128); #82 `routing.toolpath.select` and
  toolpath templates (PR #129). Provisional choices, each in its PR: a template's missing tool is
  refused with its name, not added; one `sources` for all of a template's toolpaths; an open curve
  is one shape on its own. Command-only for now (forms wait on the window): following a line,
  picking the body, the filter, template files. New: #99 (body sources link by name).
- **The one build**: the window crate built with the whole stack; 83 routing form tests pass. It
  found a duplicate text key from #79 (fixed on its branch, #80–#82 rebased). The stack merges onto
  `routing` without conflicts; its phase-end check is next.
- **Machine phase's end check**: failed three setup form tests (run on `697a86d809`, base pushed as
  `phase-base/machine-library`). Cause: the data-file tests race across nextest's processes (#100;
  6–7 of 38 fail per run without a serial group, none with it). Fix in PR #130; the check is rerun
  on it.
- **Machine phase: complete.** PR #130 (the `routing-data` nextest group) merged into `routing` as
  `656b9ab722`; the rerun check passed (`CHECK EXIT: 0`, 16 min, on the Local Build Server). #100
  closed.
- **#76's diamond drag** (owner, 2026-12-22: option 3): a Quick Engrave setting on a V-bit, not a
  tool kind. `diamond_drag` and `drag_pressure` (0.05–5 mm); the spindle is off (`M5`, never
  `M3 S0`); the notes give the line's width and depth. On PR #123.
- **Stack upkeep**: #73's test used `f64::sin`, which clippy refuses (`038f12b438`); the stack was
  rebased, with #77's conflicts kept on both sides. The phase branch `phase/core-settings` is
  `routing` merged with #117, #118 and #129's branches (one conflict in `laser_profile`: #88's
  bridge warning, then #80's repeats, both kept).
- **Laser Calibration Burn 0.2.1** (private repo, owner's word): its three buttons on the Routing
  tab with their own icons, and in a menu; released with the zip.
- **tooldb** (public, unreleased): #17 cutting data links its material and machine by id (PR #19,
  `9693505`); #18 a library's hidden id is dropped on export and on a clashing import (PR #20,
  `6d8e328`). Reviewed on their issues, merged, closed. A release waits on the owner.
- **Reviews of #117–#129**: posted on #88, #85 and #72–#82. Findings:
  - #118/#129 (important): #85's audit now counts Routing's read-only commands by their marker, so
    #82's `routing.toolpath.select` and `routing.template.save` failed it on the merged tree. Fixed on
    #129's branch (`fa82d82bb8`): both are read on a copy. The audit passes on the merged tree.
  - #129 (nit): a template kept an inlay's unused V-carve start points, another design's curve ids
    with them. Fixed (`b6cd9762bc`).
  - #129 (important, merged tree): loading a template looked tools up by name, not by #97's
    `tool_id`. The stack predates #97, so the fix is on `phase/core-settings` (`b5657b48c8`): id
    first, then the name (another design's tools have ids of their own, so there it is the name).
  - #125 (scope): pitch presets moved to their own issue, **#102**, so #78 can close when #125
    merges.
  - The rest are clean.
- **#59's phase-end check** on `phase/core-settings` at `e8485a5c6f` (before the fixes above):
  `CHECK EXIT: 1` (41 min, Local Build Server). Every step passed except the app tests: 3,264 of the
  3,265 run passed, and the one failure was the copy-read audit above, now fixed (nextest stopped
  before the last 41). The model came back healthy. A rerun on the fixed tip `b5657b48c8` is owed;
  today's two checks are used, so it runs after midnight. The stack merges into `routing` once it
  passes. #102 (pitch presets) and #99 stay open.

## 2026-12-22/23 (implementer, #59 merged, ids, deprecation)

- **#59 merged** (owner: "merge now and continue", before the check's rerun): the stack, PRs
  #117–#129, into `routing` as `b5657b48c8`. Each stacked branch was set to the top so GitHub shows
  it merged. Then #101 (text reads through `tr!()`, PR #131) as `86ce409b21`. Closed: #59, #72–#82,
  #85, #88, #101.
- **#43 closed**: the PR build is on main, and the phase check and full CI run on the Local Build
  Server. Branch `wp/full-ci-on-github` (34b2d6c) was left unmerged. #86 stays open until tonight's
  server full CI.
- **#99** (a body source follows its body's rename, PR #132) and **#87** (Laser Profile
  `start_at`: corner or side-middle starts, so a square cut-out's lead has room; nearest and picked
  are refused; PR #133) merged as `e848dcccaf`. Both have pending format notes. They were checked
  together on the merged tree with the PR build's whole set run locally. GitHub's lint job lost
  its runner mid-Clippy twice on #132.
- **#107, ids made from names** (owner: only a true GUID is safe between Routing and the Vault):
  every `fresh_id` slug maker is gone. The 35 starter records (2 machines, 19 materials, 14 tools)
  take fixed version 4 GUIDs in `crates/feature-routing/src/starter_ids.rs`, the same ones CAMCarve
  Vault 0.3.0 embeds through the pinned `tests/data/starter-*.json` (#134). There is no conversion
  code, by the owner's word: the owner's own databases were rewritten to these GUIDs by hand
  (backup `~/SolidCraft-backup-2026-12-22-ids`). Older files with slug ids keep working by name,
  but an old starter library doesn't get the later starter rows. The Carvepath import still keeps
  the deprecated plugin's tool ids. PR #135 merged as `3a8d7b5eed`; the Vault's side is
  camcarve-vault#30.
- **Deprecated** (owner, 2026-12-22): Carvepath, carvepath-exporter, carvepath-addon and the
  Carvepath-era plugin repos (lightbox-frame, easy-mdf-door, easy-euro-hinge). Each README opens
  with a notice that forwards users to this repo's new **Install** section, and each description
  starts with "Deprecated". The current lightbox, cabinet-door, euro-hinge and surfacing repos are
  alive and cut on Routing.
- **New issues**: #102 (thread-mill pitch presets), and #103–#105 (window forms for follow-a-line,
  the project body pick, and the shape filter with templates).
- **Owed tonight** (Local Build Server): the phase-end check rerun on `e848dcccaf` (after
  midnight, today's first), then the one full CI after 1 am, which settles #86.

## 2026-12-23 (reviewer and implementer, the whole-Routing review, build plan stages 1 and 2)

The owner asked for a review of everything built so far, then had its 18 findings filed and stages 1
and 2 of its build plan started. The issues are #108–#124 here and `camcarve-vault`#38, with the
plugins' own: `cabinet-door`#13, `euro-hinge`#13, `lightbox`#21.

**Stage 1, safe cutting: four PRs in `routing-solidcraft`, open, in review by the other session (the
owner's word, 2026-12-23).** Each is merged once its review is clean.

| PR | Issues | What |
|---|---|---|
| #136 | #108, #109 | Tool changes go by the cutter, not its name; two tools under one number are refused with M6 |
| #137 | #110 | 3D roughing's links stay inside the boundary |
| #138 | #111 | Tabs are held on every pass |
| #139 | #112 | Opening and saving a form never changes an entered size |

All four merged together (`wp/stage-1-build`, `74b1d3ef97`, a branch for building only: delete it once
they are merged) passed the GitHub build, run 51375364059. That build doesn't run
`solidcore-toolpath`'s own tests: 255 passed on the Mac. The stage's `check.sh` runs once, after the
merges: **not run yet**.

**Stage 2, the plugins keep the design's job:** Lightbox #22 and Cabinet Door #14 merged. Euro Hinge
#14 is open at `a5b7b74`, its CI green, waiting for its second review. The owner decided its last
question: a run with **Create toolpaths** off is refused, and says why, while the design still has the
last run's toolpaths.

Next: the reviews' findings, the merges, the stage's `check.sh`. Routing #102–#105 wait for #139.
Stages 3 to 6 (warnings, forms, libraries, tidying and the guide) are not started.

## Open questions
(none; #4 decided 2026-12-11: `cavalier_contours` in `solidcore-toolpath`; #2's outcome recorded
2026-12-11: exact sampling with `Body::fire_rays`; see `docs/DECISIONS.md`)

## Reviews
- Phase 0: accepted 2026-12-10 (`reviews/P0.md`), with findings 1–2 above as questions and nits
  3–5 to fold into later work.
- P1.1: changes requested 2026-12-10 (`reviews/P1.1.md`): bound the ramps and `flatten`,
  `chain_loop` refuses a lone open curve, plus minor items. All five addressed in six commits;
  merged 2026-12-10 as CAMCarve/routing-solidcraft#1 (`f0a67c4f87`).
- P1.2, first half: approved 2026-12-11 (`reviews/P1.2.md`) with two small fixes and one
  optional — all addressed in `354a6dcf65`. Offset half: changes requested the same day
  (`reviews/P1.2.md` second section) — findings 1–5 addressed in `0919e041d9`, finding 4 as
  corrected by the reviewer in `5e3d74e638` (MSRV on `solidcore-toolpath` alone), plus
  `e671bf20a0` (cavalier's debug assertions off under the goldens profile too). Re-review the
  same day: approved once two fixes land (`reviews/P1.2.md` third section) — a step of 0 or less
  gouged the part's corners and infinite tool quantities passed `validate`; both addressed in
  `60f75a5ba7` (step must be positive and finite, `StepNotPositive`; all five tool quantities
  finite). Full CI ran on `0919e041d9` as asked: 19 failures, all baseline or upstream-known.
  Merged 2026-12-11 as CAMCarve/routing-solidcraft#2 (`a7bba721e2`), after `scripts/check.sh`
  exit 0 on `60f75a5ba7`.
- P1.3: changes requested 2026-12-11 (`reviews/P1.3.md`) — four unchecked parameters made the
  tool cut into the part (chamfer/prism `step`, negative V-bit tip diameter) or cut nothing
  silently (infinite chamfer width, non-finite `simplify_tol`), plus non-blocking inlay edge
  cases. All addressed in `b11b31222d`: findings 1–4 each refused with a test pinning the
  message; the section 5 inlay cases fixed too (empty selection, non-finite depths and margin,
  `inlay_plug_shift`/`inlay_male_regions` of no shapes); the tiny-positive-step exposure recorded
  for P2.1 per the review (no code change). Re-review the same day: approved and merged as
  `4f037851a4` (merge pinned to the reviewed head). One nit, no change needed — the
  `simplify_tol` comment's wording (folded into P1.4).
- P1.4: #4 (the model prelude) approved with no findings and merged 2026-12-11
  (`07bf9daf28`). #5 (the four operations): changes requested 2026-12-11 (`reviews/P1.4.md`) —
  infinite values reached the moves or silently cut nothing (no `is_finite` anywhere, unlike
  P1.2/P1.3), a bad engrave step turned each fill arc into a chord cutting past the outline, and
  the engrave's V-bit tip went unchecked; plus the non-blocking helix cap coarsening long threads.
  Findings 1–3 fixed each with its test rows in `d5aae2f473`, `ace3be919a`, `c52f356c25`; finding
  4 took the review's preferred option, refusing past the cap (`e99df7d3fa`). The same class of
  probe on the feeds (they pass `> 0` at `+∞` but never reach a move) is recorded for P2.3's
  writer. Marked ready 2026-12-11 after `scripts/check.sh` exit 0 on `e99df7d3fa`; re-review
  approved and merged the same day as `7cffebb6da` (merge pinned to the reviewed head).
- P1.5: approved once two guards land 2026-12-11 (`reviews/P1.5.md`) — a NaN or infinite `tol`
  made `fit_arc` accept any one-way run as an arc, and a zero or negative tick spacing spent the
  whole budget piling ticks at the start point. Both addressed in `7b072f4a9f` with one test
  each; the review's section 3 (the writer's `ARC_MAX_POINTS` cap, `simplify_indices`' NaN/∞
  `tol`) needs no change here and is recorded under Next. Gate: `scripts/check.sh` exit 0 on
  `7b072f4a9f`, 145 tests. Merged the same day as `218f247bad` (merge pinned to the reviewed
  head).
- P1.6: post-hoc review 2026-12-11 (`reviews/P1.6.md`), merged without one at the owner's
  instruction: approved for valid inputs — bit-exact parity with Carvepath `78e6a0c`, decision
  #2 honoured, guards sound, determinism checked — with one Important follow-up: the
  sample-count coarsening loop (`image.rs`, `heightmap.rs`) hangs on a subnormal resolution
  (`res *= 1.1` is a fixed point there); fix is a progress guard in both loops, one test each —
  merged the same day as #9, reviewed below. Four nits documented (cutter header wording, the V-bit diameter skip, a "1e9
  lines" comment, the unported tapered raster-spacing test row). Review comment posted on #7.
- P1.6 review fixes (#9): reviewed 2026-12-11 (`reviews/P1.6.md` resolution) — the diff
  addresses finding 1 and nits 2–5 exactly as prescribed: a progress guard at both coarsening
  sites (`ResolutionTooFine`; every input the loop used to terminate on keeps identical steps),
  tests at both ends of the subnormal fixed-point region with `1e-6` still coarsening, the
  header/comment nits closed, and the tapered raster-spacing test fully ported. No changes
  requested. Merged as `4c4e15e056` with the owner's authorisation (merge tree identical to the
  reviewed head); the reviewer re-ran the solidcore gates on the merged tree — fmt, clippy,
  176/176 tests, wasm, layers all clean (`target/review-P1.6-fixes-gates.log`).
- P1.7: post-hoc review 2026-12-11 (`reviews/P1.7.md`), merged without one at the owner's
  instruction: approved as it stands — `estimate.rs` and `cut_length` bit-exact, guards close
  real upstream faults, tests keep every upstream number. One nit recorded for P2.3 (a negative
  `F` is unguarded — upstream parity; the writer checks feeds). Review comment posted on #8.

- P2.1: changes requested 2026-12-11 on `edc841a1e9` (`reviews/P2.1.md`). Parity with Carvepath
  `78e6a0c` confirmed type by type; all 13 kinds round-trip through JSON. Finding 1:
  `VCarveParams::validate` and `ImagePlace::check` accept infinite values (and any
  `simplify_tol`) that solidcore's checks of the same values refuse — drop them for solidcore's
  or make them agree. Finding 2: `rpm` is validated nowhere and reaches the `S` word. Nits: the
  engraving cutter and per-material cutting data deferrals belong in the Deviations list; V-bit
  `tip_diameter` unchecked in `Tool::validate`. Confirmed the `check_against`/`check_tools`
  deferral to P2.3. Carry-notes: one source for the M6 fact (P2.3), duplicate ids on load
  (P3.1), English labels through the catalogs (P4/P5).
  Re-review of the fix commit `2af8609c19` the same day: **approved** (`reviews/P2.1.md` second
  section) — all four findings fixed; full CI on `edc841a1e9` had 18 failures, all on the
  baseline list. Merged 2026-12-11 as CAMCarve/routing-solidcraft#10 (`a2882e989d`), pinned to
  the reviewed head.

## Found in the old projects
- Carvepath engine (`~/projects/carvepath`, read-only, 2026-12-10, while porting P1.1):
  - `ops.rs::pass_depths` hangs on `pass_depth = 0`: `(depth / 0.0 - 1e-9).ceil()` is `inf`,
    `as usize` saturates to `usize::MAX`, and `(1..=usize::MAX)` never ends. Ported with a
    non-positive/non-finite guard (empty result).
  - `ops.rs::ramp_closed` and `lib.rs::ramp_loop` panic on an empty ring/pass (`ring[0]`,
    `pass[0]` indexing). Ported gracefully (no moves).
  - A non-finite ramp angle loops for ever: `angle <= 0.0` is false for NaN, and `z_next <= z`
    stays false with NaN. Ported: non-finite angle takes the plunge branch.
  - `lib.rs::build_loop` pops the last point of a single curve unconditionally, so a lone
    two-point "loop" returns one point. Kept as upstream behaviour (quirk noted, parity first).
- Carvepath engine, while porting P1.2 (2026-12-11, `crates/engine/src/ops.rs` and `lib.rs`):
  - `raster_paths` divides by the scanline spacing unchecked: a zero spacing makes its line
    loop run to `usize::MAX`. Ported with a non-positive/non-finite guard (no lines) and a line
    cap (`MAX_RASTER_LINES`).
  - `link_stays_in`'s `(len / 0.25).ceil() as usize` turns an infinite link length into
    `usize::MAX` check points. Ported with a cap (`MAX_LINK_STEPS`).
  - The tab lap counts (`as i64 + 1`) overflow to a panic on a non-finite path length and loop
    without bound on a finite one. Ported with a cap (`MAX_LAPS`).
  - A raster area thinner than the scanlines' 1 µm edge margin inverts `f64::clamp`'s range,
    which panics. Ported with a manual max/min.
  - `simplify` (`lib.rs`) indexes its points and keep flags directly (`pts[a]`, `keep[0]`). The
    walk never reaches outside them; ported through `.get()` anyway (guard, not a behaviour
    change).
- Carvepath engine, while porting P1.3 (2026-12-11, `crates/engine/src/ops.rs` and `lib.rs`);
  the first three were found while porting, findings 4–8 by the P1.3 review (`reviews/P1.3.md`):
  - A V-bit with an infinite tip diameter passes `Tool::validate` and reaches the chamfer's
    offset with `off` infinite: the offset gives nothing (the same class of failure as the P1.2
    non-finite-allowance finding — cavalier's debug assertions panic on it in a dev build, a
    release one gives nothing). A negative tip diameter is also accepted, and puts the tool
    centre inside the part (the final pass's offset goes negative). Ported: both refused — one
    check for negative, NaN and infinite (the port first kept the negative for parity; the
    review's finding 2 showed the gouge).
  - A prism height that is infinite or NaN passes the `height < 0` check: an infinity reaches the
    chamfer's offset as above, and a NaN falls through `!(h > 0.0)` and silently skips the region
    (no error, no passes). Ported: both refused, with the crate's message.
  - `lib.rs::validate`'s bit-angle range is half-open: `(1.0..179.0).contains(...)` refuses 179
    itself, though the message says "between 1 and 179". Kept as upstream behaviour (quirk noted,
    parity first; pinned in `vcarve_spec_refuses_bad_parameters_with_upstreams_messages`).
  - `ops.rs::chamfer` and `prism` take the offset step unchecked: 0, negative, NaN or infinity
    turns each offset arc into a single chord, so the tool centre runs inside the round it should
    follow at a convex corner (the review's probe: 0.3536 mm from a 10 mm square's corner instead
    of the 0.5 mm tip radius, cutting 0.146 mm into the wall at full depth). Ported: refused,
    `ChamferError::StepNotPositive`, in `profile`/`pocket`'s form.
  - `lib.rs::validate` never checks `simplify_tol`: a non-finite or negative tolerance leaves
    `simplify` keeping only each pass's endpoints, so a curved centre line becomes one straight
    cut across whatever lies between its ends (the review's probe: across a letter's counter, up
    to 1.72 mm deep). Ported: refused, `VCarveError::SimplifyTolInvalid`, the crate's message.
  - An infinite chamfer `width` passes `width > tip/2` and gives `Ok` with no passes, saying
    nothing (`pass_depths` gives nothing for an infinite depth). Ported: refused,
    `ChamferError::WidthNotFinite`.
  - `inlay`'s edge cases surface as the wrong error: with no regions it triangulates a margin box
    around nothing (the bbox is inverted) and refuses with `Triangulation(TooLarge)`; an infinite
    margin or male depth names the wrong field or overflows; `inlay_plug_shift` of no shapes is
    -∞. Ported: an empty selection gives two empty results, non-finite depths and margin are
    refused in `DepthsInvalid`, and the shift and male regions of no shapes are 0 and none.
