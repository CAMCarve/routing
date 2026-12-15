# Machine test plan — the routing tab's cutting test set

Written 2026-12-15 for work package P10.3. This is the owner's cutting test set — *Carvepath
toolpath test set: one shape per toolpath* (3 Dec 2026, 15 G-code files, one per toolpath, on one
board) — regenerated from the native Routing tab, with the same shapes, the same setups, the same
pass criteria, and a blank results log. The owner runs them at the machine.

Everything below reproduces the test doc's run, except where §7 flags a difference the native tab
makes (the tool database's numbers, the 3D reading, tool numbering). The pass criteria are the
test doc's, unchanged: **Cut family** (01–06) sizes and depths within 0.2 mm; **Carve family**
(07–12, 15) judged by eye — sharp even edges, right depth at the deepest point, depths within
0.2 mm; **Relief family** (13–14) its own criteria. A WARNING comment in any exported file is
real: stop and check it.

---

## 1. What is needed before the first cut

- **A SolidCraft dev build with the Routing tab.** The tab lives on `CAMCarve/routing-solidcraft`
  branch `routing`; the released CLI (0.60.2) cannot open its designs — the routing host version
  (0.63.0) is unreleased. Build or run the dev branch, as the phase-5 screenshots did.
- **The board:** one 24 × 16 × ¾ in MDF sheet (609.6 × 406.4 × 19.05 mm), clean and flat.
- **Probe, depth gauge, calipers.** An M20 × 1.5 bolt for test 06. The dragon photo image file
  for test 15 (the plugin embedded it; the native Photo V-carve dialog picks it from disk).
- **The shapes are redrawn natively** (§3). The old `Carvepath test set.sc` design's toolpaths
  cannot cut as they stand — their sources are the plugin's own sketches — but the import command
  (`routing.import_carvepath`) shows what came over, and the shapes themselves are simple.

## 2. Setups (the ROUTING tab's dialogs)

Same as the test doc, in the native dialogs:

**Job Setup** — single sided; 609.6 × 406.4 × 19.05 mm; XY datum lower left; Z zero on the
material surface; material corner at 0, 0 in the design. Units mm.

**Machine Setup** (the design's tool library machine) — clearance/safe Z 5 mm; plunge gap 2 mm;
home X0 Y0 Z20; tool change by pause (M0); spindle start by pause. Each file starts the spindle,
stops with a message until Continue is pressed, cuts, then goes home. Post: grbl; output units mm
(G21) — as the test doc's files are.

**Zeroing** — X0 Y0 on the board's lower-left corner; Z0 on the board's top with the probe, and
again after every bit change. Settle the open Z-zero question first: the test doc's earlier cuts
came out 0.58 to 0.75 mm too deep. Every depth below assumes Z0 is exactly on the board's top.

**Material: MDF.** Feeds and speeds come from the tool database's MDF row — the Tool Database
panel shows them per tool. Note the native starter set's numbers differ from the plugin's (the
test doc's example, 3240 mm/min with the ¼ in end mill, was the plugin database's; the native
starter's MDF row for the ¼ in end mill is 4060 mm/min at 18000 rpm). The pass criteria are
geometric, so either database's values run the set; the doc's "plunge/speed of cut seemed
aggressive" notes (07, 10, 11, 12) are worth re-judging with the native numbers.

## 3. The design — one native design, fifteen shapes on a grid

One new design. Shapes sit on a 152.4 × 101.6 mm grid (4 columns, 4 rows), so each is easy to
find; centres are from the board's lower-left corner, as the test doc's layout table has them.
Draw the 2D shapes as sketch geometry; model the relief disc (§5, tests 13–14) as a 3D body. One
toolpath per shape, in the Toolpaths panel, named to match the file numbers below.

| Files | Shape | Centre X, Y (mm) |
|---|---|---|
| 01 Profile, 02 Chamfer | 60 × 40 rectangle | 76.2, 50.8 |
| 03 Pocket 1 | 50 × 30 rectangle | 228.6, 50.8 |
| 04 Drilling | three 3 mm circles, 20 mm apart | 381.0, 50.8 |
| 05 Pocket 2, 06 Thread Milling | 18.2 mm circle | 533.4, 50.8 |
| 07 V-carve | diamond 50 × 10 (points at X 51.2 and 101.2) | 76.2, 152.4 |
| 11 Inlay pocket | diamond 30 × 8 | 228.6, 152.4 |
| 08 Quick Engrave | 40 mm circle around a 20 mm square | 381.0, 152.4 |
| 09 Fluting | three 60 mm lines, 15 mm apart | 533.4, 152.4 |
| 10 Prism | 12 mm square | 76.2, 254.0 |
| 15 Photo V-carve | 90 × 90 mm dragon photo (image placed from X 183.6, Y 209) | 228.6, 254.0 |
| 13 3D Roughing, 14 3D Finishing | 60 mm disc, 8 mm tall, 6 mm round-over | 533.4, 254.0 |
| 12 Inlay plug | diamond 30 × 8 in a 40 × 18 block | 228.6, 355.6 |

## 4. Tools — pick by name, not number

The native starter library carries the test set's tools; its tool numbers differ from the plugin's
(the plugin's fixed T1–T99 list is gone — §1 of the parity report, row 2), so pick by name. The
one tool to add first:

- **4 mm thread mill** — not in any starter set (as in the test doc). Tool Database → New Tool →
  type *Thread mill*, diameter 4 mm; the editor names it "4 mm thread mill". Give it cutting data
  for MDF (the test doc's run used the machine's own thread-milling feeds).

| Test doc's tool | Native library name |
|---|---|
| T2 ¼ in end mill | 1/4 in end mill |
| T1 ⅛ in end mill | 1/8 in end mill |
| T9 90 deg V-bit | 90 deg V-bit |
| T11 3 mm drill | 3 mm drill |
| T10 30 deg engraver, 0.2 tip | 30 deg engraver 0.2 mm tip |
| T5 ¼ in ball nose | 1/4 in ball nose |
| T4 ⅛ in ball nose | 1/8 in ball nose |
| T8 60 deg V-bit | 60 deg V-bit |
| 4 mm thread mill (not in DB) | add it (the bullet above) |

## 5. The fifteen tests — native reproduction and pass criteria

Run 01 before 02, 05 before 06, and 13 before 14: each second file finishes what the first
started. Form values below are the test doc's run; anything not listed stays at the dialog's
default (every dialog opens on the engine's defaults — the ported Carvepath values).

### Cut family (01–06) — sizes within 0.2 mm, depths within 0.2 mm

**01 Profile 1** — Profile (`routing.toolpath.profile`), the 60 × 40 rectangle, side *outside*,
depth 6.0, two passes (pass depth 3.0), ramped entry (the form's ramp angle), climb, ¼ in end
mill. *Pass when:* the island inside the groove is 60.0 × 40.0 with square corners; the groove is
6.35 wide and 6.0 deep; its outer edge 72.7 × 52.7 with 6.35 mm corner radii.

**02 Chamfer 1** — Chamfer (`routing.toolpath.chamfer`), the island's top edge: a 45° chamfer, 3
wide (the form's chamfer width), tip at 3 deep on the outline, 90 deg V-bit. *Pass when:* flat top
54.0 × 34.0; chamfer 3.0 across and 3.0 down, even all round.

**03 Pocket 1** — Pocket (`routing.toolpath.pocket`), the 50 × 30 rectangle, inside, depth 4.0,
offset loops, pass depth 1.5 (the default — three passes), ⅛ in end mill. *Pass when:* 50.0 × 30.0
× 4.0; inside corners 1.6 radius; flat floor with no ridges between loops.

**04 Drilling 1** — Drilling (`routing.toolpath.drill`), the three 3 mm circles, depth 8.0, peck
2.0, full retract, 3 mm drill, no diameter filter. *Pass when:* 3.0 holes, centres 20.0 apart in
a line; a depth gauge reaches 8.0 at the point (about 7.1 at full width, for a 118° drill).

**05 Pocket 2** — Pocket, the 18.2 circle, depth 12.0, ¼ in end mill (the bore for the thread).
*Pass when:* 18.2 bore, 12.0 deep, flat floor.

**06 Thread Milling 1** — Thread Milling (`routing.toolpath.thread_mill`), an internal M20 × 1.5
right-hand thread, 10 deep, 2 radial passes, in the 05 bore: kind *internal*, hand *right*, pitch
1.5, thread depth left at the ISO default (0.6134 × pitch = 0.92), 4 mm thread mill. *Pass when:*
an M20 × 1.5 bolt screws in 10 mm by hand without forcing; thread depth 0.92 (major 20.0, minor
18.2). *Without a thread mill:* air-cut 06 with Z zero 1 in above the board — the cutter's centre
should circle at 8 mm from the bore's centre while it spirals down 1.5 mm per turn.

### Carve family (07–12, 15) — by eye: sharp even edges, right depth at the deepest point

**07 V-carve 1** — V-carve (`routing.toolpath.vcarve`), the diamond 50 × 10, 90 deg V-bit, depth
set to the diamond's full reach (the bit's theoretical reach for a 10 mm wide diamond at 90° is
5.0; the test doc's run cut 4.9 at the middle). *Pass when:* edges follow the diamond exactly; one
straight ridge-free centre line; 4.9 deep at the middle, running out to nothing at both points.

**08 Quick Engrave 1** — Quick Engrave (`routing.toolpath.quick_engrave`), the outlines of the 40
circle and the 20 × 20 square inside it, depth 0.5, fill *none* (outlines), 30 deg engraver 0.2 mm
tip. *Pass when:* circle 40.0 across, square 20.0 × 20.0 and centred in it; lines about 0.47 wide,
even, closed with no gap or overlap mark.

**09 Fluting 1** — Fluting (`routing.toolpath.fluting`), the three 60 mm lines, depth 3.0, ramp at
both ends, ¼ in ball nose. *Pass when:* flutes 15.0 apart; round-bottomed, 6.3 wide at full depth;
each tapers smoothly to nothing at both ends, all three alike.

**10 Prism 1** — Prism (`routing.toolpath.prism`), the 12 × 12 square, apex at the board's surface
(height 0 — the default), 90 deg V-bit, two passes (3 and 6 deep: pass depth 3.0). *Pass when:*
apex sharp at the board's surface over the centre; four flat 45° faces down to the 12 × 12 base at
6.0 deep; a V-groove round it about 24 × 24 at the surface.

**11 V-carve inlay 1** — Inlay (`routing.toolpath.inlay`), part *female* — the pocket: the diamond
30 × 8, 90 deg V-bit, pocket depth the diamond's full reach (the doc's run: 3.9 at the middle, 4.0
theoretical). *Pass when:* edges follow the diamond; 3.9 deep at the middle.

**12 V-carve inlay 2** — Inlay, part *male* — the plug: the same diamond, mirrored, standing in a
40 × 18 block, start depth 2.5. 11 and 12 are on one board for the test; in real use the plug is
cut on a second board, in the plug's wood. *Pass when:* saw the 40 × 18 block free, turn it over
and press the plug into the 11 pocket: it seats on its V walls without rocking, with a small gap
under it and its back proud of the board, ready to glue and plane flush.

**15 Photo V-carve 1** — Photo V-carve (`routing.toolpath.photo_vcarve`), the dragon photo 90 × 90,
placed from X 183.6, Y 209, grooves along X 1 apart (line spacing 1.0), direction X, 60 deg
V-bit; max depth left at the default (0 — the grooves just meet). *Pass when:* the dragon reads
clearly with dark areas darker; lines 1.0 apart; no groove deeper than 0.87 (1.0 wide).

### Relief family (13–14)

Both machine the same model: a disc 60 across and 8 tall with a 6 mm round-over on its top edge,
its top level with the board's surface (model gap 0 — the disc sits inside the job material box,
from Z −8 to 0, centred at 533.4, 254.0; both toolpath drawings lie over it). They work inside the
disc's 60 × 60 square, so the disc ends up standing in a square recess 8 deep.

**13 3D Roughing 1** — 3D Roughing (`routing.toolpath.roughing_3d`), Z-level clearing of the 60 × 60
square down to the disc, allowance 0.3, ¼ in end mill. *Pass when:* floor 7.7 deep; stepped
terraces on the round-over, about 0.3 outside the final shape everywhere; nothing cut outside the
60 × 60 square.

**14 3D Finishing 1** — 3D Finishing (`routing.toolpath.finishing_3d`), raster passes along X over
the whole square, down to the model (allowance 0, direction X), ⅛ in ball nose. *Pass when:* disc
60.0 across at its foot; flat top 48.0 across, untouched, level with the board; even 6 mm
round-over; floor 8.0 deep; fine scallop lines along X, no terraces left.

The test doc's run sampled the disc every 0.43 mm (the plugin read the body by rays at that
spacing, with slightly faceted curves). The native tab reads bodies with exact ray casting; the
job's resolution setting (standard/high/very high) is finer still. Expect curves at least as
smooth — the pass criteria are unchanged.

## 6. Cutting order and export

- **Order:** 01 → 15 as numbered, with 01 before 02, 05 before 06, 13 before 14. Re-zero Z after
  every bit change — the files change tools at 01→02, 02→03, 03→04, 04→05, 05→06, 06→07, 07→08,
  08→09, 09→10, 12→13, 13→14 and 14→15 (10, 11 and 12 all cut with the 90 deg V-bit), per the
  test doc's tools table.
- **Export:** the Export G-code dialog (`routing.export_gcode`), one file per toolpath, named 01–15
  in cutting order, grbl post, mm. The machine setup's tool-change pause (M0) and spindle-start
  pause carry into every file, as in the test doc.
- **WARNING comments** in any file: stop and check it (the test doc's rule; the native V-carve
  takes the bit's diameter from the library, so the doc's 3 Dec false "V-bit only reaches 1.59 mm"
  WARNING cannot recur).

## 7. What the native tab changes (flags)

1. **The build.** The tab needs the 0.63.0-era dev build (§1); the released CLI cannot open the
   design.
2. **Tool numbers.** Pick by name (§4); the native numbers differ from the plugin's T1–T99.
3. **Database values.** Feeds/speeds come from the native starter library's MDF rows (§2); they
   differ from the plugin's numbers.
4. **The 3D reading.** Exact ray casting, not the plugin's 0.43 mm sampling (§5, relief family);
   the resolution setting is finer.
5. **The thread mill.** Added to the library like the test doc's run (§4); the native tool editor
   names it "4 mm thread mill".
6. **The dragon photo.** Supplied as an image file from disk (§1); the plugin embedded it in the
   design.
7. **Laser.** Not in this set. The owner's separate laser test files (in `carvepath-tests`) need
   the machine-setup laser keys, which are a P8.1 follow-up (the D1 Pro defaults cut without a
   write path; no command writes them yet) — a later test day.
8. **The old design.** Its toolpaths cannot cut natively as they stand (plugin sketch sources);
   the shapes are redrawn (§3). `routing.import_carvepath` is there to show what came over, if the
   owner wants the comparison.

## 8. Results log

Fill in a row per file at the machine; measured values in mm. The right-hand column is the test
doc's baseline (3 Dec 2026, Carvepath 0.1.0) for comparison.

| File | Result | Date | Measured | Notes | Carvepath baseline (3 Dec) |
|---|---|---|---|---|---|
| 01 Profile 1 | | | | | Pass |
| 02 Chamfer 1 | | | | | Pass |
| 03 Pocket 1 | | | | | Pass |
| 04 Drilling 1 | | | | | Pass |
| 05 Pocket 2 | | | | | Pass |
| 06 Thread Milling 1 | | | | | Not run |
| 07 V-carve 1 | | | | | Pass (plunge/speed of cut seemed aggressive) |
| 08 Quick Engrave 1 | | | | | Pass |
| 09 Fluting 1 | | | | | (blank) |
| 10 Prism 1 | | | | | Pass (plunge/speed of cut seemed aggressive) |
| 11 V-carve inlay 1 | | | | | Pass (plunge/speed of cut seemed aggressive) |
| 12 V-carve inlay 2 | | | | | Pass (plunge/speed of cut seemed aggressive) |
| 13 3D Roughing 1 | | | | | Fail — fix submitted |
| 14 3D Finishing 1 | | | | | Fail — fix submitted |
| 15 Photo V-carve 1 | | | | | Fail — doesn't look like anything; needs a better image |

The 13/14 failures and the 15 image problem were the plugin's; the native tab's 3D reading and the
owner's new photo are the variables to watch. Everything else is expected to pass on the first
run; the doc's "aggressive plunge/speed" notes (07, 10, 11, 12) are re-judged against the native
database's MDF values (§2).