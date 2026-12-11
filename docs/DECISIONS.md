# Decisions

One entry per decision: the date, who decided, what, and why. Proposals are `question` issues
until decided. The ids D1–D6 come from `docs/IMPLEMENTATION_PLAN.md`, section 11.

## Decided

- **2026-12-10, owner: two private repositories.** The plan, rules and reviews live in
  `CAMCarve/routing`; the code in `CAMCarve/routing-solidcraft`, a private mirror of SolidCraft (not
  a GitHub fork, which would be public). No PR, issue or comment goes to `tangency-labs` until the
  go-ahead; then a public CAMCarve fork is created for upstream PRs.
- **2026-12-10, owner: the existing projects are not changed** (Carvepath, carvepath-addon, the
  add-ons, tooldb, the owner's SolidCraft fork) until there is a firm go-ahead.
- **2026-12-10, owner: the tab is called Routing.**
- **2026-12-10, owner: D1–D6 as the plan recommends** (plan, section 11). D1–D3 touch
  SolidCraft's internals, so they are provisional until SolidCraft's maintainers confirm them after
  the go-ahead; keep them easy to change.
  - **D1** The toolpath maths goes in a new open maths crate, `solidcore/crates/solidcore-toolpath`.
  - **D2** A design saves toolpath definitions only; computed paths are a cache, recomputed in the
    background. Sources are persistent references named the way welds name their picks, with an
    explicit "needs attention" outcome when one can't be found.
  - **D3** Writing G-code files and zips lives in `crates/io`.
  - **D4** Laser toolpaths are not in the first upstream series; phase 8 stays parked.
  - **D5** No Vectric `.vtdb` import in SolidCraft; tooldb converts those files.
  - **D6** The agent proposes labels in SolidCraft's voice; the owner approves them from
    screenshots in P5.1.


## Open
(none)
