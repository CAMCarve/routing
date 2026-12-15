# Parity report — Carvepath's features in the native Routing tab

Written 2026-12-14 for work package P10.2. It answers one question: **where is every piece of
Carvepath in SolidCraft, and what proves it is there and tested?**

The map itself is [`CARVEPATH_INVENTORY.md`](CARVEPATH_INVENTORY.md): every public item, test and
form field of Carvepath (engine 8,482 lines + exporter 595 + the plugin's manifests), each tagged
**M** (maths → `solidcore-toolpath`), **C** (choice → `crates/feature-routing`), **W** (writer →
the phase-2 writer), **X** (plugin workaround, not ported — the native behaviour replaces it) and
given its native home by work package. This report verifies that map:

- §1 shows every row of the plan's §3 impediments table true — the reviewer's phase-10 checklist;
- §2 walks the inventory's §1 (public API) item by item: its native home and the test or review
  that proves it;
- §3 accounts for all 140 of Carvepath's tests — ported (with the native test's name), covered by
  a golden, replaced, or dropped with the reason;
- §4 walks the inventory's §3 (the exporter crate) row by row;
- §5 walks the inventory's §4 (the form fields) to their native homes;
- §6 lists the oracles and how to re-run them.

Test names are native (SolidCraft) tests unless a row says "oracle" (Carvepath's). Reviews are
`reviews/<wp>.md` in this repo; PRs are on `CAMCarve/routing-solidcraft` unless noted. Where a
work package was merged under the owner's overnight rule without a review, the evidence is the
code and the tests, named.

---

## 1. The plugin impediments (plan §3) — every row shown true

The plan's §3 table lists what the plugin could not do and what the native tab must do instead.
Every row, with the native behaviour and its evidence.

| # | Plugin impediment | Native behaviour | Evidence |
|---|---|---|---|
| 1 | Toolpaths can't be drawn in the 3D view, so they are 3D sketches with a drawing budget | Toolpaths draw as a viewport overlay — cuts, plunges, rapids, direction — never as sketches, never costing design features. The overlay decimates dense lines instead of budgeting them (the inventory's drawing-budget tests are X). | `crates/ui-egui/src/routing_overlay.rs`; tests `a_computed_toolpath_draws_its_moves`, `stale_toolpaths_draw_faint_and_off_ones_not_at_all`, `an_unrelated_edit_reuses_the_thinned_lines`, `side_2_is_drawn_where_it_was_drawn`; scenarios `routing_*.json` (7) |
| 2 | Dropdowns can't list the design's names (fixed T1–T99) | Tool pickers list the design's tool library with names, sizes and cutting data; export lists the design's toolpaths. | `the_picker_lists_only_suitable_tools` (dialogs_routing_2d); `the_menu_row_opens_the_dialog_over_the_jobs_toolpaths`, `params_name_the_ticked_toolpaths_and_the_grouping` (dialogs_routing_export); `list_reports_toolpaths_in_order_with_their_state` (engine routing_tests) |
| 3 | Panel buttons can't be greyed out | Every `CommandSpec` carries an `enabled` rule (`crates/engine/src/cmd/mod.rs`); buttons grey out with a tooltip saying why; the toolpath list reports each toolpath's state and why. | `the_greyed_buttons_say_why` (routing_panel); `list_reports_toolpaths_in_order_with_their_state`; the icon audit's tool-panel surfaces record `enabled=… reason=…` for every command (`icon_audit.rs:396`) |
| 4 | Panels open at 320 px and don't fit their content | Panels use the shared panel runtime (`crates/ui-egui/src/panel_runtime/`) and report their content size; window sizes are bounded and tested for every command. | `reviews/P5.1.md`; `window_widths::command_dialogs_shrink_to_their_content_within_limits`, `ui_layout` (ui-egui integration tests — both iterate every command, the routing panels included) |
| 5 | Panels refresh only when the plugin runs | Panels read the document on every frame; status follows every edit; the adoption tick runs per frame with a session-uid guard. | `the_panel_lists_rows_with_state_tool_and_estimate`, `move_up_changes_the_cutting_order` (routing_panel); P6.5 adoption tick (`routing.toolpath.adopt`, STATUS.md 2026-12-14) |
| 6 | No row highlight, no choosing a panel's open tab | Native selection both ways: picking a toolpath row selects it and highlights its overlay; clicking the overlay picks the row. | `clicks_near_drawn_lines_pick_their_toolpath` (routing_overlay); routing_panel + routing_overlay selection (P6.x) |
| 7 | Form sections always start open | Dialog sections start folded or open as each dialog chooses, and remember the user's choice (shared dialog runtime, P5.2/P5.3). | `a_tall_form_opens_unscrolled_with_its_hint_not_an_issue` (dialogs_routing_2d); `reviews/P5.2-and-3D.md` |
| 8 | Every command opens a dialog | Commands with no settings act at once; a toolpath kind with no dialog (the laser row) opens nothing — its parameters are edited through the command. | `def_of_kind` returns `None` for kinds without a dialog (dialogs_routing_2d); `window_widths` runs `ui.start` for every command and bounds only what opens |
| 9 | Preview checkbox in every dialog | Live preview of the toolpath while the dialog is open, computed in the background from the form's values. | `preview_lines` (routing_overlay) draws what `routing.toolpath.paths` computed for the dialog's form; dialogs_routing_2d's header; P6.1 (STATUS.md) |
| 10 | Hidden fields, user-storage snapshots, hooks that can't write | Dialog state is plain Rust state. | dialogs_routing_2d's form state; `an_edit_reopens_filled_and_keeps_what_it_does_not_show`, `an_edit_keeps_a_tool_the_design_no_longer_holds` |
| 11 | A renamed toolpath becomes a copy | Toolpaths have stable ids (`ToolpathId`, `crates/feature-routing/src/job.rs`); the name is a property; a rename keeps the id and the fingerprint. | `import_updates_a_toolpath_of_the_same_name_and_keeps_its_id_and_state` (engine import tests); `toolpaths_are_renamed_moved_and_deleted_one_undo_step_each` (engine routing_tests); `a_rename_does_not_stale` (doc fingerprint tests); `routing.toolpath.rename` |
| 12 | Manifest size limit, `$defs` | Gone: no manifest. The routing family is a Rust command crate (`crates/engine-routing`) registered in the command registry; forms are Rust code, not JSON. | `crates/engine-routing/src/lib.rs` (`COMMANDS`, the `CommandSpec` table); `window_widths`/`ui_layout` iterate the registry, not a manifest |
| 13 | Exporter must be a separate plugin | One built-in export: `routing.export_gcode` + the Export G-code dialog. | `crates/engine-routing/src/export.rs`; `ok_writes_the_ticked_toolpaths_and_says_where`; P7.1 (PR #46) |
| 14 | Folder grants, re-approval after updates | Tool libraries are app data; no grants. | P4.2; `a_new_library_starts_from_the_starter_set_and_the_design_takes_its_tools`, `import_copies_a_library_file_into_the_folder_once`, `stray_files_never_stop_the_libraries_being_listed` (engine routing_tests) |
| 15 | Add-ons need Carvepath's hash and folder, nested runs reach no folder | Add-ons call `routing.*` commands by id like any host command. | [`ADDON_MIGRATION.md`](ADDON_MIGRATION.md); the three add-on repos (`CAMCarve/euro-hinge`, `cabinet-door`, `lightbox`) each merged against this tab |
| 16 | Out-of-date check only when a panel refreshes | Each toolpath's inputs are fingerprinted (sources' exact geometry, parameters, tool, setups); a design edit marks it stale at once. | `an_unrelated_edit_leaves_the_toolpath_up_to_date`, `moving_a_picked_curve_makes_it_stale`, `solver_noise_and_flags_do_not_count`, `a_setup_change_makes_it_stale`, `a_parameter_or_tool_change_makes_it_stale` (doc routing_fingerprint_tests); the rules ported Carvepath's oracle rule for rule (P3.3, PR #16, `reviews/P3.3.md`) |
| 17 | Toolpaths are one metadata blob | Toolpaths are typed document data with their own format version: `Document.routing`, one pending format file per change. | `crates/doc/src/routing.rs`; `crates/doc/src/format/pending/routing-{job,sources,toolpath-enabled,toolpath-inputs}.rs`; `routing_round_trips_through_a_design`, `duplicate_toolpath_ids_are_renumbered_on_load`, `hostile_routing_shapes_are_refused` (doc routing tests; P2.1/P3.1) |

