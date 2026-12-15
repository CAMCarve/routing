# Laser Profile dialog and ribbon button: PR #58

Reviewer's review, 2026-12-15. Commit `28566750d`, based on `routing` `c9e65a034`. Read-only
review: the code was not built and no tests were run (check.sh is deferred to the phase end).

## Checked

- The form's rows match `routing.toolpath.laser_profile`'s keys (`LASER_KEYS`), and its bounds
  match the engine's (`bridges` 0 to `MAX_BRIDGES` = 10 000).
- An edit sends only the rows the form shows, and `toolpath_write` writes them over the held
  `LaserParams`, so the hidden `step` keeps its value.
- The ribbon button's icon resolves through the existing `routing_laser` alias (`cut`); the
  workspace test's `routing_` icon check holds.
- Merges cleanly with #56 and with #57.

## Findings

- **Nit:** "Bridges per shape" stays editable while a non-zero spacing overrides it. The help
  text says so; greying the row out while spacing > 0 would say it better.

## Merge order

Merge this before #57: #57's New ▾ menu and its laser row label should use this PR's
`cmd.routing.toolpath.laser_profile` label (see `reviews/toolpaths-redesign.md`).

## Verdict

Approved.
