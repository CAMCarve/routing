# Reviews

The reviewer writes one file per work package, `reviews/<wp-id>.md` (for example
`reviews/P2.3.md`): the PR, the commit reviewed, findings by severity (blocker, important, nit),
how each was resolved, and the verdict. The review comments themselves are on the PR in
`CAMCarve/routing-solidcraft`. Implementing agents read these files but don't edit them.
