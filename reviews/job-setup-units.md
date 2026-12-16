# Job Setup units: PR #65

Reviewer's review, 2026-12-16. Commit `7c1d499014`, based on `routing` `bf8172cbdf`. Read-only
review: the code was not built and no tests were run (check.sh is deferred to the phase end).

## Checked

- Every row switched to `BoundedLength` is a length held in mm: Job Setup width, height,
  thickness, x, y, offset x/y; Machine Setup safe Z, home X/Y/Z. `JobSetup` and `MachineSetup`
  document those fields as mm, so the form sending mm is right. The spindle wait stays seconds.
- The Machine Setup reads the saved job's units (mm with no job saved); its own Units choice stays
  the G-code's, as Carvepath's machine form had it.
- No other routing UI shows a hard-coded " mm" length: the Toolpaths panel shows times only, and
  the toolpath dialogs (P5.3) and the tool forms already use the length field.
- `Option::map_or_default` is already used in `dialogs_routing_2d.rs`, so it compiles under the
  pinned toolchain.
- Merges cleanly with #66, #67 and #68.

## Findings

- **Nit (process):** this is an owner-reported bug with no issue in `CAMCarve/routing`. The PR
  came before the rule (AGENTS.md `5e3dacd`, 15:23 EST), so this is not a defect. An issue that
  links the PR would still keep the record complete.
- The open question (should the Tool Database follow the job's units?) is the owner's to answer.
  It does not block this PR.

## Verdict

Approved.
