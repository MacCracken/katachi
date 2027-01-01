# katachi — Roadmap

> The order of work up to 1.0.0. Each phase is one step: it ends with its tests, documents and a CHANGELOG entry, and the gate passes. The
> [plan](plan.md) has the reasons and the design; [`state.md`](state.md) says where it stands.

**The goal**: the library under an eventual frontend for 3D modeling and rendering, in the manner of Blender or bloodshot
([plan](plan.md#14-where-it-leads-a-frontend)). The kiran port keeps priority over all of this.

| Release | Theme | Milestone | State |
|---|---|---|---|
| **0.1.0** | First models | M0 to M3 | released 2026-12-27 |
| **0.1.1** | What others needed first | 5.3, and numbers at the vertices | released 2026-12-28 |
| **0.1.2** | Reading and choosing | 4.1, and moving one vertex | 2026-12-29 |
| **0.2.0** | Editing | M4 | 2026-12-29 |
| **0.3.0** | For games | M5 | 2026-12-30 |
| **0.4.0** | Solids | M6 | 2026-12-30 |
| **0.5.0** | Ready for the frontend | M7, katachi's half | 2026-12-30 |
| **0.6.0** | What a hand does | M8 | 2026-12-30 |
| **0.7.0** | For games and windows | M9 | 2026-12-30 |
| **0.8.0** | Hardening | | 2026-12-30 |
| **0.9.0** | Freeze, after kiran's port | | 2026-12-31 |
| **1.0.0** | Stable | | |

## 0.1.0 — First models ✅

- [x] **M0 Preparation** — repository, decisions, probes
- [x] **M1 First model** — the mesh, basic shapes, transforms, materials, normals, parameters, glTF writer
- [x] **M2 Seeing it** — `katachi-view`: a sheet of six views in which mistakes are magenta and red
- [x] **M3 Real shapes** — solids from outlines, copies, places in a texture, `check`, integer tables. mine-cart runs with its cart from a model

## 0.1.1 — What others needed first ✅

- [x] **5.3 Images** (2026-12-28), for hada. They were planned for 0.3.0.
- [x] **Numbers that vertices carry** (2026-12-28), for ayatsuri, which gives models bones. The writer brings them to the right vertices of the file and doesn't know what they mean
      ([ADR 0013](../adr/0013-vertices-carry-numbers.md)).

## 0.1.2 — Reading and choosing ✅

- [x] **4.1** (2026-12-29), the first phase of M4, ahead of the rest: ayatsuri needs it to bend a model.

## 0.2.0 — Editing (M4) ✅

*Done when* a prop with hard surfaces and rounded edges is made only with these calls, and `check` finds nothing. It is [the radio](../../examples/radio.cyr).

- [x] **4.1 Reading and choosing** (2026-12-29). A public way to read a mesh: vertices, faces, corners, neighbours. Choosing faces and edges by direction, angle or
      place, so that a model doesn't depend on face numbers ([ADR 0014](../adr/0014-faces-are-chosen-by-what-they-are-like.md)). One vertex can be moved, which ayatsuri asked for.
      Also: the gate fails in CI when it had to skip a part.
- [x] **4.2 Extrude a face, and inset** (2026-12-29). Each says which faces it made. Chosen faces that meet go out as a coat, as a block or each by itself, and an inset has one rim around all or
      one in each ([ADR 0015](../adr/0015-edits-keep-the-numbers.md)).
- [x] **4.3 Cut and bridge** (2026-12-29). A cut along a plane, which only divides, or takes the other side away with or without a lid; a bridge between two openings, so that a tunnel through a box is
      one call ([ADR 0016](../adr/0016-cuts-and-bridges.md)).
- [x] **4.4 Bevel** (2026-12-29). Edges are taken off flat or round, and meet in corners of three, in mitres, or end at a third face. Others are refused with an error. Round edges leave the light on the
      faces beside them as it was ([ADR 0017](../adr/0017-round-edges-leave-flat-faces-flat.md)).
- [x] **4.5 Subdivision** (2026-12-29) after Catmull and Clark, with sharp edges: the marks where the light breaks hold them, and can be taken away
      ([ADR 0018](../adr/0018-sharp-marks-hold-a-subdivision.md)).
- [x] **Release 0.2.0** (2026-12-29)

Every edit is one call with numbers and changes nothing when it fails, so that the frontend can record it, repeat it and take it back.

## 0.3.0 — For games (M5) ✅

*Done when* one model has three levels of detail, places in the texture that don't overlap, and a picture on its surface that `katachi-view` shows.

- [x] **5.1 Unwrapping** (2026-12-29). Seams by hand or by angle, and more where they don't suffice: no length is off by more than the model allows, and with a limit of 1 a part comes out as its net of
      paper ([ADR 0019](../adr/0019-seams-are-cut-until-it-lies-flat.md)).
- [x] **5.2 Packing** (2026-12-29) the pieces of a material, or all, into one texture with a gap that is kept, and into the holes of others
      ([ADR 0020](../adr/0020-one-picture-for-each-material.md)).
- [x] **5.3 Images** (2026-12-28, ahead of the others, as hada needed a first user). A material names its color, normal and roughness maps, and the
      `.glb` holds them. The stool is made of oak that [hada](https://github.com/MacCracken/hada) computed.
- [x] **5.4 Reduction** (2026-12-29) to a number of triangles or by an error in metres. Seams, sharp edges and places in the texture stay, so that all levels of detail share one picture
      ([ADR 0021](../adr/0021-a-reduction-takes-vertices-away.md)). [The urn](../../examples/urn.cyr) has three.
- [x] **5.5 Baked shading** (2026-12-29) at the corners, for games without light: how much of the sky each one sees, and a sun with shadows
      ([ADR 0022](../adr/0022-light-is-kept-at-the-corners.md)).
- [x] **5.6 The last two checks** (2026-12-30): `self_overlap`, a surface that passes through itself or stands in its own body, and `thin_part`, a wall thinner than the model allows. Between parts the
      model says what has to stay apart ([ADR 0023](../adr/0023-no-place-is-inside-twice.md)). It found round corners that passed through themselves, which are repaired.
- [x] **Release 0.3.0** (2026-12-30). [The urn](../../examples/urn.cyr) is what it was done with.

## 0.4.0 — Solids (M6) ✅

*Done when* the bracket of the plan's §1.2 comes out closed, with sharp edges and within its number of triangles.

- [x] **6.1 Shapes as distances** (2026-12-30), and joining, cutting and blending them. Every place says how far it is from the solid, and which smooth surface decides there
      ([ADR 0024](../adr/0024-a-solid-knows-which-surface-decides.md)). A bundle of its own, `dist/katachi-solid.cyr`.
- [x] **6.2 The mesher** (2026-12-30), which skips empty space. Whatever the solid is, every edge of the mesh has exactly two faces ([ADR 0025](../adr/0025-a-solid-becomes-a-closed-mesh.md)).
- [x] **6.3 Sharp edges** (2026-12-30) in what it makes: vertices lie on edges and corners to the last digits, on round ones as well ([ADR 0026](../adr/0026-edges-are-where-two-sheets-meet.md)). And
      reduction with 5.4: [the bracket](../../examples/bracket.cyr) goes from 34,000 triangles to 3,000.
- [x] **Release 0.4.0** (2026-12-30)

## 0.5.0 — Ready for the frontend (M7, katachi's half) ✅

The window itself is the first step of the frontend, in a repository of its own. This is what it needs from the library.

*Done when* a program without a window turns a model, changes it with a slider and marks the face under a pixel (the maintainer, 2026-12-30: the release doesn't wait for the window). It is
`katachi-view examples/mug.cyml mug.png --view 60,35 --set width=0.12 --mark 420,340`.

- [x] **7.1 Picking** (2026-12-30): which face, edge or vertex a line of sight meets first ([ADR 0027](../adr/0027-an-edge-is-picked-as-it-is-seen.md)).
- [x] **7.2 Edits as a list** (2026-12-30) that can be saved, run again, and taken back with muharrir. A model from the window is a list of steps, and there is a way from it to a program and into one
      ([ADR 0028](../adr/0028-a-model-can-be-a-list-of-steps.md), [0029](../adr/0029-a-change-holds-what-comes-in-its-place.md)).
- [x] **7.3 Small changes stay fast** (2026-12-30): a slider on a model of 10,000 faces answers within a frame or two. It was 107 ms, and is 16 to 34
      ([ADR 0030](../adr/0030-a-window-gets-numbers-of-its-own.md)).
- [x] **7.4 The tool `katachi`** (2026-12-30): `new` makes a starter model, `check` takes any `.glb`, and lists of steps have the commands of a model. It reads files from strangers, so it is fuzzed
      ([ADR 0031](../adr/0031-the-tool-believes-nothing-in-a-file.md)).
- [x] **Release 0.5.0** (2026-12-30). The frontend itself has no name and no repository yet, and begins on the maintainer's word.

## 0.6.0 — What a hand does (M8) ✅

A window needs edits that no program had asked for: what is chosen is moved, turned, made larger or deleted. They come before the hardening (the maintainer, 2026-12-30), so that they are tested and settled
together with everything else, and because they decide what a choice looks like.

*Done when* a list of steps makes a thing from a box only with these and the edits of M4, every step of it can be taken back, and `check` finds nothing. It is
[the anvil](../../examples/anvil.cyml).

- [x] **8.1 Names and shapes of the calls are settled** (2026-12-30). A call says what it is about, one thing has one name, and `scripts/rename.sh` brings older projects along
      ([ADR 0032](../adr/0032-a-call-says-what-it-is-about.md), [guide](../guides/moving-to-0.6.md)). Materials, pictures and sliders can be read, which a window needs.
- [x] **8.2 Choosing vertices, and moving, turning and scaling what is chosen** (2026-12-30): faces, edges or vertices ([ADR 0033](../adr/0033-a-hand-is-believed.md)).
- [x] **8.3 Deleting chosen faces, and closing an opening** (2026-12-30). One edge names an opening, and the way around it is found ([ADR 0034](../adr/0034-the-way-around-an-opening-is-found.md)).
- [x] **8.4 Making two parts one, and joining vertices** that lie on each other (2026-12-30). A part that went away leaves its number ([ADR 0035](../adr/0035-a-part-that-went-away-leaves-its-number.md)).
- [x] **Release 0.6.0** (2026-12-30)

## 0.7.0 — For games and windows (M9) ✅

Before the hardening the plan was compared with what games and a window like Blender's need (2026-12-30). Two things change what calls do and so have to come before 1.0.0. kiran's levels show models since its phase 8.1, with glass,
holes and pieces that hang on each other, and katachi couldn't write any of these. The maintainer decided: the number of a face goes away from the calls for textures; what hangs on a part goes along with it; rings of
edges can be cut as well as chosen; and a list says with a step that one thing stands on another.

*Done when* a model with glass, glow and a wheel that hangs on it is made as a list, `check` finds nothing, and kiran shows the wheel turning about its own axle. It is [the hand cart](../../examples/handcart.cyml). kiran
draws its glass and its wheels, turned by their nodes, and since its 2.0.0 its glow.

- [x] **9.1 A choice that is too old is refused** (2026-12-30). It named other faces or edges then, without a word ([ADR 0036](../adr/0036-a-choice-knows-when-it-is-too-old.md)).
- [x] **9.2 Textures on chosen faces** (2026-12-30), moved, turned and scaled there; and a pick says where on the picture it is, for a program that paints ([ADR 0037](../adr/0037-textures-go-on-chosen-faces.md)).
- [x] **9.3 Glass, glow, and surfaces with holes** (2026-12-30), as glTF has them ([ADR 0038](../adr/0038-what-is-seen-through-and-what-glows.md)).
- [x] **9.4 Pivots, parts that hang on others, sizes, and a step that places** (2026-12-30). What hangs on a part goes along with it, in the file and here ([ADR 0039](../adr/0039-what-hangs-goes-along.md)).
- [x] **9.5 Rings and rows of edges, and a cut along a ring; growing a choice; splitting faces off, doubling them, and turning them over** (2026-12-30), all from what somebody clicked on
      ([ADR 0040](../adr/0040-rings-rows-and-faces-that-leave.md)).
- [x] **Release 0.7.0** (2026-12-30)

Left for later, as they can be added without breaking anything: cutting one part with another, moving a side while its neighbours stay in their planes, and sliders for colors and for yes and no.

## 0.8.0 — Hardening ✅

- [x] **10.1 The calls once more** (2026-12-30). What 0.6.0 and 0.7.0 added was read together with the rest. No call changes its meaning.
- [x] **10.2 The hardening pass** (2026-12-30): each step with arguments that it wasn't meant for, and with one allocation refused at a time ([tests/every.cyr](../../tests/every.cyr)); models with very many parts; bounds checked in suites and
      fuzzers; benchmarks before and after.
- [x] **10.3 Security audit** (2026-12-30), of everything that reads a file or a command line ([the audit](../audit/2026-12-30-audit.md), [ADR 0041](../adr/0041-a-model-has-an-end.md)).
- [x] **10.4 Documents** (2026-12-30): [all calls](../reference.md) on one page, written from the comments, and the guides compared with the code.
- [x] **Release 0.8.0** (2026-12-30)

## 0.9.0 — Freeze ✅

It waited until kiran's port was done, so that what comes up while katachi's models are used there can still change a call (the maintainer, 2026-12-30). kiran 2.0.0 is out since 2026-12-31.

- [x] **11.1 Feedback is repaired** (2026-12-31), from kiran and from everybody else who uses katachi. Every sample model was tried in kiran, and the calls were read in the four projects that use them: [the list](before-the-freeze.md) has what came up.
      A part with a pivot was in the wrong place once the model had bones; that is repaired.
- [x] **11.2 The calls are frozen** (2026-12-31): names, arguments, constants, records, the lists of steps and the commands ([ADR 0042](../adr/0042-what-is-frozen.md)). The maintainer took the [proposals](before-the-freeze.md#what-was-decided) as they were: five names and one order
      changed for the last time, and a model can refuse. [A guide](../guides/moving-to-0.9.md) and a script bring older models along, and the gate names whatever is gone, has changed or is new.
- [x] **Release 0.9.0** (2026-12-31). From here to 1.0.0 there are only repairs

## 1.0.0 — Stable

- [x] Every public function documented and tested, 80 % coverage or more (2026-12-31: 276 calls on [a page](../reference.md), all but `katachi_main` run by a suite, and that one by every sample model)
- [x] The same bytes for every sample model on three targets, in CI (2026-12-30: on a real aarch64 Linux and a real Windows)
- [ ] Every check of the plan's §6.3 has a model that fails it and one that just passes
- [x] `katachi check` fuzzed with hostile files (2026-12-30)
- [x] Benchmarks recorded (2026-12-30: [state](state.md#speed))
- [ ] Two consumers in use. The first is cyrius-mine-cart. The second is a game on kiran 2.0.0 that ships a `.glb`, or the frontend
- [ ] The security audit once more, for what 0.9.0 added: the text of `refuse`, and what `--for kiran` counts in a file. That of [2026-12-30](../audit/2026-12-30-audit.md) has no open finding
- [ ] ayatsuri and tawami are on the frozen calls. Copies of both were tried with 0.9.0. tawami is since its 0.7.0 (released 2026-12-31), and misses no call; a few of its tests still read records whose names begin with `_`
- [ ] The freeze names two habits that ayatsuri relies on: the form of a file with bones, and that the vertices of a part follow each other ([note](issues/2026-12-31-two-habits-that-ayatsuri-relies-on.md)). Both hold in 0.9.0, and no code has to change
- [ ] The guide says that `self_overlap` leaves out faces with a two-sided material within their own part: 0 then doesn't mean that a sheet stays out of itself. tawami took it so ([note](issues/2026-12-31-self-overlap-leaves-out-two-sided-faces.md)). No code has to change
- [x] From here on a call doesn't change its meaning without 2.0.0 (2026-12-31, [ADR 0042](../adr/0042-what-is-frozen.md))

## Out of scope for 1.0

- Animation is [ayatsuri](https://github.com/MacCracken/ayatsuri)'s, painting textures rasa's, and sculpting with a brush would be a library of its own ([plan](plan.md#13-who-owns-what)). Simulation and rendering films aren't
  planned here either
- Making and compressing textures: [hada](https://github.com/MacCracken/hada)
- CAD exchange and exact curved surfaces: a module of the library for sculpting ([plan](plan.md#13-who-owns-what))
- Reading other formats for editing
