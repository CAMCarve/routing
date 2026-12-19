# Routing: instructions for agents

This repository (`CAMCarve/routing`, private) is the home of the **Routing** project: CNC router
CAM built into SolidCraft as a first-class **specialty tab** (like Sheet Metal and Weldments),
replacing the Carvepath plugin family. You, the implementing agent, write the code. Another agent
(the **reviewer**) reviews every pull request, and the **owner** decides anything this file
reserves for the owner.

Read, in this order, before you change anything:

1. This file, all of it.
2. `docs/IMPLEMENTATION_PLAN.md`: what to build, in which order, and how each work package is
   accepted.
3. `docs/STATUS.md`: where the work stands and what is next.
4. `docs/DECISIONS.md`: decisions already made. Don't reopen one without new evidence.
5. Inside `solidcraft/`: SolidCraft's own `AGENTS.md` and the skills it routes to for your task.
   Its rules apply to every line of code you write there (see "Two rule sets" below).

## 1. Stealth: the hard boundary

The owner made the repositories **public on 2026-12-18**: write everything in them for strangers to
read, with no personal data. Going **upstream** still waits for the owner. Until `docs/STATUS.md`
says it is given, with a date:

- **Push only to `CAMCarve/routing` and `CAMCarve/routing-solidcraft`.**
  `solidcraft/` has its `upstream` push URL disabled on purpose: never re-enable it.
- **Never write to anything under `tangency-labs/`**: no pull requests, issues, comments,
  reactions, claims (`/claim`, draft PRs), discussions or Discord posts. Read-only `gh` and `git
  fetch` against `tangency-labs/solidcraft` are fine.
- **Never create a fork of SolidCraft**, public or otherwise.
- SolidCraft's contributing rules that require an upstream step (claim by draft PR, open the PR,
  ask the owner on an issue, screenshots in the PR) are **deferred**: do the work they protect
  (search what is open, write the PR text, take the screenshots) inside `CAMCarve/routing-solidcraft`
  and keep it ready for later.
- Leave GitHub Actions disabled on `CAMCarve/routing-solidcraft`. SolidCraft's workflows are heavy
  and some push to `tangency-labs`. Our own builds run on GitHub from *this* repository, which
  checks that one out (section 5, "Builds on GitHub Actions").
