# The estimate in every file's head: PR #68

Reviewer's review, 2026-12-16. Commit `cf6e7c6f5f`, based on `routing` `bf8172cbdf`. Read-only
review: the code was not built and no tests were run (check.sh is deferred to the phase end).

## Checked

- The claim holds. `job_gcode_post` and `laser_gcode` insert the estimate at the head of every
  program, a failed estimate falls back to a default rather than dropping the line, and
  `routing.export_gcode` → `export_files` is the only path that writes files. Nothing else can
  write a file without the estimate.
- The new test covers all three splits through the product's path.

## Findings

- **Merge:** conflicts with #67 (both add a test at the same place in `export.rs`). Merge after
  #67 and keep both tests.
- **Note for the owner (CAMCarve/routing#17):** if the owner saw a file without the estimate, it
  most likely came from the old Carvepath plugin or an earlier build. The issue already asks
  which one.

## Verdict

Approved.
