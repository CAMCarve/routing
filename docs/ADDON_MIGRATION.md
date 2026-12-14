# Add-on migration: from the Carvepath folder to routing commands

Written for work package P9.2. The plan for how `carvepath-addon` becomes a thin wrapper of the
`routing.*` commands (version 1.0, a new release of that crate, done later by the owner's
decision), and what CAMCarve Cabinet Door (`~/projects/easymdfdoor`), CAMCarve Euro Hinge
(`~/projects/easyhinge`) and CAMCarve Lightbox Frame (`~/projects/lightbox-frame`) change when it
does. **Nothing in those repositories changes until the go-ahead** — the 2026-12-10 decision
(`DECISIONS.md`) holds; this document is the plan, not the record.

The working reference for every command shape below is the P9.1 test in the code repo
(`crates/engine/src/plugin/tests.rs`, `a_plugin_drives_a_whole_routing_job_through_routing_commands`
with its `routing_fixture.wat`): a command plugin whose manifest lists the routing commands drives
a whole job — job setup, tool, sketch, toolpath, regenerate, list — with no `plugin.run`, no
approval hashes and no folders.

Line references are `file:line` in the read-only checkouts as they stand on 2026-12-14:
`carvepath-addon` at tag `v0.6.2` (all three plugins pin that tag), the plugins at their
checked-out state. Lightbox Frame's checked-out state is its `port` worktree (branch
`port-gadget`, `b286ffa`, "Release as 0.1.0, the first release"); the installed build says
0.1.4 but is that same source — the porting session bumped the version with every build, the
release commit set it back to 0.1.0, and the installed manifest is byte-identical to the repo's
but for the version string.

## 1. What the add-ons do today

All three plugins drive Carvepath through `carvepath-addon` 0.6.x, which drives the Carvepath
*plugin* from inside the add-on's own run, as each of its forms' OK would:

1. **Find Carvepath.** `Carvepath::locate` (`carvepath-addon/src/lib.rs:283`) reads the add-on's
   folder grants (`plugin.grants`, in the `plugin` command group) for the folder granted as
   `plugins`, or the folder named at build time (`CARVEPATH_DIR`). The plugin's manifest carries
   `plugin.run`, `plugin.tools` and `plugin.grants` commands, the `plugin` command group, and a
   read grant on the `plugins` folder.
2. **Ask for approval hashes.** `Carvepath::approvals` (`lib.rs:378`) asks `plugin.tools` for
   `carvepath.<entry>` per form, once per entry. The hash changes with every Carvepath update, so
   it is asked for on every run (`lib.rs:12`); without it nothing is drawn.
3. **Draw the sketches** with plain SolidCraft commands (`sketch.create`, circles, rectangles,
   `sketch.finish`) — unchanged by the migration.
4. **Make the toolpaths.** `Carvepath::make` (`lib.rs:409`) per request: converts the params to
   the job's units (`in_job_units`), adds the sketch's picks (`picks`/`curve_picks`,
   `lib.rs:225`–`238`) to `params["profiles"]`, and runs the form through `plugin.run` with the
   approval hash (`lib.rs:315`).
5. **Remove the last run's stale toolpaths** by name through Carvepath's `toolpaths-manage`
   (`remove_stale`, `lib.rs:353`), which deletes their drawings too.
6. **Set the job** through Carvepath's `job-setup` form (`set_job`, `lib.rs:327`), and read the
   design's tools, materials and job size from Carvepath's metadata keys
   (`design_tools`/`tools_unkept`/`job_size`, `lib.rs:151`–`206`).