- **No secret ever reaches a public repository** (owner, 2026-12-18). Every CAMCarve repository we
  work in is public, with its issues, branches, history and Actions logs. A push, an issue, a
  comment or a line printed by a build is published the moment it is made.
  - **Secrets**: passwords, API keys and tokens (GitHub, Claude, the local model server's), private
    and signing keys, `.env` files, cookies, connection strings. **Treat the same way**: personal
    names and e-mail addresses, paths under a home folder, and the names and addresses of the
    owner's machines and network.
  - **Before every push**, read the whole diff, not only the file list
    (`git diff origin/<base>...HEAD`), and search it:
    `git diff origin/<base>...HEAD | grep -nEi 'api[_-]?key|token|secret|passw|BEGIN .*PRIVATE|gh[pousr]_|github_pat_|sk-|/Users/|/home/'`.
    Account for every hit. Stage files by name, never `git add -A` or `git add .`.
  - The same goes for logs, screenshots and command output pasted into an issue or a PR.
  - GitHub's push protection is on in these repositories. It knows only common key formats, so it
    does not replace reading the diff. If it blocks a push, **never bypass it**: take the secret
    out of the commits and tell the owner.
  - **If a secret does get out, stop and tell the owner at once**, saying where, without repeating
    the secret. It must be revoked: deleting the commit does not take it back.

## 2. Existing projects are read-only

These are reference material only. **Never modify, build into, commit to, push, tag, install or
release any of them**, and never run their packaging scripts:

| Folder | What it is |
|---|---|
| `~/projects/carvepath` | Carvepath plugin, its engine and exporter, the laser sender (CAMCarve/Carvepath) |
| `~/projects/carvepath-addon` | The crate add-ons use to drive Carvepath (CAMCarve/carvepath-addon) |
| `~/projects/easymdfdoor`, `~/projects/easyhinge` | Add-on plugins CAMCarve Cabinet Door and CAMCarve Euro Hinge (ids `easy-mdf-door`, `easy-euro-hinge`), altered versions of JimAndi Gadgets' Easy MDF Door Maker and Easy Euro Hinge Maker |
| `~/projects/tooldb` | Standalone tool-database manager (CAMCarve/tooldb) |
| `~/projects/solidcraft-fork` | The owner's personal SolidCraft fork and dev build |
| `~/projects/vcarve-plugin` | Old working folder with test files and the plugin's granted folders |

Read their code, tests and docs freely, and copy what you port (Carvepath is CAMCarve's own code,
see section 6). If a reference copy has a bug, write it down in `docs/STATUS.md` under "Found in
the old projects"; don't fix it there.

Also never: touch the owner's SolidCraft designs or open documents, install or remove plugins in
the owner's SolidCraft, quit or restart the owner's SolidCraft, or change the owner's global git or
`gh` configuration.

## 3. Layout and identity

```
~/projects/routing/            this repo (CAMCarve/routing): plan, status, decisions, issues
~/projects/routing/solidcraft/ the code (CAMCarve/routing-solidcraft), git-ignored here
```

`scripts/setup.sh` creates `solidcraft/` if it is missing; `scripts/sync-upstream.sh` brings in
SolidCraft's latest `main` (section 5).

- **Commit as `CAMCarve <camcarve@users.noreply.github.com>`** in both repositories (set in each
  repo's local git config by `scripts/setup.sh`). Check with `git config user.email` before your
  first commit in a session.
- **No personal data** anywhere you write: no person's name, e-mail, home-folder path
  (`/Users/<name>`, `/home/<name>`), machine name or account in code, tests, docs, commit messages,
  PR text, screenshots or test data. Use `~`, `$HOME` or a placeholder. Hand-built packages remap
  `$HOME` (`--remap-path-prefix`).
- End every commit message with `Co-Authored-By:` your model's attribution line, as your harness
  gives it.

## 4. Two rule sets

**Inside `solidcraft/`, SolidCraft's rules are the law**, because the code must be accepted
upstream later and its reviewers are strict. Read `solidcraft/AGENTS.md` and the skills it names
for your task (`.agents/skills/solidcraft-*`). The ones you will need most:

- `solidcraft-layers`: **all geometry maths goes in `solidcore/`**, never in a feature crate.
  Toolpath offsets, clearing, medial axes, arc fitting, heightmaps and ramp geometry are geometry
  maths. A `crates/feature-routing` crate keeps only choices. This is the biggest change from
  Carvepath, whose engine mixed both.
- `solidcraft-commands`: everything is a command, with input and output schemas, labels and
  help; programmatic calls never open dialogs.
- `solidcraft-ui` and `solidcraft-shared-controls`: UI kit only, theme tokens only, one container,
  no hand-painted widgets.
- `solidcraft-ui-text`: every string in `assets/locales/pending/<slug>.json`.
- `solidcraft-file-formats`: one file in `crates/doc/src/format/pending/` per design-format change.
- `solidcraft-crash-safety`: no `unwrap`/`expect`/`panic`/`unsafe` outside tests; hostile input.
- `solidcraft-tests`: tests in existing area files, measured results, no per-bug files.
- `solidcraft-ground-rules`: clean room. Never copy another product's code, text, icons, labels,
  dialog layouts or file templates. Vectric's products are a checklist of workflows users expect,
  nothing more: no Vectric name, wording or layout in code, UI or docs.
- `solidcraft-performance`: toolpath computation must never block the window thread.

**This file adds the project rules** (stealth, read-only projects, identity, workflow, review).
Where the two conflict, the stricter rule wins; if you can't tell which is stricter, ask (section 8).

Run `cargo fmt` only inside `solidcraft/`, which has its own `rustfmt.toml`. Never run it in the
read-only projects.

## 5. Branches and pull requests

In `CAMCarve/routing-solidcraft`:

- **`main` is SolidCraft's `main`, untouched.** Only `scripts/sync-upstream.sh` moves it
  (fast-forward from `upstream/main`). Never commit to it.
- **`routing` is the integration branch.** Every work package lands here through a pull request.
  Merge `main` into `routing` after each sync (merge, don't rebase: others review on top of it).
- **One branch and one PR per work package**: `wp/<id>-<short-name>` from the latest `routing`,
  PR into `routing`. IDs come from the plan (`wp/P2.3-gcode-writer`). Keep each PR to one topic,
  as SolidCraft requires; it will later become one upstream PR or a few.
- **PR text is written for upstream from day one**, following
  `solidcraft/.agents/skills/solidcraft-file-pr/SKILL.md`: a title and first sentence a stranger
  understands, plain English, what users see, tests run, screenshots for visible UI. Add a final
  section **"For the reviewer"**: the plan's acceptance criteria for this package, each with how you
  met it, deviations from the plan and why, and open questions.
- **You never merge your own PR.** The reviewer approves it in the review on its issue (below), and
  the owner or the reviewer merges it. Address every finding with a new commit (never force-push a
  branch under review), then reply on the issue with the commit that fixes each finding.
- **Merge locally, never with GitHub's merge button or `gh pr merge`** (owner, 2026-12-16). Both
  author the merge commit as the gh account, which carries the owner's personal name and email.
  Merge with `git -c user.name=CAMCarve -c user.email=camcarve@users.noreply.github.com merge
  --no-ff <pr-head> -m "Merge pull request #<n> from CAMCarve/<branch>"` and push the base
  branch: GitHub marks the PR merged. This applies to every CAMCarve repository. #21 recorded
  the rewrite of the merges that had it.
- Push at least daily while a package is open. Keep a draft PR open from your first commit, so
  progress is visible.
- **Every piece of work has an issue first**, in `CAMCarve/routing` (issues are disabled on
  `CAMCarve/routing-solidcraft`): every bug, every new feature or work package, and every fix
  that changes code outside a PR's own scope (sync fixes, CI fixes). Label it `bug` or
  `enhancement`. A bug's issue says what the owner saw (verbatim where they gave it), which
  repository and code the fix lands in, and how to reproduce it; a feature's issue names the plan's
  work package (`P5.3`) or the owner's request, and its acceptance criteria. Never start work without
  an issue to point at.
- **The issue is the record.** When the PR opens, comment on the issue with the PR link, and start
  the PR body with `For CAMCarve/routing#<n>`. (A closing keyword does nothing here: the issue is in
  another repository and the PR's base isn't the default branch.)
- **Reviews are posted on the issue, not in files.** The reviewer posts each review as one comment
  on the PR's issue: the PR and the commit reviewed, what was checked, the findings by severity
  (**blocker**, **important**, **nit**), and the verdict (approved, approved once…, or changes
  requested). Line-level remarks may also go on the PR as inline comments, but every finding is in
  the issue's review. A re-review after fixes is a new comment on the same issue, naming the new
  commit and each finding's outcome. Work that touched several issues gets its review on each.
  `reviews/` is kept as the archive of reviews before 2026-12-16; add no new files there.
- **The same process covers the related repositories** (owner, 2026-12-16): Carvepath,
  carvepath-addon, tooldb, the add-ons (easy-mdf-door, easy-euro-hinge, cabinet-door, euro-hinge)
  and the plugins (lightbox, lightbox-frame, surfacing). Their work is tracked in each one's own
  issues, as its `AGENTS.md` says. Carvepath, carvepath-addon and tooldb are public: their issues,
  reviews and commits never mention this project or the private repositories.
- **When the PR merges, close the issue** with a comment naming the merge commit. An issue stays
  open while any of its findings is open, even if the PR merged (finding moved to a new issue:
  link it, then close).
- **Check with `scripts/check.sh`**, against `origin/routing`. It runs only what the change
  needs: `scripts/affected.py` finds the *touched* packages (whose files changed, or which a root
  manifest or lockfile change names) and their *dependents* (every package depending on them, into
  the app for the solidcore crates it uses). The touched packages get format, clippy `-D warnings`
  (the whole workspace when its lints or shared package fields changed), their tests and the
  library crates' wasm check. Tests (`scripts/test-filter.py`): all of a small package's, but in
  SolidCraft's big crates (engine, UI, kernel, apps) only the tests in the files the change edits,
  and none when those files hold no tests (P3.1's one-line field additions to `engine` and
  `ui-egui` built their test binaries for over four hours); never the Baseline CI Failures, which
  `scripts/baseline-tests.txt` lists (keep it in step with STATUS); the dependents are only compiled (`cargo check`), to prove the change
  doesn't break their build. Tests use the incremental dev profile. Dependents' tests are not run: `doc` and `engine` have most of the app
  as dependents, the UI's thousands of tests among them, and running those kept P3.1's check going
  past 25 minutes (2026-12-12); the phase-end full CI runs them. Then always `cargo xtask layers`,
  `app-geometry`, `maths-copies`, `lists`, and `licences --check` when a manifest changed; and
  when an app `Cargo.toml` changed, `io`'s model-cache-key test (every crate the model is
  computed from must be in `crates/io/build.rs`'s `EVALUATION_CRATES`; P3.1's new `doc` →
  `feature-routing` edge broke it unseen until the Phase 3 full CI). A few minutes. It never runs SolidCraft's `cargo xtask fast`, upstream's gate for any change anywhere:
  for a change that touched `solidcore/` and a manifest it ran every solidcore test and built every
  shared crate, 49 minutes, and failed on 34 upstream kernel tests no Routing crate reaches (P2.3,
  2026-12-11). **When it runs (owner, 2026-12-13): once at the end of each phase**, on `routing`,
  with `CHECK_BASE` set to the commit the phase started from, so one run covers every package the
  phase merged. A phase is not complete until that run passes. It does not run per push, per PR or
  per bundle. `-p <package>` adds a package to clippy and test, for a change meant to alter a
  dependent's behaviour. It writes `target/check-<branch>.log` in the checkout it checked, ending
  in `CHECK EXIT: <code> (in N min)`; that line goes in `docs/STATUS.md` with the phase. It
  refuses to start while another check on the same branch is running (exit 2): wait, don't start
  a second.
- **Builds on GitHub Actions** (owner, 2026-12-18; #43): the owner's Mac is slow with more than
  one build going, so a build a PR merges on runs on GitHub's free machines.
  - **When.** Before asking for a review, after the last commit; after review fixes; and when
    reviewing a PR, instead of building it on the Mac (first look for a run on the same commit).
    Not after every small commit.
  - **How.** Commit, check for secrets (section 1), push the branch, then from any folder:

    ```sh
    gh workflow run build.yml -R CAMCarve/routing -f ref=<branch>       # prints the run's address
    gh run watch <run id> -R CAMCarve/routing --exit-status             # wait for it
    gh run view <run id> -R CAMCarve/routing --log-failed               # what failed
    ```

    It builds what is **pushed**, never your uncommitted files. Three machines run side by side:
    `lint` (format, clippy, the quick repository checks), `engine` (the feature crate's tests, the
    engine's Routing and schema tests) and `window` (the window's Routing tests and scenarios).
    Starting it again on the same branch cancels the run that is going. `-f part=lint` (or
    `engine`, `window`) runs one part again, when GitHub's machine failed and not the code.
  - **What it does not cover**: a package outside those four crates, anything only macOS shows,
    and trying the change in the real app. Run the missing tests as a focused build and say so in
    the PR.
  - **In the PR or the review**, give the run's address, its commit and its result. A run that
    failed, or ran on an older commit, is not a pass. If a failure looks like GitHub's machine and
    not the code, say why; don't just run it again.
  - `-f kind=check -f base=<branch>` runs `check.sh` there. It is untried: until #43 says it
    works, the phase-end `check.sh` and the full CI stay on the Mac, under the rules below.
  - **On the Mac, one build at a time**, whoever started it. Look first with
    `pgrep -fl 'cargo|rustc'`, and wait or use GitHub if one is going. Use a warm checkout: a new
    worktree compiles everything again.
  - **The workflow stays safe for a public repository.** It uses no secrets and needs none, its
    token only reads, it starts by hand only (no `pull_request_target`), other people's actions
    are pinned to a full commit, and it never uses a self-hosted machine. Never print the
    environment, and upload only build logs. Ask the owner before changing any of this.
- **Focused dev builds while developing** are expected: `cargo test -p` and `cargo clippy -p
  --all-targets -- -D warnings` on the packages you are changing, or a narrow `nextest -E` filter
  into a big crate (engine, UI), with the private home below. **Each must finish in under 20
  minutes**; if one would take longer, narrow it (fewer packages, a tighter filter). They are the
  inner loop and what a mid-phase PR merges on, not a stand-in for the phase-end `check.sh`.
- **Working in a worktree** of `solidcraft/`: run `~/projects/routing/scripts/check.sh` (and
  `ci.sh`) from inside the worktree; both check the SolidCraft checkout they are run from, and
  `solidcraft/` when run from anywhere else. Never run a bare `cargo xtask fast` or `xtask ci`
  instead (nor a hand-picked subset of `check.sh`'s steps): the scripts give the private home folder, the lock and the log (which the owner's
  build monitor reads).
- **One long-lived implementer worktree**, never a new one per package: today
  `~/projects/routing-solidcraft-p22` (keep that path even though the name is P2.2's). Start each
  package with `git switch -c wp/<id>-<name> origin/routing` inside it, and never move, rename or
  delete it. Each worktree has its own `target/` and Cargo keys the workspace's crates by their
  path, so a new or moved worktree, or a shared `CARGO_TARGET_DIR`, builds from cold: a few
  minutes for `check.sh` now, but the phase-end full CI there is a near-full build (28 minutes and
  about 80 GB for a cold worktree on 2026-12-11). Reviewers may run `check.sh` in their
  short-lived worktrees.
- **Full CI (`scripts/ci.sh`, 60–90 minutes, the whole machine) runs once at the end of each
  phase**, on `routing` (from Phase 2 on; Phase 1's end used the check below), after the
  phase-end `check.sh` has passed, and at no other time. **It runs only overnight, after
  midnight** (owner, 2026-12-13): never start it during the day; schedule it for the night. `check.sh` already tests every package a change can reach, dependents included, so a PR
  never needs a full run, nor do its review fixes. The phase-end run is the one place everything
  runs: upstream's whole suite, the shared crates on their own, the files no package owns (which
  `check.sh` lists), and the goldens. (Owner, 2026-12-11: P2.1's and P2.2's per-PR full runs
  re-tested upstream's code and found only the baseline failures.)

  After an upstream sync, the next phase-end check runs as `CHECK_BASE=main CHECK_CLIPPY_ALL=1
  scripts/check.sh` on `routing` (no separate run at the sync itself): it checks everything `routing` adds on top of SolidCraft's `main` against the newly merged code,
  and clippy over both whole workspaces, which catches the macOS-only lint failures upstream's
  Linux CI never sees, as the first 2026-12-11 sync's did. Never wait for full CI before asking
  for a review. Never run a bare `cargo xtask ci`. Don't run two full CI runs at once.
- Both scripts give the tests a private, empty home folder: SolidCraft keeps its per-user data
  (installed plugins, grants, recovery files, settings) under `$HOME`, and on this machine that is
  the owner's real SolidCraft. Its installed plugins make the icon, toolbar and assistant-listing
  tests fail, and tests must never touch the owner's data. They keep `CARGO_HOME` and
  `RUSTUP_HOME` on the real folders (only `HOME` is private: otherwise every run downloads the
  toolchain and every crate again, about 570 MB and several minutes), and run at full speed (no
  `nice`, no `CARGO_BUILD_JOBS`, no `-j`; SolidCraft's advice to `nice` builds is for *shared*
  machines, which this is not). Any other command that runs SolidCraft's tests or the app
  (`cargo test -p ...`, `solidcraft-cli`) does the same: `HOME` set to an empty temporary folder,
  `CARGO_HOME=~/.cargo` and `RUSTUP_HOME=~/.rustup` set explicitly, and the folder deleted after.
- Before marking a PR ready: the package's acceptance tests and the focused dev builds above pass
  (name the commands in the PR), the PR says `check.sh` is deferred to the phase end, and
  `docs/STATUS.md` in this repo is updated (separate commit here). The phase-end `check.sh` line
  (`CHECK EXIT: ...`) goes in `docs/STATUS.md` when the phase is marked complete.

**Sync** (`scripts/sync-upstream.sh`): at least weekly, and before starting a package. It fetches
`upstream`, fast-forwards `main`, pushes it, and merges `main` into `routing`. Resolve conflicts
in `routing` in their own commit with a clear message. Then check the merge (section 5's full-CI rule says how). If upstream changed something the plan
relies on (a file moved, an API renamed), note it in `docs/STATUS.md` and adapt; if it changes the
plan's design, ask first.

In this repository (`CAMCarve/routing`) commit straight to `main`: status updates, decisions,
questions. The plan itself (`docs/IMPLEMENTATION_PLAN.md`) changes only with the reviewer's or the
owner's agreement.

## 6. Porting Carvepath

- Carvepath and its tests are CAMCarve's own code (Apache-2.0). SolidCraft is `MIT OR Apache-2.0`.
  Code you port from Carvepath is re-licensed into SolidCraft by CAMCarve, its copyright holder: say
  in each porting PR which Carvepath files it came from. Never port third-party code you find in
  the old projects (sample files, Vectric data, the `samples/` folder).
- **Behaviour parity first.** A ported toolpath must cut what Carvepath cut. Carvepath's golden
  G-code files (`~/projects/carvepath/crates/engine/tests/data/gcode/*.nc`) and its unit tests are
  the oracle: port them as tests, and when output differs, the PR says exactly which lines differ
  and why the new output is still correct. Carvepath's G-code was verified on a real machine (the
  owner's cutting tests); don't change motion, feeds, depths or ordering silently.
- **Don't port the workarounds.** The plugin's workarounds for host limits (3D-sketch drawings,
  user-storage snapshots, `$defs`, T1–T99 lists, `#rev` row ids, hidden-field ids, Tool › None for
  nested runs, grants, the 150-call drawing budget, fingerprints compared only when a panel refreshes)
  exist because of the plugin API. The plan lists them; build the native behaviour instead.
- Reuse SolidCraft before writing anything: one implementation of one job. Search solidcore and
  `crates/` for offsets, triangulation, polylines, arcs, images and file writing first.

## 7. Quality bar

The reviewer checks each PR against this list; check it yourself first.

- **Correctness of G-code is the first priority.** A wrong depth or a move through a clamp breaks
  machines and hurts people. Every operation has tests that measure what it cuts: depths, extents,
  pass counts, tab positions, arc directions, feed per move, safe-height retracts before travel,
  spindle on before cutting. G-code goldens compare whole programs.
- Tests prove behaviour with numbers you can derive by hand, not "it ran". A test that can't fail is
  worse than none.
- No new dependency without a decision in `docs/DECISIONS.md` (check `deny.toml` and
  `cargo xtask licences --check`).
- Work off the window thread: toolpath computation runs as background jobs, with progress and
  cancel, and a design edit marks toolpaths stale; it never recomputes on every frame.
- No dead code, no commented-out code, no TODO without an issue in `CAMCarve/routing`.
- Each PR changes one thing, and says so in its first lines. Scope found along the way goes into a
  new work package in `docs/STATUS.md`, not into the open PR.
- Screenshots (1280×720, plus a small-window check) for every visible UI change, captured yourself
  with the app on a scratch design (`solidcraft-agent-tools` skill), in the PR description. Never
  screenshot the owner's designs.

## 8. When you are stuck or unsure

- **Questions for the owner or reviewer**: open an issue in `CAMCarve/routing` labelled `question`,
  with the problem, the options you see, and your recommendation. Then continue with another work
  package that doesn't depend on it. List open questions in `docs/STATUS.md`.
- **These decisions are the owner's**: anything visible to users that the plan leaves open (names on
  the ribbon, defaults, which operations ship first), any new dependency, anything touching the
  stealth boundary, the go-ahead, and when to start upstream PRs.
- If a SolidCraft rule blocks the plan (a check you can't pass honestly), stop that part and ask.
  Never edit a test, ledger, list or expectation only to make a check pass: SolidCraft calls that
  gaming a check and closes the PR.
- If you find the plan wrong, say so in a `question` issue with evidence. Don't silently deviate.

## 9. Reporting

At the end of every working session, update `docs/STATUS.md`: packages done, in review, in
progress, next; open questions; anything found in the old projects; the last upstream sync. Be
truthful: if tests fail, say which and how; if something was skipped, say so. A package is "done"
only when its PR is merged.
