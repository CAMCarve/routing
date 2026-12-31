# Status

Where Routing stands now. Older entries are in [HISTORY.md](HISTORY.md), and decisions in
[DECISIONS.md](DECISIONS.md). Keep this file to the current state: when a piece of work is finished,
move its entry to HISTORY.

**Publishing:** the repositories are public (owner, 2026-12-18) and the maintainers have been told.
**Upstream pull requests: not given.** None is opened until the maintainers say yes, and agents write
nothing under `tangency-labs/` without the owner's word.

**Last upstream sync:** 2026-12-28, SolidCraft 0.75 (`14cae190a2`), merged into `routing` as
`80d07c2e58`; `routing` at `89d713b3ce` with the follow-ups below. Phase-end check on the Local
Build Server against `main` (`CHECK EXIT: 0`, 19 min): solidcore 350 passed, app 11,566 passed.

What the 0.75 sync changed for Routing:

- The model cache key moved into `apps/solidcraft-cli/evaluation_source.rs`; `feature-routing` is
  keyed there, and `cargo xtask cache-key` reads that list (`crates/io/evaluation-crates.txt` is gone).
- The ribbon tables moved to `crates/engine/src/ribbon.rs`, the Routing tab's with them.
- Pick kinds are bits now: a toolpath line is `selection::TOOLPATHS`, picked in every mode.
- The new kernel refuses a ray that grazes a curved side (status 1001): 3D toolpaths read such a
  ray again moved 1e-5 mm across (`grazed_height`), the highest answer kept.
- Every command must be registered in `tools::REGISTRATIONS`. The 42 Routing commands that open
  no tool have reasons. The 25 that open a form are exempt in the fork
  (`xtask/viewport-routing-forms.txt`), the owner's choice (2026-12-28), until SolidCraft registers
  its own tools; this has to be undone before any upstream PR.
- AGENTS.md: two rules joined and two check lists shortened, so the Routing skill's row fits the
  router's 5,600 characters (5,584).
- The status bar counts selected toolpaths (`status.selected.toolpath_*`, eight languages).
- Upstream's own, not ours: `a_raised_line_on_a_sloping_face_stays_whole_when_supersampled`
  (viewport-gpu) fails on this Mac. Our catalogs translate "Toolpaths" two ways in Hebrew and
  Japanese; to make them agree.

**Finished:** the plan's phases 1 to 10, the material database, the machine library, and linking by
id. Phase 11, sending the work upstream, has not started.

## Now: the review's build plan

The whole of Routing was reviewed on 2026-12-23 and its findings filed as #108–#124.

