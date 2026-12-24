# Decisions

One entry per decision: the date, who decided, what, and why. Proposals are `question` issues
until decided. The ids D1–D6 come from `docs/IMPLEMENTATION_PLAN.md`, section 11.

## Decided

- **2026-12-10, owner: two private repositories** (public since 2026-12-18, on the owner's word). The plan, rules and reviews live in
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
    - P0.4 clarification (2026-12-10): the tree's integration mechanism is the seam lists, not a
      generic crate registry. A vendored `solidcore-*` crate is not a workspace member, so it needs
      no `xtask/layers.rs` `TABLE` entry; but `is_solidcore_name` (layers.rs:691) puts
      `solidcore-toolpath` under the seam rule, so app crates may use it only if it joins the
      public-crates list (`xtask/solidcore-public.txt`; `solidcore/public-crates.txt` does not
      exist in this checkout yet) or `NEUTRAL_CRATES` (layers.rs:658 — the open-maths precedent:
      `solidcore-numerics`, `solidcore-nurbs`, `cad-geom`). Which one is a P1.1 decision, and an
      upstream question, because the subtree is vendored.
  - **D2** A design saves toolpath definitions only; computed paths are a cache, recomputed in the
    background. Sources are persistent references named the way welds name their picks, with an
    explicit "needs attention" outcome when one can't be found.
    - P0.4 clarification (2026-12-10): the plan §5.1 cites "RFC 0020's `GeoRef` for the outcomes",
      but the tree's `GeoRef` (`crates/doc/src/construct.rs`) carries reference *variants*, not
      outcomes; the outcomes enum is `weld_follow::WeldStatus` (`Built`, `NoLongerFits`, `Lost`,
      `Ambiguous`, `Failed`, `Suppressed`). Recorded choice, as plan §5.1 asks: `SourceRef`
      outcomes mirror `WeldStatus` — a source found and stable computes; any other outcome is
      "needs attention", keeps the last good result visible, and never silently retargets.
  - **D3** Writing G-code files and zips lives in `crates/io`.
  - **D4** Laser toolpaths are not in the first upstream series; phase 8 stays parked.
  - **D5** No Vectric `.vtdb` import in SolidCraft; tooldb converts those files.
  - **D6** The agent proposes labels in SolidCraft's voice; the owner approves them from
    screenshots in P5.1.


- **2026-12-10, owner: #1, how `solidcore-toolpath` is registered (D1).** Provisionally an
  open-maths crate: a `[layers]` entry in `solidcore/layers.toml` just above `cad-geom` (not behind
  the facade), and an entry in SolidCraft's `NEUTRAL_CRATES` (`xtask/src/layers.rs`). For
  SolidCraft's maintainers to confirm after the go-ahead; they may prefer the planned
  `solidcore-geom`, so keep the API small and the move mechanical.
- **2026-12-10, owner: #2, body sampling for 3D toolpaths (P1.6).** Exact kernel queries if the
  kernel has, or can cheaply get, a batched exact ray/height query: P1.6's first step finds out
  and reports. Otherwise sample the display mesh behind one sampling trait, so exact queries can
  replace it later, with the mesh use in a single place a `mesh-decisions` entry names. No mesh
  sampling before that report.
  - **2026-12-11, owner: #2's outcome: exact sampling, no mesh sampling.** P1.6's survey (#7)
    found the exact batched query already there: `solidcore-ops` `Body::fire_rays(order,
    &[(origin, dir)])`, which keeps its search cache between rays. Measured with 10k vertical
    rays, release build: 19 µs/ray on a box and cylinder, 560 µs/ray on a sphere and 680 µs/ray on
    a torus (single thread); 132 µs/ray overall on 8 threads with one body copy each (4.3×). Worst
    height error 1.7e-13 mm, no hit/miss disagreements on a 60×60 grid. So bodies are sampled with
    `Body::fire_rays`, no mesh is sampled, and no `mesh-decisions` entry is needed; Carvepath's
    `sample_mesh`/`place_mesh` are not ported. The sampler sits above layer 3 (the engine or
    feature crate, P2/P4); `solidcore-toolpath` takes the samples as numbers
    (`ReliefSource::grid`, then `ReliefSource::heightmap`). Cost: a curved body at 250k samples
    takes about 33 s on 8 threads, about 200 s at the 1.5M cap, so sampling runs on background
    threads with progress and cancel.
- **2026-12-10, owner: #3, where 2D offsetting lives (P1.1/P1.2).** P1.1 ships without
  offsetting: no 2D polyline offset is reachable from a layer-3 open-maths crate
  (`solidcore-offset` is the kernel's, layer 12 behind the facade; the sketch offsets are
  app-level). Carvepath's `inset` is ported in P1.2, into `solidcore-toolpath`, with pocket
  clearing, its first user. The plan's P1.1 phrase "offsetting via the existing offset
  implementation" is read as P1.2's.

- **2026-12-11, owner: #4, the 2D offset for `inset` (P1.2).** Option 1: `cavalier_contours`
  0.9.0 (MIT OR Apache-2.0) becomes a dependency of `solidcore-toolpath`. It is the version
  Carvepath and `crates/io` already use, so the ported `inset` cuts what Carvepath cut and the
  oracle tests keep upstream's numbers. It is the solidcore workspace's first third-party
  dependency besides `thiserror`. The port must:
  - pin the version;
  - add the solidcore licence-ledger row;
  - pass `cargo xtask licences --check`, `deny.toml`, the wasm build and `cargo xtask layers`;
  - carry over the `[profile.dev.package.cavalier_contours]` debug-assertion setting, if the
    solidcore workspace needs it.

  Known risk: SolidCraft's maintainers may refuse a new dependency in solidcore. If they do,
  the offset is replaced behind `inset`'s signature, so keep every call going through `inset`.

- **2026-12-11, owner: #5, the triangulation for the medial axis (P1.3).** Option 1: `spade`
  2.15 (MIT OR Apache-2.0) becomes a dependency of `solidcore-toolpath`, declared exactly as
  `solidcore-kernel`, `solidcore-meshfit` and `solidcore-tess` declare it
  (`default-features = false, features = ["std"]`). It is Carvepath's triangulation, so the
  medial axis and the ported oracle tests keep upstream's numbers. It is not a new crate for the
  workspace: no lockfile or `THIRD-PARTY-LICENSES.txt` addition, no MSRV impact, wasm-clean
  there. The port must keep every triangulation call behind `medial_axis`'s signature, as
  decision #4 did for the offset.

- **2026-12-13, owner: the image toolpaths' source (D2's `Image` variant, deferred from P3.2).**
  Option 1 of three (canvas, file path, both): an image toolpath (image 3D roughing and
  finishing, photo V-carve) reads a **canvas** — a `canvas` source naming an image already
  embedded in the design by its id (SolidCraft's `Canvas`, PNG or JPEG bytes kept with the
  design). The image travels with the design and needs no file grants; a deleted canvas makes the
  toolpath "needs attention", never retargeted, as the other sources. Decoding reuses the engine's
  canvas decoder (`canvas_sketch::shown_picture`, upright by the canvas's EXIF orientation) rather
  than a second one. Carvepath's file path is not carried over.

- **2026-12-13, owner: double-sided placement.** Each toolpath carries the plan's `side` (side 1
  by default), set by its command; a side-2 toolpath is drawn as seen from above with side 1 up,
  as Carvepath's design coordinates were. Its cut direction must hold on the turned material.
  First chosen as "mirror the output and reverse each pass"; withdrawn the same day, before any
  code, because reversing breaks ramps and drill pecks, and swapping climb and conventional cannot
  serve pocket clearing (no direction setting) or thread milling (a mirrored helix is a left-hand
  thread). Carvepath never met this: its down-facing sketch was mirrored twice. **Decided
  (owner, second answer): mirror the sources.** A side-2 toolpath's geometry — profiles, circles,
  lines, a body's or a picture's samples — is mirrored across the material for the Job Setup's
  flip, then computed as usual, so climb stays climb, pockets clear climb and threads stay
  right-handed: the maths runs on what the machine sees. Its paths are shown mirrored back onto
  the design. Side 2's files are named "side 2 - ". The mirror is one solidcore function, with
  tests.