All seventeen rows hold of the tab as it stands on `routing` (P8.1's laser merged on top changes
none of them; it adds row 1's overlay for the laser kind and row 2's picker entry for a laser
tool, both by the same machinery).

---

## 2. The features (inventory §1) — home and proof

The inventory's §1 lists every public item of Carvepath's engine (11 files, 8,482 lines) with its
tag and native home. This section verifies the map module by module: the native home, and the test
or review that proves it. Per-item rows stay in the inventory; here the proof is at module level,
named.

| Carvepath file | Native home | Proof (named) |
|---|---|---|
| `lib.rs` (899) — types, regions, sketch reading, V-carve | `solidcore-toolpath`: regions, curve chaining, V-carve geometry (constrained Delaunay medial axis), `max_inscribed_radius` | `curves_chain_into_open_and_closed_paths`, `chain_loop_joins_curves_into_a_closed_polyline`, `chain_loop_refuses_a_gap_and_an_open_end`, `the_largest_inscribed_circle_of_a_rectangle_is_its_half_width`; the lettering family `ob_lettering_carves_two_regions_and_skips_counters`, `ob_groove_never_cuts_past_the_letter_edges`, `ob_depth_matches_stroke_width`, `rectangle_centreline_depth_is_exact`, `max_depth_clamps`, `an_empty_region_contains_nothing`; `vcarve_spec_refuses_bad_parameters_with_upstreams_messages` (P1.1–P1.3; P1.3 as PR #3) |
| `ops.rs` (2,373) — tools, paths, the 2D operations, arcs | `solidcore-toolpath`: profile/pocket/drill/chamfer/inlay/flute/prism/thread maths, arc fitting, ticks; `feature-routing`: `job_tools_group_consecutive_runs`, the writer | profile: `profile_outside_keeps_the_tool_radius_off_the_part`, `profile_climb_and_conventional_run_opposite_ways`, `profile_tabs_hold_the_part`, `profile_ramps_in_at_the_angle`, `profile_final_pass_leaves_a_skin_then_takes_it_off_at_full_depth` (15 in all, P1.2); pocket: `pocket_offset_clears_around_an_island`, `pocket_raster_clears_around_an_island`, `pocket_too_small_for_the_tool_is_an_error` (P1.2); drilling: `drilling_pecks_every_circle_to_depth`, `drilling_filters_by_diameter_and_chip_breaks`, `drilling_carries_its_dwell_time` (P1.4); chamfer/inlay: `chamfer_depth_and_offsets`, `chamfer_inside_a_hole_goes_into_the_hole`, `inlay_female_and_mirrored_male`, `inlay_rejects_start_deeper_than_pocket` (P1.3); engrave/flute/prism/thread: `quick_engrave_follows_lines_at_depth`, `fluting_ramps_in_and_out`, `prism_peaks_at_the_surface_by_default`, `internal_right_hand_thread_climbs_counter_clockwise`, `external_and_left_hand_threads` (P1.4/P1.3, PR #5); arcs and ticks: `ticks_point_the_way_the_tool_moves`, `points_along_a_circle_are_one_arc_turning_their_way`, `a_nearly_straight_arc_turns_the_way_its_points_go_round_the_centre`, `a_steady_ramp_around_a_circle_is_one_helical_arc`, `lines_coarse_polygons_and_uneven_depths_are_not_arcs` (P1.5, PR #6); pass order: `a_pocket_of_several_shapes_finishes_each_before_the_next`, `passes_are_joined_by_the_moves_between_them`, `stay_down_never_links_across_an_island` (P1.2); tool geometry: `exact_profiles`, `a_tapered_ball_nose_steps_over_a_fraction_of_its_tip` (P1/P2.1) |
| `clearing.rs` (73) | `solidcore-toolpath` (P1.2) | `no_flat_tool_means_no_clearing`, `rectangle_floor_is_pocketed_and_walls_traced`, `ob_clearing_stays_off_the_walls`, `stepdown_makes_layers`, `floor_passes_skip_what_the_end_mill_cleared`, `narrow_floor_gets_vbit_floor_passes_with_low_ridges`, `layer_step_splits_the_depth_into_whole_layers` |
| `job.rs` (740) — the job model, staleness | `feature-routing` (the job model, P2.1) + `doc` (the document data, P3.1) + fingerprints (P3.3) | `a_job_round_trips_through_json`, `job_tools_group_consecutive_runs`, `ids_come_from_names_and_stay_unique`, `a_toolpath_keeps_its_most_recent_results`, `a_queued_regeneration_keeps_the_ids_it_will_reach` (feature-routing); `routing_round_trips_through_a_design`, `duplicate_toolpath_ids_are_renumbered_on_load`, `hostile_routing_shapes_are_refused` (doc); the staleness rules: §1 row 16's six fingerprint tests, ported Carvepath's oracle rule for rule (`reviews/P3.3.md`, PR #16) |
| `relief.rs` (1,102) — heightmaps, 3D roughing/finishing, body reading | `solidcore-toolpath` (P1.6) + the engine's 3D commands | `contours_of_a_disc`, `compensation_matches_brute_force`, `roughing_stays_above_allowance_and_reaches_the_floor`, `roughing_clears_the_background`, `finishing_follows_the_surface`, `heightmap_from_samples_places_the_model`, `a_bodys_sides_are_cut_down_to_the_floor_all_round` (v0.1.5's border fix), `odd_limits_thin_nothing`, `a_hairline_is_not_lost_between_samples`; the 3D toolpaths end to end: `a_dome_is_roughed_in_levels_and_finished_over_its_top`, `model_depth_and_lowering`, `the_setup_lowers_the_model_into_the_material` (feature-routing), `routing_3d_from_body.json` (scenario). Mesh sampling was dropped by decision #2 (2026-12-11): native reads bodies with exact `Body::fire_rays` |
| `image.rs` (501) — grayscale images, photo V-carve | `solidcore-toolpath` (P1.6) + `feature-routing` (P4.3 image toolpaths) | `image_reliefs_map_white_to_the_top`, `photo_grooves_follow_darkness`, `photo_grooves_lift_over_long_white_runs`, `shrinking_a_relief_keeps_thin_ridges`, `photo_vcarve_carves_black_where_grooves_meet`, `an_image_relief_is_white_at_the_top_and_black_its_depth_down`, `photo_params_flatten_their_place_and_round_trip`; the plugin's keep-cache/blob machinery is X (native reads images through the workspace's I/O) |
| `library.rs` (591) — tool database format and starter set | `feature-routing` (P2.2) + the engine's library commands (P4.2) | `starter_library_is_valid_and_round_trips`, `tools_are_found_by_id_name_or_number`, `a_tool_shows_its_own_units`, `the_starter_set_has_its_own_speeds_per_tool_and_material`, `an_export_for_another_material_takes_its_feeds_and_speed`, `use_library_tool_takes_the_libraries_shape`, `merged_tools_replace_by_id_and_new_ones_go_home`, `tools_round_trip_through_json` (feature-routing, PR #11); `a_new_library_starts_from_the_starter_set_and_the_design_takes_its_tools`, `import_copies_a_library_file_into_the_folder_once`, `stray_files_never_stop_the_libraries_being_listed`, `open_and_save_carry_tools_between_the_design_and_its_library`, `a_library_never_brings_or_takes_a_tool_number_clash` (engine, P4.2) |
| `estimate.rs` (210) — cut-time estimates | `solidcore-toolpath` (P1.7) + `feature-routing` | `feeds_rapids_and_dwells`, `arcs_and_helices`, `comments_line_numbers_and_stops`, `durations_read_as_people_say_them` (solidcore); `the_estimate_covers_the_cut_and_counts_the_stops`, `deepest_counts_every_move_of_every_pass`, `the_cut_length_counts_feed_moves_within_passes` (feature-routing) |
| `laser.rs` (452) | **P8.1** (PR #54): `solidcore-toolpath/src/laser.rs`, `feature-routing/src/laser.rs`, the writer's `laser_gcode`, the command `routing.toolpath.laser_profile` | `outside_is_offset_by_half_the_kerf_and_stays_at_z0`, `holes_are_cut_before_their_outline_and_passes_repeat`, `bridges_leave_gaps_of_their_length`, `a_shape_smaller_than_the_kerf_is_refused` (solidcore); `the_program_never_moves_z_and_scales_power`, `circles_become_arcs`, `air_assist_codes_only_when_set`, `a_carvepath_laser_entry_reads`, `a_laser_is_checked_by_its_own_rules` (feature-routing); `laser_profile_refuses_a_router_tool`, `laser_profile_toolpath_computes_through_paths` (engine); the golden `laser-xtool-d1.nc` byte for byte except the product line |
| `setup.rs` (776) — job and machine setup, post, dialects | `feature-routing` (P2.1) + the writer (P2.3) + the setup dialogs (P5.2) | `datum_points_and_z_shifts`, `placing_moves_the_job_to_its_datum_and_z_zero`, `job_setup_defaults`, `machine_setup_defaults`, `older_setups_read_with_the_new_fields_defaulted`, `a_setup_saved_before_the_spindle_start_choice_keeps_its_wait`, `the_model_placement_is_the_job_setups_with_older_designs_read_from_the_machine_setup`, `g_code_units_follow_the_job_s_until_a_machine_setup_is_saved`, `dialect_defaults_to_grbl_and_only_marlin_lacks_m6`, `a_cut_past_the_bed_or_off_the_material_is_warned_about`, `a_cut_deeper_than_the_tool_is_warned_about_with_its_warnings`, `a_double_sided_job_writes_each_side_in_turn`, `side_2_is_drawn_back_where_it_was_drawn` (feature-routing); the W-tagged Carvepath tests are the goldens (`no-setup`, `m6-inch-wait`, the pause/wait/none spread); the dialogs: `job_setup_write_creates_the_section_and_fills_the_defaults`, `machine_setup_write_creates_the_section_with_defaults_in_the_job_units`, `setups_refuse_values_the_model_refuses` (engine, P5.2) |
| `store.rs` (170) — chunked metadata blobs | **X — not ported.** Native designs keep routing data as typed document data (`doc`), images through the workspace's I/O; there is no plugin store | the X rows of inventory §1's `store.rs` table; D2 (heightmaps not saved) |

The writer (Carvepath's `job_gcode_post` and the exporter's program assembly) is verified by the
golden gate: `the_writer_s_output_matches_the_golden_files` compares 15 programs byte for byte
against `tests/data/gcode/*.nc` — every dialect branch (grbl, mach, masso, linuxcnc, marlin),
inches, arcs, tool changes with pause and M6, dwell, home moves, the V-carve's not-in-database
comment, and the laser program (P2.3, PR #12; the laser golden in P8.1).

---

## 3. The 140 tests — the account

The inventory's §2 maps every one of Carvepath's 140 tests (129 integration + 11 inline) to its
work package, row by row, with the tag that says why. The account, per file:

| Carvepath file | Tests | The account |
|---|---|---|
| `tests/engine.rs` | 17 | 15 ported as maths (P1.1–P1.3; 14 kept their names — the table above names them); `gcode_is_well_formed` and `two_tool_gcode_orders_clearing_first_with_a_pause` are covered, not ported: their whole-program assertions are byte for byte in the goldens, and both names exist natively in `feature-routing` |
| `tests/gcode_golden.rs` | 1 | ported as the gate: `the_writer_s_output_matches_the_golden_files`, 15 golden files including `laser-xtool-d1.nc` (P2.3; the laser golden in P8.1) |
| `tests/image.rs` | 8 | 3 ported (`shrinking_a_relief_keeps_thin_ridges`, `image_reliefs_map_white_to_the_top`, `photo_grooves_follow_darkness`, P1.6); 5 X — the decoder, keep-cache, blob splitting, legacy migration and chunk tests are the plugin's metadata machinery, replaced wholesale (inventory §2's image rows) |
| `tests/job.rs` | 14 | 11 ported or covered (`job_round_trips_through_json` → `a_job_round_trips_through_json` + P3.1's doc tests; `partial_settings_fill_from_defaults` → `partial_params_fill_from_defaults`; `list_editing`; the inlay family; `each_toolpath_keeps_its_time_until_it_goes` → `a_toolpath_keeps_its_most_recent_results`; `a_v_bit_toolpath_takes_its_bit_s_diameter_from_the_library` → `use_library_tool_takes_the_libraries_shape`); 2 X→rules (the staleness oracle and `a_body_s_source_is_its_shape` — the *rules* ported rule for rule in P3.3, the mechanism native); 1 X (`deleting_a_drawing_deletes_its_toolpath` — no drawings) |
| `tests/library.rs` | 9 | 5 ported in PR #11 under their own names (§2's module row); 4 gate maths that lives elsewhere (profile heights, stepover, tapered valley, check tools) — their native halves are `exact_profiles`, `a_tapered_ball_nose_steps_over_a_fraction_of_its_tip`, the compensation tests, `check_refuses_what_it_cannot_cut` |
| `tests/ops.rs` | 47 | 42 ported as maths: profile 15, pocket 6, drilling 3, chamfer 2, inlay 2, ticks/arcs 5, pass order 6, simplify 3 — §2's module row names them; 3 covered by the goldens (the job G-code pair and `an_outside_profile_writes_its_corners_as_arcs`, which counts the writer's G2/G3 lines — in the writer's oracles); 2 X — the drawing-budget tests (`a_dense_drawing_is_simplified_to_fit_a_sketch`, `a_drawing_that_cannot_fit_is_cut_short_and_says_so`), replaced by the overlay's decimation (§1 row 1) |
| `tests/ops2.rs` | 7 | all 7 ported: `quick_engrave_follows_lines_at_depth`, `quick_engrave_fill_covers_the_shape`, `fluting_ramps_in_and_out`, `prism_peaks_at_the_surface_by_default`, `internal_right_hand_thread_climbs_counter_clockwise`, `external_and_left_hand_threads` (P1.3/P1.4); `thread_gcode_rises_one_pitch_per_turn` in the writer's oracles (`tests/writer_oracles.rs`, P2.3) |
| `tests/paths.rs` | 1 | ported: `curves_chain_into_open_and_closed_paths` (P1.1) |
| `tests/relief.rs` | 11 | 7 ported (§2's relief row); `pick_replies_keep_the_named_body` X (native queries the kernel in-process); `meshes_are_sampled_from_above` dropped by decision #2 (exact ray casting instead); `bodies_within_the_budget_are_read_as_meshes` and `height_maps_survive_encoding` X (host read paths; D2) |
| `tests/setup.rs` | 14 | 8 ported under native names (§2's setup row); 5 covered by the goldens (`no-setup`, `m6-inch-wait`, the V-carve comment, the pause/wait/none spread, `plunge_gap_rapids_down_before_feeding_in`'s Z2 rapids); 1 X (`setup_is_found_in_a_large_reply_without_parsing_all_of_it` — the plugin's reply parsing) |
| inline `src/estimate.rs` | 4 | ported (§2's estimate row, P1.7) |
| inline `src/laser.rs` | 7 | all ported in P8.1 (§1's inventory laser row; 4 solidcore, 3 writer, the router refusal at the command, plus one new refusal test) |

Nothing is unaccounted: 140 rows, each tagged **port / cover / X / drop** with a reason, in the
inventory §2 and summarised here. The X and drop rows are the plugin's workarounds (metadata,
store, grants, reply parsing, drawing budget) — the native tab replaces them wholesale, which is
what §1's seventeen rows say.

---

## 4. The exporter (inventory §3) — every row shown true

The exporter crate (595 lines) is the export planner plus its WIT plumbing. Every row, with its
native home and test (all in `crates/feature-routing/src/export.rs` unless noted):

| Inventory row | Native home | Test |
|---|---|---|
| `pub struct Split` (45) | the Export dialog's files choice (toolpath/tool/job), P7.1 | `the_split_choice_parses` |
| `fn require_job` (70→151) | the export refuses without a sound job setup | `export_needs_a_valid_job_setup` |
| `fn file_plan` (85) | the file list the dialog writes | `a_file_for_each_toolpath_is_named_after_it`, `a_file_for_each_tool_is_named_after_its_toolpaths`, `one_file_for_the_job_and_a_set_per_side`, `export_files_needs_a_job_and_something_to_cut` |
| `fn file_safe` (152) | names sanitised for the file system | `names_are_safe_for_files` |
| `fn material_note` (143, P8) | the sender's material note in a laser file | `a_laser_file_says_where_the_material_is` |
| `fn lasers_within` (161, P8) | laser cuts must stay on the material | `laser_cuts_must_stay_on_the_material`, `laser_and_router_never_share_a_file` |
| `fn program` (124) | the program assembly, warnings as comments, the laser branch | `job_gcode_notes` (`gcode.rs`); the goldens |
| file extensions | the controller's extension per dialect | `files_take_the_controller_s_extension` |
| `pub fn zip` (376) | **reused, not ported**: `crates/io`'s `safe_zip.rs` (D3) | `crates/io`'s safe-zip tests; the export command writes through it |
| `zip_holds_the_files_as_stored` | dropped with the hand-written encoder (D3) | — |
| `stored_job`/`job_ops`/`side_ops`/`export_files`, WIT `impl`/`export!` | X — plugin metadata reads and host recompute; native: document data + in-process recompute | the engine's export tests: `export_gcode_writes_the_job_as_the_golden_program`, `export_gcode_places_the_job_at_its_datum_and_z_zero`, `export_gcode_splits_names_and_writes_files`, `export_gcode_refuses_what_it_cannot_write`, `export_answers_from_the_kept_result_with_the_same_program` |

All ten of Carvepath's exporter tests are accounted: nine ported (one under a native name,
`require_job`'s test as `export_needs_a_valid_job_setup`), one dropped with the encoder (D3); the
two P8-tagged ones arrived with P8.1.

---

## 5. The form fields (inventory §4) — every field to its native home

The plugin's manifests (21 main entries + the exporter's) become native dialogs, commands and
panels. The mapping, by entry:

| Carvepath entry | Native home | Proof |
|---|---|---|
| 14 toolpath forms (§4.3) | `def_of_kind` (`dialogs_routing_2d.rs:407`): PROFILE, POCKET, DRILL, CHAMFER, QUICK_ENGRAVE, FLUTING, THREAD_MILL, PRISM in `dialogs_routing_2d.rs`; VCARVE, INLAY in `dialogs_routing_vcarve.rs`; ROUGHING_3D, FINISHING_3D, PHOTO_VCARVE in `dialogs_routing_3d.rs`; **laser: no dialog** (`Kind::LaserProfile(_) => return None` — its parameters are edited through `routing.toolpath.laser_profile`, as the plan has none) | `every_kind_opens_on_the_engines_defaults`, `the_picker_lists_only_suitable_tools`, `an_edit_reopens_filled_and_keeps_what_it_does_not_show`, `an_edit_keeps_a_tool_the_design_no_longer_holds`, `an_inch_job_shows_inches_and_takes_fractions`, `a_kind_with_no_tool_says_so`, `hostile_values_never_panic` (dialogs_routing_2d); `window_widths`/`ui_layout` bound every dialog that opens |
| job-setup / material-setup (§4.2) | `dialogs_routing_setup.rs` (P5.2) + `routing.job_setup.*` / `routing.machine_setup.*` | `job_setup_write_creates_the_section_and_fills_the_defaults`, `job_setup_write_touches_only_the_fields_given`, `machine_setup_write_creates_the_section_with_defaults_in_the_job_units`, `setups_refuse_values_the_model_refuses`, `a_name_alone_writes_the_name_and_invents_no_setup` (engine); the inch/fraction behaviour: `an_inch_job_shows_inches_and_takes_fractions` — plan §5.4's fractions requirement (§4.6's `length_mm`/`length_text`) |
| tool-library / tool-settings (§4.4) | the Tool Database panel and the Edit Tool dialog (P6.4, PR #44) + `routing.library.*` | `a_new_tool_takes_defaults_a_free_name_and_the_next_number`, `cutting_data_is_the_job_materials_on_the_job_machine`, `tool_edits_that_break_a_rule_are_refused_and_change_nothing`, `a_copy_is_the_same_cutter_with_its_own_name_id_and_number` (engine); `chip_load_and_max_cut_depth` (feature-routing — §4.7's live chip-load hint); the folder grants are X: libraries are app data (P4.2) |
| toolpaths / toolpaths-manage / fieldless (§4.4) | the Toolpaths panel (P6.3, PR #41) + `routing.toolpath.*` commands; `redraw` is X (the plugin must remake from kept forms; native recomputes from the document) | `the_panel_lists_rows_with_state_tool_and_estimate`, `move_up_changes_the_cutting_order`, `the_greyed_buttons_say_why` (routing_panel); `toolpaths_are_renamed_moved_and_deleted_one_undo_step_each`, `regenerate_adopts_and_undo_finds_the_earlier_result_without_computing` (engine) |
| the exporter form (§4.5) | `routing.export_gcode` + the Export G-code dialog (P7.1, PR #46) | `params_name_the_ticked_toolpaths_and_the_grouping`, `the_menu_row_opens_the_dialog_over_the_jobs_toolpaths`, `ok_writes_the_ticked_toolpaths_and_says_where` (dialogs_routing_export) |
| shared `$defs` (§4.1) | the command params' serde defaults (`feature-routing`: `defaults_are_upstreams`, `param_defaults_are_upstreams`, `tool_defaults_are_upstreams`, `enums_carry_their_default`, `partial_params_fill_from_defaults`); `preview` is X (live preview replaces the checkbox, §1 row 9); `tool`'s fixed T1–T99 list is X (§1 row 2); `image`'s folder grant is X (native reads through I/O) | the feature-routing default tests above; `a_carvepath_laser_entry_reads` (the laser entry's defaults read as upstream's) |
| units handling (§4.6) | ported as data, not plumbing: the native forms keep mm internally and convert once at display, fractions and explicit units parsed | `an_inch_job_shows_inches_and_takes_fractions`; `g_code_units_follow_the_job_s_until_a_machine_setup_is_saved` (G21/G20 follows the job) |
| dynamic behaviour (§4.7) | native dialog state: tool pickers fill defaults from the picked tool, the name shows the next free label, visibility rules are contextual fields and folded sections (P5.3) | `use_library_tool_takes_the_libraries_shape`, `the_picker_lists_only_suitable_tools`, `a_tall_form_opens_unscrolled_with_its_hint_not_an_issue`; `reviews/P5.2-and-3D.md` |

---

## 6. The oracles, and how to re-run them

The proof above re-runs as four gates:

1. **The maths and choices** — `cargo test -p solidcore-toolpath` and `cargo test -p feature-routing`
   (the two crates' whole suites, including the 15 goldens compared byte for byte;
   `CARVEPATH_BLESS=1` rewrites the goldens, deliberately).
2. **The commands and the document** — `cargo test -p solidcraft-engine --test integration -- routing`
   and `cargo test -p solidcraft-doc -- routing` (the fingerprint rules, the import, the laser
   refusal).
3. **The tab itself** — the UI scenarios `crates/ui-egui/tests/scenarios/routing_*.json` (7:
   profile and export, pocket with tabs, drill holes, V-carve lettering, photo V-carve, 3D from
   body, toolpath folder) driven through the harness, plus `window_widths::`, `ui_layout::` and the
   icon audit's manifest test for every dialog and glyph the routing tab draws.
4. **Carvepath's own oracle** — the inventory (`CARVEPATH_INVENTORY.md`) against the read-only
   checkout at `~/projects/carvepath`: every `pub` item, test and form field tagged, line numbers
   grep-verified; its `cargo test -p carvepath-engine -- --list` captured 140. A Carvepath change
   re-runs the inventory's grep pass; a SolidCraft change re-runs gates 1–3.

Phase 10's own acceptance is §1: the reviewer checks the seventeen rows against the finished tab.