| Stage | State |
|---|---|
| 1, safe cutting (#108–#112) | Merged. Its check passed four of five parts; GitHub's machine dropped out during the tests part. Covered by the run of 2026-12-24, below. |
| 2, the plugins keep the design's job | Merged: Lightbox, Cabinet Door and Euro Hinge. |
| 3, warnings and forms (#113, #114) | Merged. |
| 4, forms (#115–#118) | Merged. |
| 5, libraries, regeneration, commands (#119–#121) | Merged. |
| 6, tidy and explain (#122–#124) | Merged, with the plugins' check that their copied files match. |

**Urgent defect, fixed 2026-12-23 (#130, #131):** a Profile could not be given a sketch's edges, and could
not cut the outside of a sketch whose shapes touch. routing-solidcraft #155 and #156. Existing Profiles
of touching shapes now follow their joined outline. Tried in the running app at `5dce9111dd`: the outer
and inner edges and an open line can be picked, and a sketch of touching shapes previews the joined cut.
One of several regions with the same edges can now be picked alone (#132, routing-solidcraft #163), except
one with a spline or an ellipse round it. Tried in the running app at `d288283b2f`: each area of two
overlapping circles that was picked alone was cut on its own line.

**The Carvepath importer is gone** (#133, owner, 2026-12-23: "drop it entirely. no longer needed").

The Toolpath form sorts picked shapes into sources in one place (#135, routing-solidcraft #166): nothing
changes for users. Its GitHub build passed (lint, engine and window).

**Straight Inlay** is a new toolpath (#136, routing-solidcraft #167, `a939c25c1a`): a pocket and a matching
plug with straight walls, cut by one end mill. Its icon was approved by the owner on 2026-12-24.
**V-Carve Inlay fixed** (#147, routing-solidcraft #168, `5a1d35d4f2`): the plug of a shape inside another's
hole was cut away. A margin of 0 is now refused, and a plug too near the sheet's edge is refused or said.
GitHub runs 51505840593 and 51513077507 passed on the merged commits.

**All the other toolpath types are merged** at `05458d0ce9` (owner, 2026-12-24: "continue through the remaining toolpath types without
stopping"), listed in #60. Two sessions share them and review each other's work: keyhole slot (#137),
texture (#138), moulding (#139), sketch carving (#142) and drag knife (#144) in one; array copy (#140),
merge (#141), laser picture (#143), drill bank (#145) and rotary rounding (#146) in the other. The owner has
approved every new icon.

| Toolpath | State |
|---|---|
| Array copy (#140) | Merged, #170, `d84ec2aa0e` |
| Merge (#141) | Merged, #172, `5a137c5d00` |
| Laser picture (#143) | Merged, #176 `39d9476d52`. Not tried on a real laser yet |
| Drill bank (#145) | Merged, #177 `52be0aa3ec` |
| Rotary rounding (#146) | Merged, #178 `cdfb4c4fb2`. Not tried on any real machine |
| Keyhole slot (#137) | Merged, #181 `25247e43ac`. Not cut on a real machine yet |
| Texture (#138) | Merged, #179 `6d78f0d57b`. Not cut on a real machine yet |
| Moulding (#139) | Merged, #182 `45b96d572b`. Not cut on a real machine yet |
| Drag knife (#144) | Merged, #183 `a8df67425c`. Not cut on a real machine yet |
| Sketch carving (#142) | Merged, #180 `05458d0ce9`. Not cut on a real machine yet |

The last five were built together: GitHub run 51592853589 passed on `0686ca47af`, which differs from
`05458d0ce9` only by a leftover backup file, since deleted.

Also merged on 2026-12-24: #174 (#150), #175 (#151, `e1ead6543e`) and #173 (#149, `7cb302c311`).

**The Routing tab's UI rework** (#169–#172, planned from the 2026-12-25 UI/UX review), all merged into
`routing`. Each passed its GitHub build (lint, engine, window), and each review is on its issue.

| Issue | What | Merged |
|---|---|---|
| #169 | The Toolpaths panel is gone; the Browser's Toolpaths folder holds its rows and actions | merged earlier (see #169) |
| #172 | Ribbon sections Sketch, Job, Libraries, Toolpaths, Output; Machine Setup renamed **CNC Setup** (owner, 2026-12-25); the Tool Library button and panel named **Tools** (owner confirmed, 2026-12-27) | routing-solidcraft #195, `ae001bd6cb` |
| #170 | Tools, Materials and Machines built from the UI kit, docked as three tabs of one card on the right, shown on the Routing tab only; New in the header, the rest in its ⋯ menu; empty job chips read "No material" / "No machine" | routing-solidcraft #196, `3f2fd05152` |
| #171 | Drag a toolpath row in the Browser to change the cutting order (one undo step; Esc cancels) | routing-solidcraft #197, `fe694d84fc` |
| #179 | Job Setup's *Manage materials…* button removed; the Materials panel is on the ribbon | routing-solidcraft #198, `d941853d43` |
| #180 | A new job's Job Setup opens with *Size to part* off, so Width and Height show until it is turned on (the engine command still fits the part) | routing-solidcraft #198, `d941853d43` |

**Follow-ups, merged on 2026-12-27.** Each was reviewed on its issue. The last several were checked
together on this Mac instead of GitHub: lint passed every step, the feature crate's 196 tests and the
engine's 1,014 Routing and schema tests passed, and the window's Routing tests passed (see below for the
one failure, which is not ours).

| Issue | What | Merged |
|---|---|---|
| #173 | A toolpath that needs attention is drawn differently from an up-to-date one | routing-solidcraft #200, `cf6b3a1785` |
| #174 | The GitHub build runs the ribbon's help and layout tests | routing #182, `9e63042155` |
| #175 | The flaky form test `a_form_warns_of_what_the_export_asks_about` fixed | routing-solidcraft #199, `e3faed2ce4` |
| #177, #178 | Drag toolpaths below the last row, and several at once | routing-solidcraft #201, `cc6bf6f2bf` |
| #188 | The routing skill trimmed under upstream's 3,600-character limit (detail in `reference.md`) | routing-solidcraft #202, `6bf9975d06` |
| #187 | A drop below the last shown toolpath, also during a multi-drag | routing-solidcraft #205, `ac1c5c7a44` |
| #189 | The Edit Tool drawing scales an inch tool correctly (a ⅛" end mill was drawn about 5 px wide) | routing-solidcraft #207, `51978163f7` |
| #186 | Delete on a Tools, Materials or Machines row asks about that row and no longer also deletes the selected body | routing-solidcraft #204, `1169d7dad5` |
| #185 | German and Korean for all Routing text (736 strings) | routing-solidcraft #203, `be5f35566e` |
| #183 | The needs-attention sign: 20 px on a round backing (look approved by the owner) | routing-solidcraft #206, `838f7dee1b` |
| #190 | Inch callouts on the Edit Tool drawing give the size exactly (0.125, not 0.12) | routing-solidcraft #208, `becfa89b79` |
| #191 | The Delete guard counts only a list drawn in the same window (popped-out panels) | routing-solidcraft #211, `9613dc5bce` |
| #192 | The Edit Tool drawing's flute callout stays inside the figure | routing-solidcraft #210, `1aa825f999` |
| #184 | New toolpath forms end in Cancel · Apply · Done (owner, 2026-12-27); Apply and Done wait for a pick | routing-solidcraft #209, `e932878fca` |
| #194 | Test only: Enter with nothing picked shows "Pick what to cut" (it was never shown raw) | routing-solidcraft #212, `36375ae3f6` |
| #195 | Test only: the figure's callout test installs the catalogs (failed under nextest) | routing-solidcraft #213, `7b3075f4c5` |

Open follow-up: #193 (very long translated callouts on the Edit Tool drawing). The German and Korean text would benefit from a
native read; "V-카브" in particular.

**Fails on this Mac only:** `prefs::settings_search_tests::every_preferences_setting_has_a_tooltip`
(ui-egui), on the Mac-only "Cmd + modifiers" setting. No Routing change touches it. The setting exists only on macOS,
so GitHub's Linux build never runs that case.

**Phase-end check passed** on the Local Build Server, on `routing` at `7b3075f4c5` against `70b48f8555`
(before the 2026-12-25 merges), so it covers the UI rework and all the follow-ups above: `CHECK EXIT: 0
(in 20 min)`, app tests 5,795 passed, solidcore 350 passed. The first run that day (at `e932878fca`)
failed one test, fixed by #195.

## Roughing and finishing (2026-12-31)

- **#202, merged:** in a per-tool export, a toolpath that cuts with more than one tool names each file with its role, `(Rough)` or `(Finish)`, numbered where several tools share a role. routing-solidcraft #218, merged as `10fa3ce6ff`. A 3D finish's bigger tools are now named `(finishing N)`, not `(clearing N)`. A renamed two-tool molding's roughing takes the new name.
- **#205, next (owner's decision, 2026-12-31):** roughing and finishing are never combined in one toolpath.
  - A finishing pocket names an earlier toolpath and cuts what its tool left: walls and corners only, no floor.
  - V-carve clearing becomes its own toolpath too.
  - Existing designs with more tools or clearing tools stay as they are.
  - Cabinet Door follows in cabinet-door #33.
- **Found by #218's builds, not caused by it:**
  - #203: `xtask app-geometry` fails on `routing` over the tool change spot's maths (#217).
  - #206: the window test `the_libraries_dock_together_and_leave_with_the_routing_tab` fails at 900 × 600.
  - #204 is a small rename nit moved out of #202's review.

## Builds

- **GitHub build minutes are nearly used up** (2026-12-23): builds run on the Local Build Server and the
  Mac, one at a time on each.
- **Limits on long builds are lifted from 2026-12-23 to 2026-12-26** (owner). They apply again from
  2026-12-27.
- `d288283b2f`, on the Mac: clippy on the Routing packages, the feature and core tests, 45 `doc` Routing
  and 228 `doc` format tests, 200 Routing engine and 796 schema tests, 188 window Routing and 361 preview
  tests, the forms' screenshots and the repository checks, all passed. The feature, core, engine, schema
  and 188 window tests ran one test-only fix earlier.
- #156 on the Local Build Server (`205c2f1375`): every step passed.
- **2026-12-24, 01:17 to 02:03**, on the Local Build Server: the phase-end check of stages 1 to 6
  (`base=phase-base/stage-1`, `e848dcccaf`) **failed**, and so did the full CI after it. Two causes:
  - one app test, `manage_dialogs_tests::a_blank_design_seeded_earlier_takes_the_library_opened_last`.
    It's a real bug: a blank design kept the first library it was given when New Design ran with another
    one remembered, because the library id that #98 added was left out of the check (#151,
    routing-solidcraft #175);
  - the full CI stopped at its assets step on the missing attribution row for `routing_machine_list.svg`
    (#149, routing-solidcraft #173).

  Every other step of the check passed. #175 and #173 are merged since. Both run again once
  the laser picture and the drill bank are in.
  Clippy over both whole workspaces on the Mac passed at `d288283b2f`.
- **2026-12-24, on GitHub**: the phase-end check at `52be0aa3ec` (laser picture and drill bank in),
  run 51546050202. Four of its five parts passed. `tests` failed on 1 of 5,317:
  `skills::tests::this_repository_passes`, because the Routing skill page had passed 3,600 characters
  (#154, fixed in routing-solidcraft #185). The run stopped there, with 79 tests not started. It ran again at
  `05458d0ce9`, with all the new toolpath types in, and **passed**: run 51598966143, all five parts (the
  window part on its second try, after GitHub lost its first machine).
- **2026-12-24, the full CI** on the Local Build Server, against `phase-base/stage-1`. It found four slips
  that the PR builds and the phase-end check don't look for: icon line styles (#156), British spelling (#157; the button
  is now "Molding"), a window in a tool panel's file and the generated icon list (#158), and 18 commands
  missing from the kernel-case list (#159). All are fixed and merged at `70b48f8555`. At `bec3608a47` it
  passed steps 1 to 18, and 42,465 of 42,473 tests. The 8 failures are known: 6 on SolidCraft's own list and
  2 from #86. Those 2 aren't on SolidCraft's list, so the run is marked failed and stops at step 19; the
  three steps after it were run on the Mac at `ef50a46289`, the merged code, and passed.
- PR builds now run the quick ones of these checks (#160).

## Open questions

Answered by the owner on 2026-12-27:
- #176: the libraries open as tabs of one card (the current default). The Job Setup form question went away with #179.
- The name **Tools** for the Tool Library (#172) stays.
- #181: a new job's material size stays at a fixed 300 × 200 mm; it is not taken from the part.

No questions are waiting for the owner now.

## Waiting

- #61: when SolidCraft gives canvases permanent ids, Routing's links to canvases must convert too.
- #86: four upstream tests fail on GitHub's Ubuntu 26.04 machine in the full CI.
- **Provisional choices on the new toolpath types**, for the owner to confirm or change:
  - The starter drag knife (#144) has no cutting data, because there is no card, vinyl or foam material
    yet. Adding such materials is the owner's call.
  - A drag knife always runs with the spindle off (speed 0, M5). A drag knife whose cutting data asks for
    a speed is refused in the library.
  - The laser picture (#143) has not been tried on a real laser yet.

## Found in the old projects

Nothing new. Those found while porting are in HISTORY under the same heading.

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
