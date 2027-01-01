# Changelog

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [0.9.0] - 2026-12-31

The freeze: what katachi's calls are named, take and give back stays until 2.0.0, and a gate holds the code to it ([ADR 0042](docs/adr/0042-what-is-frozen.md)). Before that, katachi's models were used in kiran 2.0.0 and its calls were read in the projects that
use them ([what came up](docs/development/before-the-freeze.md)). Models have the same bytes as before, but for those with both bones and pivots.

### Breaking
The last ones. `bash scripts/rename.sh FOLDER --write` does nearly all of it in a project, and [a guide](docs/guides/moving-to-0.9.md) says the rest.

- **`katachi_place` takes the other part before the side**, as `katachi_center` and `katachi_join` do: `katachi_place(m, lamp, table, KATACHI_TOP, 0.0)`. An old call still compiles and is wrong. Lists of steps stay as they are.
- **Four names say what they are about**: `katachi_solids_init`, `_drop` and `_error` were `katachi_solid_init` and so on, `katachi_param_set` was `katachi_set`, `katachi_steps_slider` was `katachi_slider`, and `KATACHI_OPAQUE` was `KATACHI_SOLID`.
- **In lists of steps** `keep_bent` goes from `low` to `high` instead of `from` and `to`, and `seen_from` has `aside` instead of `side`.
- `KatachiProblem` has one more field at its end, `about`.

### Added
- **mesh** — `katachi_refuse` says that a model can't be made, and why: for parameters that don't go together, and for other libraries. In a list it is the step `refuse`, with a new kind of argument, `KATACHI_ARG_TEXT`. The error is `KATACHI_ERR_REFUSED`.
- **the tool `katachi`** — `katachi check FILE --for kiran` tells what kiran 2.0.0 refuses, as `too_large`: more than 32 MB of JSON, more than 256 MB of shapes and pictures, or more than 8,192 bones.
- **check** — a problem says what it is `about`, such as the picture that isn't there.
- [docs/frozen.txt](docs/frozen.txt) has a line for each call, constant, record, step and command that is frozen. The gate names every line that is gone, has changed or is new.
- The gate compares the names of arguments in functions and steps.

### Fixed
- **glb** — a part with a pivot, or on one that has, was in the wrong place once the model had bones: glTF takes no notice of where the node of such a mesh is. With `JOINTS_0` among the numbers of `katachi_glb_with` the file has no pivots now, and every
  vertex is where it is in the model.
- **names of arguments** — in 21 functions an argument was called something else than in their step or in the calls beside them, such as `id` for `material`. [All calls](docs/reference.md) promised the same names. No program has to change.
- **All calls** — three descriptions promised a second answer that the call doesn't give: `katachi_error_part`, `katachi_params_count` and `katachi_path_points`.

### Changed
- hisab 3.6.2, which is quicker where a third of a bevel's time goes, with the same bits. In the tests, the tool and `katachi-view` soorat 2.4.1. A project from `katachi new` lists this hisab as well.

## [0.8.0] - 2026-12-30

Hardening: what strangers' files, very large models, wrong arguments and little memory can do was tried, and what was found is repaired ([audit](docs/audit/2026-12-30-audit.md)). No call changes its meaning, and models have the same bytes as before.

### Security
- **A file from anywhere has an end in time and memory.** A `.glb` may have 12 million vertices for `katachi check` and 60 million for `katachi-view`, counted where its nodes put them; a small one could take any amount of memory. No array of a model takes more than
  1 GB, and a list has 4,096 sliders at most ([ADR 0041](docs/adr/0041-a-model-has-an-end.md)).
- **Names from files can't command the terminal.** The tool and the commands of a model show control characters and marks that turn a text around as `?`, and as `\u001b` in JSON.
- **A picture that a list names can't be a device of Windows**, such as `con` or `aux.png`, or end with a dot or a space.

### Fixed
- **glb, steps, show, play** — when memory was refused once and not again, writing a `.glb` could crash, saving a list could leave out a piece of it, a window could get wrong triangles, and a step could count as failed that had been done.
- **tool** — `build` and `table` don't write over a list, `convert` not over the list that it reads, and `--triangles 1e6` is a million.
- **check** — `katachi_problem` is 0 for a number that isn't in the list.
- **calls** — the table of calls had room for four more and no check.

