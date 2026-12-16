# Return to the origin at the end of every file: PR #67

Reviewer's review, 2026-12-16. Commit `4e365618b1`, based on `routing` `bf8172cbdf`. Read-only
review: the code was not built and no tests were run (check.sh is deferred to the phase end).

## Checked

- The home's Z is right. `from_setup` adds `z_shift()` and `for_side` adds
  `z_shift_for(side) - z_shift()`. With no machine, home was `None` when both ran, so adding
  `z_shift_for(side)` once lands on the same machine Z as the saved-machine path.
- The writer's end move is `G0 Z max(home.z, safe_z)`, then XY, after `M5`. That is safe.
- A saved Machine Setup with End at home off is unchanged.
- `routing.export_gcode` is the only path that writes files, so every file goes through this
  change. Laser files use the laser post's own `return_home`, which defaults to on.

## Findings

1. **Important: the Toolpaths panel's estimate now disagrees with the file's.** The panel's times
   come from `estimate_ops` (`routing_panel.rs:792`), which builds its post with
   `Post::from_setup`. For a design with no Machine Setup that post still has no home. The file's
   head estimate now includes the start move to X0 Y0 and the return home, so the two times
   differ. Put the default home in one place both paths use. One way: in `Post::from_setup`'s
   `None` arm, when `setup.job` is `Some`, set `home` to the default machine's home plus `dz` and
   `return_home: true`. The no-setup golden has no job, so it does not change. `for_side` then
   shifts the home's Z like every other height, and `export_files` no longer needs its own Z
   arithmetic. Add a test: with no Machine Setup, `estimate_ops` equals `estimate_ops` with
   `machine: Some(setup.machine_or_default())`.
2. **Important: nothing tests the Z case the earlier draft got wrong.** The test covers only
   Z0 on the material top, where the shift is 0. Add Z0 on the bed (18 mm thick: the return is
   `G0 Z38.0000`) and side 2 of a double-sided job with `zero_same_side`. These are the cases where
   adding only the side's remainder put the tool at the wrong height.
3. **Nit:** the body says "a job in inches gets the home in inches". `machine_or_default` changes
   only the G-code's units. The home stays 20 mm and is written as `Z0.7874` in an inch file.
   Reword the body.
4. **Note:** a design with no Machine Setup now also starts with `G0 X0 Y0` at the clearance
   height before the first cut. The body says so and it matches the saved-machine path. List it
   under "Changes a default" for the owner.
5. **Merge:** this PR and #68 add a test at the same place in `export.rs`'s tests and conflict.
   Whichever merges second keeps both tests.

## Verdict

Changes requested: findings 1 and 2.
