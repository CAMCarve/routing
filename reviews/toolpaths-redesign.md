# Toolpaths panel redesign: PR #57

Reviewer's review, 2026-12-15. Commit `3605ae239`, based on `routing` `c9e65a034`. Read-only
review: the code was not built and no tests were run (check.sh is deferred to the phase end).

## Findings

### Important

1. **Merge conflict with #56.** The PR says the two merge independently; they don't. Both
   rewrite the same `default_size` expression in `crates/ui-egui/src/panel_runtime/production.rs`,
   so whichever merges second conflicts. Resolve by keeping both branches: `tools` and
   `toolpaths` each 470 × 560.
2. **Untranslated label.** `kind_word` returns a hard-coded `"Laser"` for `Kind::LaserProfile`
   (`routing_panel.rs:729`). Once #58 merges, use `tr!("cmd.routing.toolpath.laser_profile")`,
   and add the laser to the New ▾ menu: otherwise the ribbon offers the laser and the panel
   doesn't.

### Nits

3. **Drag test coverage.** `a_drag_moves_a_row_in_the_cutting_order` covers only swapping two
   rows. The landing maths checks out by hand for moves up, down and into the middle, but add a
   three-row test (move up, move into the middle) so a regression can fail.
4. **Drag while filtered.** With the find box or the Attention filter hiding rows, a drop below
   the last visible row lands after the hidden rows too (`(jpos + 1).min(last)` when
   `jpos > from`). Either turn the grip off while a filter is active or define and test the
   intended place.
5. **Duplicated helpers.** `fit` and `chip` are copied, almost word for word, in #56's
   `routing_tools_panel.rs`, and the two chips are painted differently (#56's has a fill and a
   tooltip). One shared helper, one look. Before upstream, check the hand-painted chip against
   `solidcraft-ui` / `solidcraft-shared-controls`.

## Verdict

Changes requested: 1 and 2. Merge after #58.