### Added
- [All calls](docs/reference.md): every function, record and constant on one page, written from the comments in the code by `scripts/reference.sh`.
- **step** — `KATACHI_MAX_SLIDERS`.

### Changed
- `KATACHI_ERR_COUNT` says "too few or too many, such as of segments, sides, copies or sliders".

### Performance
- `check` looks at each part by itself where parts may be in each other: 4,000 boxes 2 s instead of more than 20 s. Surfaces that cross themselves everywhere: 16,000 triangles 1.1 s instead of 14.9 s.
- `katachi check` on a `.glb` with whole numbers as places, such as a grid, no longer takes time by the square of its size.
- Lists with very many steps, names or numbers take time by their length. `katachi_sharpen` and `katachi_paint` look only at the part that they are for.

## [0.7.0] - 2026-12-30

What games and windows still missed: glass and glow, parts that hang on others, textures on chosen faces, and cuts along a ring of edges. Models have the same bytes as before, once
[their programs have moved](docs/guides/moving-to-0.7.md).

### Breaking
- **A choice that is too old is refused**, with `KATACHI_ERR_CHOICE`. After an edit that gives faces, edges or vertices other numbers it meant others until now, without a word. Choose again after such an edit
  ([ADR 0036](docs/adr/0036-a-choice-knows-when-it-is-too-old.md)).
- **`katachi_uv_fit` and `katachi_uv_flat` don't take the number of a face any more**, and `katachi_uv_scale` is `katachi_uv_size`. [A guide](docs/guides/moving-to-0.7.md) and `scripts/rename.sh` help
  ([ADR 0037](docs/adr/0037-textures-go-on-chosen-faces.md)).

### Added
- `examples/handcart.cyml`: a hand cart with a lantern, in 107 steps. Most of its things are put on, under or beside each other.
- **ring** — `katachi_choose_row` chooses the edges that go on from one end to end, `katachi_choose_ring` those across from it, face after face, and `katachi_divide_chosen` cuts along them
  ([ADR 0040](docs/adr/0040-rings-rows-and-faces-that-leave.md)).
- **split** — `katachi_split_chosen` makes a part of chosen faces, `katachi_copy_chosen` one of copies of them, and `katachi_flip_chosen` turns them over.
- **choose** — `katachi_choice_grow` takes in what touches the chosen ones, and `katachi_choice_shrink` leaves the outermost out.
- **hang** — `katachi_pivot` says where a part turns, and `katachi_hang` hangs it on another one: a wheel on a cart. The file has it as nodes, and here moving, turning, scaling and copying a part takes along what hangs on it. Models in
  which nothing hangs have the same bytes as before ([ADR 0039](docs/adr/0039-what-hangs-goes-along.md)).
- **hang** — `katachi_place` puts a part on, under or beside another one, and `katachi_center` in its middle. `katachi_bounds` and `katachi_volume` tell how large a part is.
- **material** — `katachi_see_through` makes glass, `katachi_holes` leaves and fences, and `katachi_glow` lamps and screens, with a map of its own, `KATACHI_GLOW_MAP` ([ADR 0038](docs/adr/0038-what-is-seen-through-and-what-glows.md)).
- **katachi-view** — it shows glass and holes without painting their inside magenta, and what glows as bright.
- **uv** — textures are laid on chosen faces, together or each by itself, with `katachi_uv_box_chosen`, `_flat_chosen` and `_fit_chosen`, and the picture there is moved, turned and scaled with `_move_chosen`, `_turn_chosen` and
  `_scale_chosen`.
- **pick** — a face that was picked has the place on its texture in `hit.u` and `hit.v`.

### Fixed
- **edit** — `katachi_extrude_chosen` with `KATACHI_COAT`, and insetting, could leave a bent face so twisted that the model couldn't be written any more. That is `KATACHI_ERR_FOLD` now, and nothing changes.

### Performance
- On a ball of 10,000 faces, with a load of 1: a ring or a row of edges is found in 16 ms, cutting along one takes 11 ms, and splitting half of it off 15 ms. A part on which 100 others hang moves in 0.6 ms.

## [0.6.0] - 2026-12-30

