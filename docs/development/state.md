# katachi — Current State

> Refreshed every release. CLAUDE.md is preferences/process/procedures
> (durable); this file is **state** (volatile).

**Last updated**: 2026-12-31

## Version

**0.9.0**, of 2026-12-31. 0.8.0 came on 2026-12-30, and 0.7.0, 0.6.0, 0.5.0, 0.4.0 and 0.3.0 of the same day. 0.2.0 and 0.1.2 came on 2026-12-29. 0.1.1 came on 2026-12-28 and 0.1.0 on 2026-12-27.

## Where it stands

- **M0 to M3 are done**: basic shapes and solids from outlines, with materials, parameters and places in a texture, become a glTF file or a table of
  integers. `check` names mistakes, and `katachi-view` shows them in a picture of any `.glb`.
- **Phase 5.3 is done ahead of its release**: materials have pictures of their color, bumps and roughness. The stool is made of
  [hada](https://github.com/MacCracken/hada)'s oak, with a cushion of its cloth, and `katachi-view` shows it.
- **Vertices can carry numbers of another program into the file** ([ADR 0013](../adr/0013-vertices-carry-numbers.md)), for [ayatsuri](https://github.com/MacCracken/ayatsuri)'s
  bones. What they mean is not known here, and animation stays out of this library.
- **M4, editing, is done**, and that is 0.2.0. A mesh can be read, and faces and edges are chosen by what they are like ([ADR 0014](../adr/0014-faces-are-chosen-by-what-they-are-like.md)). Chosen faces are
  pushed and inset ([ADR 0015](../adr/0015-edits-keep-the-numbers.md)), parts are cut and openings joined ([ADR 0016](../adr/0016-cuts-and-bridges.md)), edges are taken off flat or round
  ([ADR 0017](../adr/0017-round-edges-leave-flat-faces-flat.md)), and coarse shapes are made round ([ADR 0018](../adr/0018-sharp-marks-hold-a-subdivision.md)). [The radio](../../examples/radio.cyr) is made
  only with these calls. **M5, for games, is done**, and that is 0.3.0: 5.1, unwrapping, 5.2, packing, 5.4, reduction, 5.5, baked light, and 5.6, the last two checks
  ([ADR 0019](../adr/0019-seams-are-cut-until-it-lies-flat.md), [0020](../adr/0020-one-picture-for-each-material.md), [0021](../adr/0021-a-reduction-takes-vertices-away.md),
  [0022](../adr/0022-light-is-kept-at-the-corners.md) and [0023](../adr/0023-no-place-is-inside-twice.md)). [The urn](../../examples/urn.cyr) shows the first three. **M6, solids, is done**, and that is 0.4.0:
  shapes as distances, a mesher whose meshes are closed whatever the solid is, and exact edges ([ADR 0024](../adr/0024-a-solid-knows-which-surface-decides.md),
  [0025](../adr/0025-a-solid-becomes-a-closed-mesh.md) and [0026](../adr/0026-edges-are-where-two-sheets-meet.md)). [The bracket](../../examples/bracket.cyr) shows it. **katachi's half of M7 is done**, and that is 0.5.0:
  picking ([ADR 0027](../adr/0027-an-edge-is-picked-as-it-is-seen.md)), models as lists of steps whose changes can be taken back ([0028](../adr/0028-a-model-can-be-a-list-of-steps.md),
  [0029](../adr/0029-a-change-holds-what-comes-in-its-place.md)), triangles that keep up with a slider ([0030](../adr/0030-a-window-gets-numbers-of-its-own.md)), and the tool `katachi`
  ([0031](../adr/0031-the-tool-believes-nothing-in-a-file.md)). [view/list.cyr](../../view/list.cyr) shows it without a window. **M8, what a hand does, is done**, and that is 0.6.0:
  calls have the names that they keep ([ADR 0032](../adr/0032-a-call-says-what-it-is-about.md)), and what is chosen is moved ([0033](../adr/0033-a-hand-is-believed.md)), deleted, and openings closed
  ([0034](../adr/0034-the-way-around-an-opening-is-found.md)), and parts are joined ([0035](../adr/0035-a-part-that-went-away-leaves-its-number.md)). [The anvil](../../examples/anvil.cyml) is made that way. **M9, for games and windows, is done**, and that is 0.7.0:
  choices know when they are too old ([ADR 0036](../adr/0036-a-choice-knows-when-it-is-too-old.md)), textures go on chosen faces ([0037](../adr/0037-textures-go-on-chosen-faces.md)), and there are glass, holes and glow
  ([0038](../adr/0038-what-is-seen-through-and-what-glows.md)), parts that hang on others ([0039](../adr/0039-what-hangs-goes-along.md)), and rings and rows of edges ([0040](../adr/0040-rings-rows-and-faces-that-leave.md)).
  [The hand cart](../../examples/handcart.cyml) shows it, and kiran draws its wheels where they belong, its glass and, since 2.0.0, its glow. A game can't turn a wheel by its name there yet (K3 in the [plan](plan.md#5-requests-to-other-projects)). **0.8.0 is hardening**: the
  [audit](../audit/2026-12-30-audit.md) says what was tried and found. **0.9.0 is the freeze**: what the calls are named, take and give back stays until 2.0.0
  ([ADR 0042](../adr/0042-what-is-frozen.md)). Before it all sample models were tried in kiran 2.0.0 and the calls read in the projects that use them ([what came up](before-the-freeze.md)). **Next: 1.0.0**, with only repairs until then. The frontend has no name yet ([roadmap](roadmap.md)).
- Not possible yet: moving a face so that the sides beside it stay in their planes. `katachi_move_chosen` moves it, and they lean along.
- `check` finds every mistake that the plan names, in models and in any `.glb`.

## Toolchain

- **Cyrius pin**: `6.7.24` (in `cyrius.cyml [package].cyrius`)

## Source

57 modules: 45 in `dist/katachi.cyr`, 17,500 lines; 4 more, for solids, in `dist/katachi-solid.cyr`, 20,600 lines; and 8 more, for lists of steps, in `dist/katachi-steps.cyr`, 23,600 lines. Twelve examples, three of them lists. The tool `katachi` has 2 modules, and `katachi-view` 7.

## Tests

- 46 suites with 3,348 checks, those on x86-64 with checked bounds of arrays, run on x86_64, aarch64 (qemu at home) and Windows (wine at home)
- 20 sample models, a table and 10 lists of steps, the same bytes on all three. The models are accepted by Khronos's validator 2.0.0-dev.3.10
- the order of the cart's table, judged by drawing it from 120 random places and comparing with a depth buffer
- every step of every list with arguments that it wasn't meant for and with one allocation refused, some 8,000 tries ([tests/every.cyr](../../tests/every.cyr)), and files and lists made to be slow, large or misleading
- 4 fuzzers under poisoned memory and with checked bounds: 6,000 damaged lists and 4,000 damaged files for the tool, 234 random solids, all of them closed, 1,500 random models a run, some with numbers at their vertices, read edge by edge and with choices older than the model, every file read back by soorat and compared with what `check` says, about 350 pushes and insets, 170 cuts, 20 bridges, 100 bevels, 220 lines along rings, 40 parts put on others, 65 subdivisions, 240 movements, 950 faces deleted, 150 openings closed, 150 parts joined, 60 welds, 150 parts laid flat, 110 textures packed, 240 reductions and 110 lightings, and 1,440 refused on the way, about 1,000 models checked again under stricter rules and at twice their size, and 6,000 damaged
  files for `katachi-view`'s reader
- [a list of all that is frozen](../frozen.txt), some 560 lines, compared with the code
- 3 broken models that `check` must name and pictures must show, and 20 approved pictures, on a GPU or on Mesa's software driver
- `bash scripts/gates.sh` runs all of it in a few minutes. On GitHub each part has a machine of its own, a real one for aarch64 and for
  Windows, and fails when something it needs is missing

## Speed

All 60 benchmarks were measured before and after 0.8.0 with a load of 2 to 6, and none got slower. A check takes about 20 s for a million triangles, 4,000 boxes 2 s, and the largest model of all, 10.6 million triangles, is made and written in 45 s.

`cyrius bench tests` on a Ryzen 7 5800H, 2026-12-27, on a quiet machine. A ball of 1,024 faces: made in 0.5 ms, written in 10 ms. One of 65,536
faces: 43 ms and 650 ms, of which 470 ms are normals. From a saved change to the sheet of the stool: about 2.4 s, 1.6 s of it compiling, or 2.0 s to a
single view. The sheet itself: 0.8 s on the GPU, 1.5 s without one.

A solid, on 2026-12-30 with a load of 22: the plan's bracket in cells of 1 mm, 62,000 triangles, in 1.6 s; [the example](../../examples/bracket.cyr) of some 25 solids, 34,000 triangles, in 1.6 s, and as long
again to reduce it to 3,000.

What M3 added, on a machine with a load of 19, where the older rows take 1.2 to 1.9 times as long: a plate with 9 round holes 27 ms, a lathe of 65
rings by 64 5 ms, a check of the ball of 1,024 faces 47 ms, a table of 246 triangles 450 ms. The cart's table takes 0.15 s, the whole command
included. Models compile as fast as before M3: 3.1 s under that load with either library.

Reading and choosing, with a load of 30, on the balls of 1,024 and of 65,536 faces: which faces meet at which edges 0.9 ms and 82 ms, all edges chosen 1.9 ms
and 150 ms, those that bend 42 ms and 2.9 s. Four fifths of the last go into the
normals: a face's normal is worked out again for each of its edges.

The numbers for edges are of before 0.5.0. Since then, with a load of 9: which faces meet at which edges 0.13 ms and 11 ms, and those edges that bend 1 ms and 74 ms.

A window, since 0.5.0, for a ball of 10,000 faces: triangles ready to draw in 13 ms, in 8 ms when it moved or changed its size, and 0.5 ms when nothing did. The face under the mouse 10 µs, the edge or vertex 0.1 ms.
A slider of a list, from its number to the triangles, with a push on that ball: 24 to 34 ms with little else running, up to 60 ms on a busy machine, and 3 to 5 ms when it only concerns the last part.

Edits, with a load of 30, on the same balls: all faces pushed out each by itself 34 ms and 2.5 s, all of them inset 46 ms and 2.7 s, the upper third as a coat 13 ms and 0.75 s, one face inset 2 to 5 ms
and 0.1 s. What an edit of one face takes goes into finding out which faces of the part meet.

What a hand does, with a load of 11, on a ball of 10,000 faces: half of it moved 0.6 ms, the faces around a pole deleted 17 ms and that opening closed 10 ms, two such balls joined 18 ms and welded 39 ms.

What a click on an edge and a cut along its ring do, with a load of 1, on that ball: the ring or the row 16 ms, the cut 11 ms, a face grown 25 times 134 ms, half of the ball split off 15 ms, and 0.6 ms to move a part on which 100 others hang.

A cut through the middle, with a lid and a load of 17: 7.082ms and 480.191ms on the two balls, 13.531ms across a plate with nine round holes. Edges taken off in four steps, with a load of 8: 2.126ms for a whole box, 343 ms for both rims of a disc with 1,024 sides. A box made finer, with a load of 10: 1,536 faces in 8.874ms, 98,304 in 737.165ms.

## Dependencies

- stdlib — see `cyrius.cyml`
- hisab 3.6.2 — exact vectors, the exact turn of three points, and the triangulation of an outline without holes
- abaco 2.11.0, only for lists of steps — formulas
- muharrir 0.24.1, only in one suite — undo and redo
- soorat 2.4.1 — in the tests and in the tool its strict glTF loader; for `katachi-view` its GPU half, with mabda 4.5.4, chitra 1.4.2 and kashi 1.5.0

What would help from them, noted for the maintainer:

- **cyrius**: its dead-code elimination refuses programs with abaco up to 6.7.24, so they are built with `CYRIUS_DCE=0` and are 4 MB large.
- **abaco**: a way to forget all variables. katachi empties the map behind `eval_vars` for that.

## Consumers

- cyrius-mine-cart: its cart, as a table ([ADR 0007](../adr/0007-mine-cart-first.md)). It holds the written table and doesn't depend on katachi. Since its 0.4.0 the table comes from ayatsuri's cart, whose rider has bones
- [ayatsuri](https://github.com/MacCracken/ayatsuri) 0.5.0, in the bundle for making models: katachi 0.1.2. A copy moved to 0.9.0 passes its ten suites for models, after one function of its cart was changed by hand, and writes mine-cart's table as it is
- [tawami](https://github.com/MacCracken/tawami) 0.6.0, in its bundle for models: katachi 0.1.0. A copy moved to 0.9.0 by the script alone passes its three suites for models
- [kiran](https://github.com/MacCracken/kiran) 2.0.0 reads the files: a level names a `.glb`. No game of ours ships one yet
- [hada](https://github.com/MacCracken/hada) makes the pictures of the stool and hands them over as bytes. It doesn't depend on katachi
