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

## In review
(none)

## In progress
(none)

## Next
- P0.4 Check D1–D6 against the code map and the inventory (the CODE_MAP P0.4 notes cover D1–D3;
  D2's imprecise GeoRef citation needs a DECISIONS.md note). Then phase 1 (P1.1).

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
(none yet)

## Found in the old projects
(bugs or oddities noticed in the read-only reference projects; never fixed there)