Everything hung off "Carvepath the plugin may not be installed": the `unavailable` warning paths,
the skip-with-a-warning toolpath phase (the doors are built and the toolpaths skipped), the tool
metadata Carvepath may not have kept. `CALL_BUDGET` (`lib.rs:43`, 250 of the host's 256) was
spent on locate, per-entry approvals and per-toolpath runs.

## 2. What routing changes on the app side

Phases 1–7 put the whole job into the app as commands (`engine-routing`'s `COMMANDS` list):
`routing.job_setup`, `routing.machine_setup`, `routing.list`, the tools (`routing.tool.add` and
kin), the toolpath forms (`routing.toolpath.profile`, `.pocket`, `.drill`, `.chamfer`, `.vcarve`,
`.inlay`, `.roughing_3d`, `.prism`, `.quick_engrave`, `.fluting`, `.thread_mill`), their management
(`.regenerate`, `.adopt`, `.rename`, `.enable`, `.move`, `.duplicate`, `.delete`), the libraries
and `routing.export_gcode`. Four properties collapse the add-on's machinery:

- **The manifest is the approval.** `runtime.commands` is the exact whitelist; the host refuses
  anything else. No folder grant, no `plugin` command group (no `routing.*` command is in a
  sensitive group — only `routing.library.*` and `routing.export_gcode` touch files, and a
  toolpath add-on uses neither), no hashes, no `plugin.run`.
- **The commands cannot be missing.** They are in the app; `min_host_version` gates the version.
  Every "Carvepath isn't installed → warn and skip" path becomes an ordinary command error, which
  fails the run — and the run is one transaction, one undo step, so nothing is half-built.
- **Toolpaths are design state, not plugin state.** Created or updated by id; `name?` defaults to
  the next free "Profile N"; the tool is a design tool, by id, name or number; the sources are
  persistent references — `{"type":"profiles","sketch":<id>,"loops":[]}` (every closed profile)
  or with picked bounding curve ids, `{"type":"curves","sketch":<id>,"curves":[...]}` for lines
  and circles (`engine/src/schema/routing.rs:984`). `routing.list` reads the job back with each
  toolpath's state; `routing.toolpath.delete` takes a name and leaves the sketch.
- **Computation is explicit.** `routing.toolpath.regenerate` with `wait: true` computes in place
  and adopts in the same call.

## 3. carvepath-addon 1.0

The crate keeps its name and its `Host` trait — it is the add-on's own `commands::run` with the
budget, unchanged (`lib.rs:46`). Everything else shrinks to the routing commands:

**Gone** (no folder, no hash, no Carvepath plugin):

| Today | Why |
|---|---|
| `Carvepath::locate`, `new`, `unavailable`, `carvepath_folder`, `CARVEPATH_DIR` | the commands are in the app |
| `Carvepath::approval`, `approvals`, `run` (`plugin.run` + hash) | the manifest whitelist replaces the approval hash |
| `Carvepath::set_job` | `routing.job_setup` is called directly; no warning paths |
| `Carvepath::job_in_inches`, `in_job_units`, `job_size` | the routing commands take mm (their contracts say so); the job's units are a setup field, not a param conversion |
| `DesignTool`, `design_tools`, `tools_unkept`, `NO_TOOL` | tools are design state: `routing.tool.add`, `routing.list`'s `tools` |
| `remove_stale`'s warning paths | `routing.list` + `routing.toolpath.delete` always work |

**Changed:**

- `Request` keeps its shape (the form entry's short name, the sketch's name, the params in mm);
  the entry names map to routing commands per §4.
- `make` becomes: per request, build the source ref from the picks, call
  `routing.toolpath.<kind>` with `name`, `tool`, `sources` and the kind fields (mm), then one
  `routing.toolpath.regenerate {"wait": true}` for the run. `make_calls` drops to
  `requests.len() + 1` — no approvals, no locate.
- `picks`/`curve_picks` become source-ref builders:
  - every closed profile (today's `picks(sketch, count)`) → `{"type":"profiles","sketch":id,"loops":[]}`;
  - a subset — Cabinet Door's pocket rings (profiles with holes) and raised fields (without) —
    reads `sketch.inspect`'s `profiles[]` (`curves` and `holes` per profile,
    `engine/src/schema/inspect.rs:1903`) and picks the bounding curve ids:
    `{"type":"profiles","sketch":id,"loops":[[...],[...]]}`;
  - lines and circles (today's `curve_picks`) → `{"type":"curves","sketch":id,"curves":[ids]}`.
- `remove_stale` becomes `routing.list` + the name matching `stale()` already does, then
  `routing.toolpath.delete` per name. The toolpath delete leaves the sketch (its contract says
  so), so each plugin's own sketch cleanup (`easyhinge/src/lib.rs:45`'s `EH_` timeline deletion
  and kin) stays as it is — it was already deleting the drawings itself.
- `CALL_BUDGET` stays at 250 (the host's default cap is 256, raisable in Preferences > Plugins);
  it simply costs less per toolpath now.

**Stays:** the `Host` trait, the budget discipline, `Request`, `stale()`'s name matching, the
crate's name. The version is 1.0 and its release is the owner's decision, after the go-ahead.

## 4. The command map

| carvepath-addon 0.6 (Carvepath entry) | routing command |
|---|---|
| (locate, approvals, `plugin.run`) | — the manifest's `runtime.commands` |
| `job-setup` | `routing.job_setup` |
| `profile` | `routing.toolpath.profile` |
| `pocket` | `routing.toolpath.pocket` |
| `drilling` | `routing.toolpath.drill` |
| `chamfer` | `routing.toolpath.chamfer` |
| `fluting` | `routing.toolpath.fluting` |
| `quick-engrave` | `routing.toolpath.quick_engrave` |
| `toolpaths-manage` `{action:"remove"}` | `routing.toolpath.delete` (by name; the sketch stays) |
| — | `routing.tool.add` (the design tools the forms name) |
| — | `routing.toolpath.regenerate` `{"wait": true}` (compute in place) |
| — | `routing.list` (read the job back; replaces `document.metadata` + `org.carvepath.job`) |

| today's pick | routing source |
|---|---|
| `picks(sketch, count)` — every profile | `{"type":"profiles","sketch":id,"loops":[]}` |
| a profile subset (rings / fields) | `sketch.inspect` → `profiles[].curves`/`holes` → `loops: [[...]]` |
| `curve_picks(sketch, ids)` — lines, circles | `{"type":"curves","sketch":id,"curves":[ids]}` |

## 5. CAMCarve Cabinet Door (`easymdfdoor`)

- `Cargo.toml`: `carvepath-addon` tag `v0.6.2` → `1.0`; `min_host_version` → the routing release.
- `plugin.json`: drop `plugin.run`, `plugin.tools`, `plugin.grants` from `runtime.commands`, the
  `plugin` command group and the `plugins` folder grant; add `routing.job_setup`, `routing.tool.add`,
  `routing.list`, `routing.toolpath.profile`, `routing.toolpath.pocket`, `routing.toolpath.chamfer`,
  `routing.toolpath.fluting`, `routing.toolpath.quick_engrave`, `routing.toolpath.regenerate`,
  `routing.toolpath.delete` (`sketch.inspect` is already listed). No command group is needed.
- `src/carvepath.rs`: the `Request::new` calls — seven over the five kinds profile, pocket,
  chamfer, fluting and quick-engrave (`easymdfdoor/src/carvepath.rs:64`–`255`) — take routing
  kinds; `Pick` (Shapes/Rings/Fields/Lines)
  maps to source refs per §3 — Rings and Fields read `sketch.inspect`. `chamfer_width` and the
  sketch names are unchanged.
- `src/lib.rs`: the `Sc` host and the budget checks stay; `Carvepath::locate`/`approvals`/
  `remove_stale` (the Carvepath versions) go; the run adds its tools with `routing.tool.add`
  before the first toolpath naming one, then makes the toolpaths and regenerates. The
  skip-with-a-warning toolpath phase becomes ordinary error handling.
- The form schema: the bit-diameter fields' wording ("edit the toolpath in Carvepath to pick a
  tool from your Tool Database") becomes the Routing tab's tool wording; the "Needs Carvepath
  installed" text on `create_toolpaths` goes.

## 6. CAMCarve Euro Hinge (`easyhinge`)

The same shape, smaller:

- `Cargo.toml`, `plugin.json`: as §5 — the entries used are pocket, drilling and profile
  (`easyhinge/src/carvepath.rs:35`–`77`), so `routing.toolpath.pocket`, `.drill`, `.profile` plus
  `routing.job_setup`, `routing.tool.add`, `routing.list`, `.regenerate`, `.delete`. No
  `sketch.inspect` needed: every pick is every profile (`loops: []`).
- `src/lib.rs`: the same drops and adds; `cleanup()` (the `EH_` timeline deletion) stays — the
  toolpath delete no longer removes the drawings, and the plugin already deleted its own sketches.
- The form schema: the same wording changes; the four bit-diameter fields become `routing.tool.add`
  calls (cup, screw pocketing, screw drill, profile bits), each toolpath naming its tool.

## 7. CAMCarve Lightbox Frame (`lightbox-frame`)

The frame plugin, same shape again with its own details:

- `Cargo.toml`, `plugin.json`: as §5 — the entries used are pocket, profile and quick-engrave
  (`lightbox-frame/src/carvepath.rs:130`–`208`), so `routing.toolpath.pocket`, `.profile`,
  `.quick_engrave`, plus `routing.job_setup`, `routing.tool.add`, `routing.list`, `.regenerate`,
  `.delete`. No `sketch.inspect`: every pocket and profile pick is every closed shape of its
  layer's sketch, and the label engrave picks the line ids the run recorded while drawing.
- `src/carvepath.rs`: the three `Request::new` kinds carry field for field into the routing kinds —
  pocket (`style: "offset"`, `allowance`, `final_pass`, `ramp_angle_deg`), profile
  (`side: "outside"`, `direction: "climb"`, `allowance`, tabs through `tab_placement`/
  `tab_length`/`tab_thickness`/`tabs`), quick-engrave (`fill: "none"`, `tool_type`) — and the
  two-tool pocketing, the `LF - ` names with their depth, and the bit-fit notes are unchanged.
  `Pick::Shapes` (every closed shape) becomes `{"type":"profiles","sketch":id,"loops":[]}`;
  `Pick::Lines` (the label's text) becomes `{"type":"curves","sketch":id,"curves":[ids]}`.
- `src/lib.rs`: the same drops and adds. `job_params` (`lib.rs:196`) takes the larger of the plan's
  size and the current job size, read today from Carvepath's metadata (`job_size`, `lib.rs:198`) —
  under routing, from `routing.list`'s job. `design_tools` (`lib.rs:234`) becomes `routing.list`'s
  tools; the Tool Database kind check (end mill or bull-nose, `carvepath.rs:71`) stays, with the
  form's wording becoming the Routing tab's tool wording. The bits the form gives by diameter, with
  no library tool behind them, become `routing.tool.add` calls before the first toolpath naming one.
- Stale handling: the `LF - ` prefix and `stale()`'s matching stay (`lib.rs:258`); `remove_stale`
  (`lib.rs:285`) becomes `routing.toolpath.delete` per name. The delete leaves the sketch, and the
  run already deletes the last run's drawings itself (`timeline.delete`, `lib.rs:289`) — but only
  the last run's: a stale toolpath's drawing from an older run now needs its own delete, by the
  name `routing.list` gives.
- The graceful degradation goes away: "Carvepath isn't installed → the frame is drawn, without the
  Job Setup or toolpaths" (`lib.rs:294`–`308`) can no longer happen.
- Budget: the `needed` count (`lib.rs:268`) loses the locate, the per-entry approvals and the
  per-toolpath runs; `CALL_BUDGET` stays at 250.

## 8. What does not change, and what improves

- The forms' fields, the plugins' unit parsing and door geometry, and every sketch command are
  untouched — the migration is only the toolpath drive.
- **Undo**: the whole run is one transaction, one undo step (the P9.1 test asserts it), where
  today each Carvepath form run is its own step.
- **Budget**: `requests.len() + 1` host commands per toolpath phase instead of locate plus
  per-entry approvals plus per-toolpath runs.
- **Re-runs**: a toolpath can be updated in place by id instead of deleted and remade. 1.0 should
  keep the proven delete-and-recreate flow (`stale()`'s order logic) and leave
  `routing.toolpath.move`-based in-place updates to a later version.
- The graceful degradation goes away: "Carvepath isn't installed → build the doors, skip the
  toolpaths" can no longer happen — the commands are in the app, and a refusal fails the whole run
  cleanly. That is the point of the move.

## 9. Open decisions (owner)

1. The carvepath-addon 1.0 release — after the go-ahead, on its own schedule.
2. `min_host_version` — the routing release's version number.
3. Whether the three plugins ship in the same wave as the add-on 1.0 (they pin its tag).
4. Delete-and-recreate for 1.0, in-place updates later (§8) — or the other way.