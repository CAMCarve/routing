# The Toolpaths panel draws from routing_shared: PR #59

Reviewer's review, 2026-12-16 (after the merge). Merged commit `7f67ff5e4d`. Read-only review: the
code was not built and no tests were run.

## Checked

- The panel's local copies of `chip` and `fit` are gone, and it calls `routing_shared`'s. The
  removed `fit` was identical to the shared one, so row text is unchanged.
- The chips keep their handles (`routing-panel:chip:machine`, `…:material`) and their actions. The
  click now comes through the shared chip's closure.
- The visible changes (the chip background always drawn, centred text, a tooltip) are the ones
  #56 flagged for veto, and the owner approved them on 2026-12-15.

## Findings

- None in this PR. The shared chip's centring code belongs to the post-sync fix `26af5b9e51`,
  which has its own finding (`reviews/sync-2026-12-15.md`).

## Verdict

Approved.