What a hand does in a window: what is chosen can be moved, turned, scaled and deleted, openings are closed and parts made one. And calls, arguments and files have the names now that they keep. Models that 0.5.0 made
have the same bytes, once [their programs have the new names](docs/guides/moving-to-0.6.md).

### Breaking
- **Many calls have new names.** `bash scripts/rename.sh FOLDER --write` renames them in a project, and [a guide](docs/guides/moving-to-0.6.md) lists them all with what no script can do. Models have the same bytes
  ([ADR 0032](docs/adr/0032-a-call-says-what-it-is-about.md)).
  - What draws an outline begins with `path_`: `katachi_path_to`, `_curve`, `_smooth`, `_hole`, `_rectangle`, `_circle`.
  - `katachi_error_about`, `katachi_formula`, `KatachiSolids` and `KATACHI_ERR_UNKNOWN` were `katachi_error_image`, `katachi_worked`, `KatachiSolid` and `KATACHI_ERR_KNOWN`.
  - In lists of steps a slider goes from `low` to `high`, a `cut` has a `distance`, a `reduce` an `error` and a `solid_torus` a `tube`, and `choose_these` says `what`.
  - `katachi_pack` takes `how` before the numbers, as the other calls do.
  - `katachi_edge_sharp` and `katachi_edge_bend` don't take the part any more: the links know it.
  - `katachi_sight` and `katachi_steps_explain` return an error code.
  - Records that only the library uses begin with `_`.

### Added
- **reshape** — `katachi_move_chosen`, `katachi_turn_chosen` and `katachi_scale_chosen` move chosen faces, edges or vertices, about their middle or the origin
  ([ADR 0033](docs/adr/0033-a-hand-is-believed.md)).
- **open** — `katachi_delete_chosen` takes chosen faces away, or those around chosen edges and vertices, and gives back the edges of the opening. `katachi_close_chosen` closes openings, each by one or more of its edges
  ([ADR 0034](docs/adr/0034-the-way-around-an-opening-is-found.md)).
- **join** — `katachi_join` makes two parts one, `katachi_weld` joins vertices that lie on each other and takes away what is between them, and `katachi_delete` takes a part away. The numbers of other parts stay
  ([ADR 0035](docs/adr/0035-a-part-that-went-away-leaves-its-number.md)).
- **choose** — vertices can be chosen, by `katachi_choose_vertices`, by numbers or by clicks, and `katachi_choose_from` goes from faces to edges to vertices and back.
- `examples/anvil.cyml`: an anvil from one box, in 47 steps that a hand could have made, with five sliders.
- **material, image** — `katachi_material_at` and `katachi_image_at` read a material and a picture: what a window needs to draw them.
- **params** — `katachi_param_at` reads a parameter or a slider by its number, with its range and its help, for a panel that shows them all.
- **steps** — what `katachi_steps_explain` writes can be used as a text as it is: a 0 follows it.

### Fixed
- **the tool `katachi`** — a project from `katachi new` leaves out the code that it doesn't use: its program is 0.4 MB large instead of 2.6.

## [0.5.0] - 2026-12-30

What a frontend needs: a model as a list of steps that can be saved, changed and taken back, triangles that keep up with a slider, and what is under the mouse. And a tool, `katachi`. Models that 0.4.0 made have
the same bytes.

### Added
- **show** — `katachi_show` makes triangles of a mesh that are ready to draw, with plain arithmetic, and after a change only for the parts that aren't what they were. For 10,000 faces that takes 9 ms, or 14 the
  first time; writing them as a file takes 107 ([ADR 0030](docs/adr/0030-a-window-gets-numbers-of-its-own.md)).
- **pick** — `katachi_pick` tells which face, edge or vertex of what is shown a line of sight meets first, for marking what is under the mouse: about 10 µs for a face and less than 0.1 ms for an edge on
  10,000 faces. An edge counts when it is near enough on the screen and nothing hides it ([ADR 0027](docs/adr/0027-an-edge-is-picked-as-it-is-seen.md)).
