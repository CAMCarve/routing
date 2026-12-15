# Tool Database panel and Edit Tool form redesign: PR #56

Reviewer's review, 2026-12-15. Commit `d4b377d95`, based on `routing` `c9e65a034`. Read-only
review: the code was not built and no tests were run (check.sh is deferred to the phase end).

## Findings

### Important

1. **Pass depth shown in the wrong units for inch tools** (`routing_tools_panel.rs:703`,
   `cutting_line`). The feed is divided by `units.mm()`, but the pass depth, held in mm, isn't,
   while the text says `{pass} {unit}/pass`. A 1.5 mm pass on an inch tool reads "1.5 in/pass",
   25.4 times too deep. Convert it, and add an inch tool to a row test.
2. **The tool drawing is mislabelled for inch tools.** `EditTool` holds lengths in mm
   (`from_tool` copies `geometry.diameter` as is; `BoundedLength` converts for display), but
   `rows()` passes `s.diameter`, `s.flute_length`, `s.tip_diameter`, `s.tip_radius` and
   `s.corner_radius` to `tool_figure::Spec`, whose doc says "in the tool's units", with
   `unit: "in"`. A ¼″ end mill's callout reads "Ø 6.35 in". Divide by `units.mm()` when building
   the `Spec`.
3. **The arrow keys follow the design's order, not the drawn order.** `events.visible` is
   `rows_of` filtered by kind, in the design's order, but the rows are drawn grouped by `KINDS`.
   With kinds mixed in the design (end mill, V-bit, end mill), ArrowDown jumps between groups and
   skips rows. It can also land on a row in a collapsed group, which is never drawn: the requested
   focus finds no widget and the keyboard stops working on the panel. The test passes only because
   `tooled()` adds the tools in group order. Build `visible` from the drawn rows (group order,
   open groups only), and test with mixed kinds and a collapsed group.

### Nits

4. **V-bit drawing depth.** `tool_figure.rs` computes the drop as `((w - tip) / 2) / half_angle`,
   dividing by the angle in radians instead of its tangent; a 90° bit is drawn about 27% too deep.
   Use `half_angle.det_tan()`.
5. **Untranslated text in the drawing:** `format!("flute {}", ...)` is hard-coded English; give it
   a catalog key.
6. **New Tool makes only end mills.** The Kind row is read-only, so create mode can't make a
   V-bit, ball nose or laser, though `routing.tool.add` takes `kind`. Now that the panel has kind
   silhouettes and a kind filter, create mode should offer a kind choice (read-only stays right
   for edit).
7. **Defaults copied from the engine.** `open_create` restates `Cutting::default()` (feed 1000,
   plunge 300, 18 000 rpm, 1.5 mm pass, 0.4 stepover) and `free_name` restates the engine's naming
   rule. Read them from `Cutting::default()` / the engine's own helper so they can't drift.
8. **Duplicated helpers.** `fit`, `chip` and `number` are copied in #57, with two different chip
   looks. One shared helper. Before upstream, check the hand-painted chip and the Library menu's
   `menu_row` against `solidcraft-ui` / `solidcraft-shared-controls`.
9. **Merge conflict with #57** in `panel_runtime/production.rs` (both rewrite `default_size`):
   keep both `tools` and `toolpaths` at 470 × 560.

### For the owner

- Group headers use the singular kind label with a count ("End mill (3)") instead of the
  wireframe's plural; the PR asks for approval.

## Verdict

Changes requested: 1, 2 and 3.
