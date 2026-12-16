# The Toolpaths folder's eye: PR #66

Reviewer's review, 2026-12-16. Commit `29094c709e`, based on `routing` `bf8172cbdf`. Read-only
review: the code was not built and no tests were run (check.sh is deferred to the phase end).

## Checked

- `tree_folder_key` accepts the bare `"toolpaths"` key. The engine code that rewrites or clears
  `hidden_folders` is safe with it: the reparent rebase only touches keys with the old scope
  prefix, the category clear matches only construction and sketch folders or groups, isolate
  retains only the Bodies folders it computes, and `folder: all` clears everything, which shows
  the toolpaths folder too, as expected.
- The overlay folds the folder's state into its hidden set, and the cache compares that set, so
  toggling the folder rebuilds and adding a toolpath while the folder is hidden stays hidden.
  `drawn_for` (which takes the eye set without the folder) is used only by tests.
- The rows dim while the folder hides them, and each row keeps its own eye.
- Merges cleanly with #65, #67 and #68.

## Findings

- **Correction (process):** CAMCarve/routing#15 has no comment linking this PR. AGENTS.md's new
  rule says to comment on the issue with the PR link when the PR opens. #16 and #17 have theirs.
- **Nit:** the body says "this PR's merge closes it". GitHub will not close it automatically: the
  issue is in another repository, the body has no closing keyword, and the base is `routing`, not
  the default branch. Close #15 by hand on merge, as AGENTS.md says.
- Screenshots are still owed, as the PR says. The PR stays a draft until they are added.

## Verdict

Approved once the screenshots are added and #15 links the PR.