- **choose** — `katachi_choose_none`, `katachi_choice_add` and `katachi_choice_take`, for faces and edges that somebody clicks on.
- **steps** — a model can be a list of steps in CYML or TOML, each one call of the library, with sliders and with formulas that abaco works out. It runs without a compiler and makes the bytes that a program with the
  same calls makes ([ADR 0028](docs/adr/0028-a-model-can-be-a-list-of-steps.md)). `katachi_steps_program` writes it as such a program, and `katachi_steps_file` runs one inside a program. They are in a third
  bundle, `dist/katachi-steps.cyr`, which has everything of the other two and needs abaco and the standard library's bayan and hashmap.
- **steps** — changes of a list can be taken back, by themselves or in muharrir's history ([ADR 0029](docs/adr/0029-a-change-holds-what-comes-in-its-place.md)).
- **steps** — `KatachiLive` follows a list with a mesh and runs only the steps from the first one that changed. A slider on a model of 10,000 faces takes 24 to 34 ms up to the triangles when the
  machine has little else to do, and 3 ms when it concerns the last part only.
- **the tool `katachi`** — `katachi new` begins a model, as a project or a list. `katachi check` looks for mistakes in any `.glb`. Lists of steps have the commands of a model (`params`, `check`, `build`, `table`),
  and `convert` and `program` write them in the other format and as a program ([ADR 0031](docs/adr/0031-the-tool-believes-nothing-in-a-file.md), [guide](docs/guides/using-the-tool.md)). A release has it for x86_64
  and aarch64 Linux and for Windows.
- **katachi-view** — it takes a list of steps as well, with `--set` for its sliders, and `--mark X,Y` marks the face at that place of the picture. It draws what `katachi_show` gives, without a file in between.
- **choose** — `katachi_choose_these` chooses faces or edges by their numbers, and refuses when the part has others by now.
- **read** — `katachi_part_called` finds the second leg as `leg:2`, and `katachi_material_find` a material by its name.
- `examples/mug.cyml`: a mug with five sliders, as a list of steps.
- [Writing a program around katachi](docs/guides/writing-a-frontend.md), a guide for the other side of the library.

### Changed
- There are five new errors, from `KATACHI_ERR_STEP` to `KATACHI_ERR_READ`, for steps and their files.
- Choosing is faster, and chooses the same: on a ball of 10,000 faces `katachi_keep_looking` takes 2 ms instead of 18, `katachi_keep_bent` 10 instead of 166, `katachi_sharpen` 18 instead of 71, and
  `katachi_links` 2 instead of 5.
- The mesh keeps the path of a picture that couldn't be used, so the text given to `katachi_map_file` doesn't have to stay.

## [0.4.0] - 2026-12-30

Solids: shapes that are joined, cut and blended before there are any faces. Models that 0.3.0 made have the same bytes.

### Added
- **solids** — shapes that are joined, cut and blended before there is a mesh: balls, boxes, rods, rings, cylinders, cones, and outlines with a depth or turned around Y. `katachi_solid_join`, `_cut` and
  `_common` take two and the width of a blend, `_grow` and `_hollow` one. Everything can still be moved after it was combined, and `katachi_solid_distance` tells how far any place is from it
  ([ADR 0024](docs/adr/0024-a-solid-knows-which-surface-decides.md)). They are in a bundle of their own, `dist/katachi-solid.cyr`, which a project lists instead of `dist/katachi.cyr`.
- **solids** — `katachi_solid_mesh` makes a part of one, in cells of a given size. Only the cells near the surface are looked at, and every edge has exactly two faces, whatever the solid is
  ([ADR 0025](docs/adr/0025-a-solid-becomes-a-closed-mesh.md)).
- **solids** — edges, corners and tips are kept: vertices lie on them to the last digits, also on the rims of bores, and the light breaks there
  ([ADR 0026](docs/adr/0026-edges-are-where-two-sheets-meet.md)).
- `examples/bracket.cyr`: a bracket for a shaft, whose plate, foot and boss flow into each other, with a bore of bare metal and holes for screws.
- A fuzzer for solids: random ones in random cells, all of them closed.

### Changed
- There is a new error, `KATACHI_ERR_SOLID`, for a solid that isn't there or is part of another one already.
- CI has a machine for each part of the gate, and the platforms are real ones: aarch64 Linux, and Windows, where programs run that were built on Linux. A release no longer repeats a CI run that has passed on
  the same commit.
