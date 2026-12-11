# Status

Go-ahead: **not given** (tangency-labs/solidcraft#30411 is open). Stealth rules apply.

Last upstream sync: 2026-12-10 (`main` mirrored from tangency-labs/solidcraft `main`).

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

## In review
- **P1.2 Profile and pocket paths**, both halves: draft PR CAMCarve/routing-solidcraft#2
  (retitled "Toolpath maths: profile and pocket paths (P1.2)"), branch
  `wp/P1.2-profile-and-pocket-paths`, commits `1963f67da1` (the offset-independent port),
  `354a6dcf65` (its review fixes), `ca8f396698` (the offset half) and `0919e041d9` (the
  offset-half review fixes), all 2026-12-11.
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
    `60f75a5ba7`, 93/93 under dev and goldens, `scripts/check.sh` exit 0.

## In progress
- **P1.2, ready to merge 2026-12-11**: review fixes committed and pushed (`0919e041d9`,
  `5e3d74e638`, `e671bf20a0`); full CI (`scripts/ci.sh`, started under the reviewer's direction,
  before the CI rule changed) ran on `0919e041d9`, 45 min: 19 test failures — all Baseline CI
  Failures (items above, now including the five upstream-listed kernel tests 19–23) or
  upstream-known; baseline items 5, 10, 13 and 14 passed that run (load/timing variance). Nothing
  the change could reach: the app workspace does not build `solidcore-toolpath`. The first
  `scripts/check.sh` run (old script: `xtask fast`) failed on two fixable items — the workspace
  MSRV bump breaking clippy (fixed `5e3d74e638`, the reviewer's correction) and the goldens-profile
  cavalier assert (fixed `e671bf20a0`) — and on 11 pre-existing solidcore-suite failures (see
  "Baseline CI Failures"; this machine has no `solidcore/upstream/` clone, so several need missing
  TestFiles; the rest are kernel refusals in untouched crates). The gate proper —
  `scripts/check.sh` (`9cc8455`) — passed on `e671bf20a0` (`CHECK EXIT: 0`, 1 min). Re-review the
  same day: approved once two fixes land (`reviews/P1.2.md` third section) — a step of 0 or less
  gouged the part's corners (0.465 mm on the reviewer's 40 mm square probe) and infinite tool
  quantities passed `ToolSpec::validate`. Both fixed in `60f75a5ba7` (a step must be positive and
  finite — `StepNotPositive`; all five tool quantities finite), 93/93 under dev and goldens;
  `scripts/check.sh` on it: `CHECK EXIT: 0 (in 0 min)`. The PR comment carries the mapping and the
  check line. Per AGENTS.md §5 the implementer never merges: the reviewer or the owner merges.
  From now on, P1 packages use `scripts/check.sh` only: no full CI per package or per review fix,
  one full CI at the end of Phase 1.

## Work packages found along the way (not in the plan; for the reviewer/owner to schedule)
- **solidcore attribution hygiene**: `solidcore/ATTRIBUTION.md` does not record solidcore's
  pre-existing third-party dependencies (`thiserror`, `serde`, `serde_json`, `spade`
  (solidcore-meshfit), `cadmpeg-ir` (solidcore-cadir), `pedantic` (dev lint)). Decision #4's
  premise ("the workspace's first third-party dep besides `thiserror`") is factually off; the
  cavalier row was recorded as asked (P1.2). One hygiene pass to record the rest.
- **solidcore lockfile advisories**: `cargo deny check advisories` fails on solidcore's lockfile:
  `serde`, `serde_core` and `serde_derive` 1.0.229 are yanked on crates.io, and `main` locks the
  same versions (pre-existing, not from P1.2). `cargo update -p serde` fixes it. Neither CI job
  covers it today: solidcore's deny job runs `licenses bans sources`, and the root workspace's
  advisories job never sees `solidcore/`.

## Next
- **P1.3** (V-carve geometry) in plan order, once P1.2 merges.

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

## Open questions
(none; #4 decided 2026-12-11: `cavalier_contours` in `solidcore-toolpath`, see `docs/DECISIONS.md`)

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
