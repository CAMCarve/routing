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

## In review
- **P1.1 Crate and 2D primitives**: draft PR CAMCarve/routing-solidcraft#1 (branch
  `wp/P1.1-crate-and-2d-primitives`), opened 2026-12-10. `solidcore-toolpath` at layer 3
  (DECISIONS.md #1: `layers.toml` above `cad-geom`, out of `behind`; root `NEUTRAL_CRATES` +
  its doc comment + the open-maths test; `solidcore-public.txt` untouched), porting Carvepath's
  `signed_area`/`Region`/`point_in_loop`/`seg_dist`, `ramp_closed`/`ramp_open`/`ramp_loop`/
  `layer_step`, `pass_depths`, `flatten`/`Path`/`sketch_paths`/`build_loop` (as `chain_paths`/
  `chain_loop`). Review 2026-12-10: changes requested (`reviews/P1.1.md`), five findings, all
  fixed one commit each and pushed (`eb785fac9a` ramps end on every angle — ≥ 90° plunges, a
  point cap refuses past it, `Option` refusal; `e028ad6bd0` `flatten`'s chord count capped;
  `2be388f6df` `chain_loop` refuses a lone open curve; `5468936a0c` one distance function,
  `Vec2Geom::dist`; `8a911130c6` nits; `bc04606985` pins `ramp_loop`'s refusal), hashes replied
  on the PR. 25 tests pass; crate clippy and fmt clean. Full `cargo xtask ci` running now; the
  PR is marked ready with its last lines once it passes. Not in the PR, by design:
  `sketch_regions`/nesting (X-typed plugin JSON; its only test is tagged P1.3); offsetting —
  decided for P1.2 (question #3, option 1, DECISIONS.md).

## In progress
(none)

## Next
- Phase 1, **P1.2** (profile and pocket paths) once P1.1's PR is merged. Scoping done 2026-12-10
  (read-only): Carvepath's `inset` (a ~30-line wrap of `cavalier_contours`' `parallel_offset`)
  ports into `solidcore-toolpath` per the #3 decision; the tab machinery (`TabShape`,
  `apply_tabs`, `apply_ramped_tabs`, `tab_centres`, `tab_intervals`, `straight_stretches`),
  `orient`, `stay_down`, `raster_paths` and `joined_by_travel` need no offset; `simplify`
  (tagged P1.5) is called by `profile`/`pocket` at 0.002 mm, so it either pulls forward or the
  PR notes the deviation; the P1.2-tagged Carvepath tests are end-to-end `vcarve()` tests and
  port by constructing `Region`s directly and asserting the same numbers.

## Baseline CI Failures
The following tests failed on upstream `main` during the P0.1 baseline check (2026-12-10). These are existing issues and not caused by Routing changes.

1. `cmd::component_link::tests::legacy_whole_file_digest_uses_read_buffer_without_second_disk_read`
2. `cmd::drawing::tests::a_drawing_file_opens_on_the_design_it_draws_and_saves_back_to_its_file`
3. `cmd::drawing::tests::save_as_keeps_drawing_sources_through_undo_redo_and_checkpoints`
4. `cmd::drawing_view::tests::a_cylinders_sides_meet_its_rims_from_every_corner`
5. `cmd::motion::tests::a_trace_at_the_end_of_a_long_chain_gathers_its_joints_in_a_fraction_of_a_second`
6. `cmd::sheet::dxf_tests::byte_regressions::flat_export_preserves_original_bytes`
7. `extent_tests::a_plain_to_on_an_edge_whose_face_the_profile_never_reaches_is_refused`
8. `extent_tests::extend_to_face_on_an_edge_keeps_the_snapped_face_in_an_old_design`
9. `tests::fillet_fit_taper_closes_to_a_point`

## Open questions
(none: #3 decided 2026-12-10, see `docs/DECISIONS.md`)

## Reviews
- Phase 0: accepted 2026-12-10 (`reviews/P0.md`), with findings 1–2 above as questions and nits
  3–5 to fold into later work.
- P1.1: changes requested 2026-12-10 (`reviews/P1.1.md`): bound the ramps and `flatten`,
  `chain_loop` refuses a lone open curve, plus minor items. All five addressed in six commits
  pushed 2026-12-10 (hashes in the comment on PR #1); awaiting re-review once the full
  `cargo xtask ci` passes and the PR is marked ready.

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