- `scripts/gates.sh` runs as many suites at a time as there are processors: those of x86_64 take 11 s instead of 40. `pe` has two halves, `pe-build` and `pe-run`, for a Windows without cyrius.

### Fixed
- The gate compares `lib/` with `cyrius.lock` before anything fills it again. An edited file in it was replaced first, and so never seen.

## [0.3.0] - 2026-12-30

For games: a model gets its places in a texture, levels of detail, and light that is worked out once. Models that 0.2.0 made have the same bytes, but for round corners between edges of very
different sharpness.

### Added
- **unwrap** — `katachi_unwrap` cuts a part along seams and lays it flat in its texture. The model says how many times as long or as short a length may get, and where the seams don't suffice for that, more
  are cut. Boxes, cylinders and cones come out exactly, and nothing is sheared, folded or on top of itself ([ADR 0019](docs/adr/0019-seams-are-cut-until-it-lies-flat.md)).
- **unwrap** — `katachi_uv_scale` tells how many metres of a face one width of the texture covers, however it got its place there.
- **choose** — `katachi_choose_bent` chooses the edges where the surface bends by so many degrees or more, outward or inward: for seams, and for edges to take off.
- **pack** — `katachi_pack` puts all pieces of a material, or of the whole model, side by side into one texture: at one scale, with a gap in texels that is kept, and into the holes of other pieces
  ([ADR 0020](docs/adr/0020-one-picture-for-each-material.md)).
- **reduce** — `katachi_reduce` takes triangles away, down to a number or as far as an error in metres allows. Sharp edges, seams, the borders of materials and the places in the texture stay, so that all
  levels of detail share one picture ([ADR 0021](docs/adr/0021-a-reduction-takes-vertices-away.md)).
- **bake** — light is worked out once and kept at the corners: `katachi_light_sky` by how much of the sky each one sees, and `katachi_light_sun` with shadows. The file has it as `COLOR_0`
  ([ADR 0022](docs/adr/0022-light-is-kept-at-the-corners.md)). `katachi_face_light` reads it, and the radio has it with `--set lit=1`.
- **check** — two more mistakes have a name: `self_overlap`, for a face that passes through another one of its part, lies on it or is inside of the body, and `thin_part`, for a wall thinner than
  `katachi_thinnest` allows. `katachi_apart` says that nothing may be in a part or pass through it ([ADR 0023](docs/adr/0023-no-place-is-inside-twice.md)).
- **read** — `katachi_triangles` tells how many triangles a part or the model has.
- `examples/nets.cyr`: six shapes with their skins in front of them, or packed on one board.
- `examples/urn.cyr`: a painted urn in three levels of detail, and `examples/urn_paint.cyr`, which paints its picture texel by texel from where each lies on the urn.

### Changed
- There is a new error, `KATACHI_ERR_ROOM`, for a texture with too few texels for its pieces.
- The fuzzer lays its models flat, packs, reduces and lights them, and measures every promise.
- A corner of the mesh has a new field, `lit`, and a part has two, `apart` and `thinnest`. Programs that read a mesh with the public functions don't see them.
- `check` looks into every part for faces that pass through others, so a model may have problems now that it didn't have. A body that stands in another one belongs into a part of its own.

### Fixed
- **bevel** — the corner where three round edges meet passed through itself when an edge was sharp: under about 30 degrees with three steps, and under 50 with five. Such a corner is another shape now. Corners of boxes
  and all others that are nearly a piece of a ball stay what they were, to the last byte.

### Performance
- On a Ryzen 7 5800H with a load of 5, with lengths a fifth off at most: a box with round edges is laid flat in 21 ms, a ball of 1,024 faces in 37 ms, and one of 16,384 in 1.15 s.
- 128 loose pieces are packed in 0.25 s, and 1,024 in 1.1 s.
- A ball of 1,984 triangles is reduced to a tenth in 53 ms, and one of 32,512 in 0.9 s.
- On a quiet machine: light from the sky on the corners of a ball of 1,024 faces, with 64 rays each, in 78 ms. A check of it takes 37 ms instead of 19, and one of 16,384 faces 0.7 s instead of 0.34.

## [0.2.0] - 2026-12-29