- **2026-12-13, owner: the OB fixture for the V-carve G-code tests.** Option A of four (share
  solidcore's copy behind a feature, a second copy in `feature-routing`, build it by commands, a
  simpler shape). `solidcore-toolpath` gains a `test-support` feature that makes its OB lettering
  fixture (`ob.rs`, ported from Carvepath's `ob_sketch.json`) public; `feature-routing` turns it on
  in its dev-dependencies only, so release builds never carry it. One copy of the data;
  Carvepath's `gcode_is_well_formed` and `two_tool_gcode_orders_clearing_first_with_a_pause` are
  ported under their own names beside the writer's other oracles. Precedent: `solidcore-kernel`'s
  `test-support`. Planned for the next bundle, with non-XY sketch planes for placement (owner,
  same day).

- **2026-12-13, owner: the overlay before the toolpath dialogs.** P6.1 (the viewport overlay,
  plan §5.5) moves ahead of P5.3 (the toolpath dialogs), so the owner can inspect in SolidCraft's
  UI every toolpath the commands make — and P5.3's live preview, which draws on the overlay,
  builds on it. The rest of Phase 6 (browser folder, panels) keeps its place after Phase 5. Phase
  5's end check then covers P5.3, P5.4 and P6.1.

- **2026-12-13, owner: a face-down sketch on side 2 (the #31 review's finding 1).** Option A of
  three (keep both mirrors, refuse the combination, skip the turn). A sketch is first placed where
  it physically lies seen from above with side 1 up (`OnTop`: a face-down sketch, drawn on a
  bottom face, mirrors into place), and a side-2 toolpath is then turned over with the material
  (`TurnOver`). The two mirrors are different things — where the drawing is, and the sheet turning
  — so a rectangle drawn on a face-down plane cuts exactly as the same rectangle drawn on XY at the
  same place: same position on the turned sheet, same direction (climb is the operation's, in the
  machine's frame). Pinned by an engine test comparing the two side-2 programs.
- **2026-12-13, implementer (the #31 review's nit 3): the plane tolerance.** `OnTop` accepts a
  sketch plane as parallel to the material's top when its axes' Z is at most 1e-9 (about 1 nm a
  metre); Carvepath's `to_machine` allowed 1e-6. A plane leaning between the two is refused here,
  with the reason; a refusal is the safe failure, and a sketch drawn on the top face or a plane
  parallel to it has an exact zero.

- **2026-12-13, owner: OpenCode takes over Phases 5 and 6** (`docs/PHASE5-6-GUIDE.md`) in the
  existing implementer worktree, `~/projects/routing-solidcraft-p22`, once Phase 4 is complete
  (its end check passed). The previous implementer hands it over clean, on `routing`, with its
  in-flight overlay bundle (P6.1) pushed as a PR.
- **2026-12-13, owner: 3D dialogs do not preview by default.** 3D Roughing, 3D Finishing and Photo
  V-Carve compute too slowly to preview on every change; their dialogs have a Preview toggle, off
  when they open. The 2D and V-carve dialogs preview live.
- **2026-12-13, owner: an explicit Duplicate command.** `routing.toolpath.duplicate` copies a
  toolpath (its kind, parameters, sources and side, turned on) under the next free name, placed
  right after it in the cutting order, in one undo step; the Toolpaths panel and the browser's
  menu run it.
- **2026-12-13, owner: the per-toolpath eye is P6.2's.** The guide's WP table listed it under the
  P6.1 follow-up, but §8.1 puts the eye on the Toolpaths folder's rows and §8.2 never mentions or
  relies on it; the table row is corrected. The eye's state is kept in `DocView` — session, per
  design, fresh on open — not in the design: it is a view choice, and the overlay reads it.
  Approved with the P6.2 plan (2026-12-13).

- **2026-12-14, owner: D4 un-parked — phase 8 goes ahead.** "after completing the add-on
  migration, lets tackle laser". The laser port proceeds as P8.1 (merged as routing-solidcraft
  #54); D4's original wording stands for the upstream series: laser toolpaths are not in the first
  upstream series.
- **2026-12-14, owner: the test set arrives.** The owner's cutting-test doc — "Carvepath toolpath
  test set: one shape per toolpath" (15 files, one per toolpath, on one board, with the pass
  criteria) — is P10.3's source; the plan regenerates it from the native tab for the owner to run.

- **2026-12-23, owner: the review's build plan** (#108–#124) goes ahead as proposed: a tool whose shape
  changed marks its toolpaths "Tool changed", with an Update button; serious export warnings ask before
  writing and never block; the eye only shows and hides, and a separate tick puts a toolpath in the
  G-code; importing machines keeps the user's own, with an explicit Replace.
- **2026-12-23, owner: Euro Hinge** refuses a run with Create toolpaths off while the design still has
  the last run's toolpaths, and says why.
- **2026-12-23, implementer: touching shapes are cut as their joined outline** by every toolpath that cuts
  closed shapes; a cut on the line still follows each shape (#131).
- **2026-12-23, owner: the plugins keep their copies of the files they share** ("keep it simple"), with a
  check that the copies match (#123).
- **2026-12-23, owner: the Carvepath importer is removed** ("drop it entirely. no longer needed"). It
  replaces plan section 10's import and P10.1; the plan and the inventory keep their old text (#133).