Models are edited: nothing here changes what 0.1.2 made, but for one repair of the writer.

### Added
- **edit** — chosen faces are pushed out or in, and inset: `katachi_extrude_chosen` and `katachi_inset_chosen`. Faces that meet go as a coat, as a block, or each by itself, and an inset has one rim
  around all of them or one in each. The choice still names the pushed faces, and the new ones come back as a second choice. No other face or vertex gets another number
  ([ADR 0015](docs/adr/0015-edits-keep-the-numbers.md)).
- **cut** — a part is cut along a plane with `katachi_cut`: it is only divided there, or what lies beyond goes away, and a lid closes it if you like. Faces that turn inward and sections with holes are
  no matter ([ADR 0016](docs/adr/0016-cuts-and-bridges.md)).
- **bridge** — `katachi_bridge` joins two openings of a part with walls: a tunnel, or a bar between two bodies. An opening is given by its edges, or by the faces that close it.
- **bevel** — chosen edges are taken off with `katachi_bevel_chosen`: a flat chamfer, or a round edge of up to 64 steps. Three of them meet in a rounded corner and two in a mitre. A round edge begins
  with the light of the face beside it, which stays flat ([ADR 0017](docs/adr/0017-round-edges-leave-flat-faces-flat.md)).
- **subdivide** — `katachi_subdivide` makes a coarse part finer and rounder, after Catmull and Clark. Edges that are marked as sharp stay edges
  ([ADR 0018](docs/adr/0018-sharp-marks-hold-a-subdivision.md)).
- **choose** — `katachi_soften_chosen` takes the marks for sharp edges away.
- `examples/edits.cyr`: a crate, a gear, an acorn and a post, each made from one simple shape by these calls.
- `examples/radio.cyr`: a portable radio with round edges, made only with these calls.

### Changed
- There is a new error, `KATACHI_ERR_FOLD`, for an edit that goes too far or can't be done evenly.
- The fuzzer edits its models with every one of these calls: an edit may open nothing, leave nothing that can't be written, and change nothing when it is refused.
- A corner of the mesh has a new field, `quiet`. Programs that read a mesh with the public functions don't see it.

### Fixed
- **fill** — a face with corners almost on a line could be refused as crossing itself when the file was written, because one of its triangles had no area left. Such triangles are avoided now.

### Performance
- Edits, on a Ryzen 7 5800H with a load of 30: all faces of a ball of 1,024 pushed out each by itself in 34 ms, inset in 46 ms, and its upper third as a coat in 13 ms. For 65,536 faces 2.5 s, 2.7 s
  and 0.75 s. One face alone is inset in 2 to 5 ms and 0.1 s.

## [0.1.2] - 2026-12-29

### Added
- **choose** — faces and edges are chosen by where they look or run, by how the surface bends, and by place, instead of by numbers that change with the parameters:
  `katachi_choose_faces`, `katachi_choose_edges`, `katachi_choose_border`, and the conditions `katachi_keep_…`. What is chosen can be painted or sharpened
  ([ADR 0014](docs/adr/0014-faces-are-chosen-by-what-they-are-like.md)).
- **read** — a public way to read a mesh: its parts, vertices, faces and corners, which face lies across an edge (`katachi_links`, `katachi_across`), and by how much the surface bends there.
- **move** — `katachi_vertex_to` puts one vertex somewhere else and leaves everything else about it as it was.
- The stool has a cushion of cloth, which [hada](https://github.com/MacCracken/hada) computed as well. `--set cushion=0` gives the stool without it, with the bytes it had.

### Changed
- `examples/stool.cyr` needs three more pictures, those of the cloth, and its file has other bytes.
- There is a new error, `KATACHI_ERR_CHOICE`.
- The gate fails in CI when something it needs is missing. It only said so in its log before. It also fails when `cyrius lint` could not read a file.
- `examples/cart.cyr` finds the bed of its tub by where it looks. The file and the table have the bytes they had.

## [0.1.1] - 2026-12-28

### Added
- **glb** — vertices may carry numbers of another program into the file, such as which bones move them: `katachi_glb_with` and `KatachiExtra`. katachi brings them to
  the right vertices, writes them under their name, and doesn't know what they mean ([ADR 0013](docs/adr/0013-vertices-carry-numbers.md)). A file without them has
  the bytes it had.
- **image** — a material takes pictures, PNG or JPEG, for its color, its bumps, and its occlusion, roughness and metalness: `katachi_map` and
  `katachi_map_file`. The `.glb` holds them as they are. `--images` says from where a model's files are looked for
  ([ADR 0012](docs/adr/0012-pictures-are-given.md)).
- **tangent** — a material with a normal map gets tangents in the file, so that every program shows the bumps the right way.
- The stool is made of oak that [hada](https://github.com/MacCracken/hada) computed.
- `check` finds faces without a place in the texture when their material has a picture.

### Changed
- `examples/stool.cyr` needs its pictures: outside of this folder it takes `--images`. Its file has other bytes.
- `KatachiSummary` has a new field, `images`.
- There is a new error, `KATACHI_ERR_EXTRA`.
- The gate fails on a line that is too long or a function without a comment in any source file, tests included.
- The [roadmap](docs/development/roadmap.md) has work phases for every release up to 1.0.0.

### Fixed
- **katachi-view** — a texture that goes on beyond its edge repeats, as glTF says; the edge was stretched instead. `wrapS` of a sampler is followed.
- **katachi-view** — a picture for roughness and metalness counts with its average. It was ignored, so such a material could look like a mirror or like chalk.
- The fuzzer took memory that soorat sets aside for itself for a leak, with some random seeds. It also keeps clear of a read beyond the end in soorat 2.1.0's loader.
- `cyrius audit` passes: 66 functions have comments, and 14 lines are shorter.

## [0.1.0] - 2026-12-27

### Added
- **mesh** — named parts of vertices and faces with any number of corners, made by hand or from shapes. The first error stays in the mesh, and
  an operation that fails changes nothing ([ADR 0009](docs/adr/0009-errors-stay-in-the-mesh.md)).
- **shapes** — box, plane, cylinder, cone, ball and torus. Rings are symmetrical to the last bit.
- **move** — move, turn and scale a part or all of them. Quarter turns are exact, and a mirrored part still faces outward.
- **normals** — smooth across a surface, broken at sharp edges, weighted by angle. `katachi_sharpen` finds sharp edges by angle.
- **path**, **solid** — outlines with curves and holes, and the closed solids made from them: extrude, loft, sweep and lathe. Outlines that cross
  or touch themselves are refused, by exact decisions. A sweep keeps its width around a bend and never twists.
- **copy** — a part again: copied, mirrored, in a row, or evenly around an axis.
- **uv** — places in a texture: projected along an axis, laid on from every side, or fitted to a rectangle.
- **check** — nine kinds of mistakes by name, part, face and place, as text or JSON: holes, flipped faces, edges of more than two faces, flat faces,
  missing and overlapping places in a texture, too many triangles, and what can't be made or written.
- **table** — a Cyrius source file with the triangles as integers, for games without a loader or a depth buffer, in an order that is right for a range
  of viewers ([ADR 0011](docs/adr/0011-rows-for-a-range-of-viewers.md)).
- **fill** — large faces get the shorter diagonal of each two triangles, so round lids are no longer cut into slivers.
- **material** — color, metal and roughness, with colors given as 0xRRGGBB, and two-sided surfaces.
- **glb** — glTF 2.0 binary files, the same bytes on x86_64, aarch64 and Windows.
- **params**, **run** — named parameters with ranges, and the commands `params`, `check`, `build` and `table` for every model.
- **katachi-view** — a picture from any `.glb`: a sheet of six views with floor, shadow and the file's materials, or one view. The inside of a
  surface is magenta and open edges are red. `--wire` shows the triangles, `--normals` the normals.
- Four examples: a stool with parameters, every basic shape, what outlines become, and the cart of cyrius-mine-cart.
- `scripts/gates.sh`: suites and sample models on three targets, Khronos's validator, pictures of broken and whole models, and
  two fuzzers.
- The repository, from `cyrius init`, on cyrius 6.7.24.
- The [plan](docs/development/plan.md), eleven [decisions](docs/adr/README.md) and three [notes](docs/architecture/README.md) on what the
  code has to respect.
- `scripts/probes`: the programs that answered the four questions of M0. They are no part of the library.
