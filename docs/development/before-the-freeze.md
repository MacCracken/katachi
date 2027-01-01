# Before the freeze

> What came up while katachi was used, and what was decided before its calls were frozen with 0.9.0 ([roadmap](roadmap.md#090--freeze-)). **The maintainer took all of it as recommended, 2026-12-31**, and it is done. [ADR 0042](../adr/0042-what-is-frozen.md) says what the freeze
> means, and [a guide](../guides/moving-to-0.9.md) how a project moves.

## What was tried

**kiran 2.0.0.** Every model that the gate makes as a `.glb`, 20 from programs and 10 from lists of steps.

| How | Result |
|---|---|
| A level for each, which names the file once at an entity and once in a prefab: `kiran check` and `kiran-show --picture` | 30 of 30 are valid and seen, both times |
| Each alone in `kiran-show`, beside the picture of `katachi-view` | the same things in the same places. Four were compared at full size: glass, holes, glow, a glow from a picture, and baked light are all there |
| A small program on kiran's released bundles that loads each and measures it | the same triangles and sizes as katachi says, 30 of 30 |
| Larger and larger balls | 6.5 million triangles are read, 8.2 million are refused: "it takes too much memory". katachi writes up to some 11 million |

**The projects that use katachi.** Their sources were read, and copies of ayatsuri and tawami moved to katachi 0.8.0. After the decisions below fresh copies were moved to 0.9.0, with the same results.

| Project | Uses | Moved to 0.8.0 |
|---|---|---|
| ayatsuri 0.5.0 | 0.1.2: reads the mesh, moves vertices, carries numbers into the file, and has commands of its own around `katachi_main` | `scripts/rename.sh` does all but one function of its cart, which lays textures on faces by their numbers. 10 suites pass, and the table for mine-cart is the same, byte for byte |
| tawami 0.6.0 | 0.1.0: makes parts, reads and moves them, partly through katachi's own functions | the script does all of it. 3 suites pass |
| hada 0.5.1 | hands over pictures as bytes, `katachi_map` | nothing to do |
| cyrius-mine-cart 0.4.0 | a written table, made with ayatsuri's cart | nothing to do |

## Repaired

None of these needs a decision. Each has a test or a gate.

- **A part with a pivot was in the wrong place once the model had bones.** glTF takes no notice of where the node of such a mesh is (["Skinned Mesh Primitives"](https://registry.khronos.org/glTF/specs/2.0/glTF-2.0.html)). Nobody had run into it yet: pivots came with 0.7.0, and ayatsuri has 0.1.2.
- **In 21 functions an argument was called something else than in the step**, though [all calls](../reference.md) promises the same names. Only the page changes.
- **Three descriptions** on that page promised more than the call does.

## What was decided

### 1. Five names and one order

Each of these says the wrong thing, or breaks a rule of [ADR 0032](../adr/0032-a-call-says-what-it-is-about.md). `scripts/rename.sh` does all of them, and the guide says what it can't. **Decided: all six.**

| | Until now | Then | Why | Who has to change |
|---|---|---|---|---|
| a | `katachi_place(m, lamp, KATACHI_TOP, table, 0.0)` | `katachi_place(m, lamp, table, KATACHI_TOP, 0.0)` | `katachi_center`, `katachi_join` and `katachi_instead` name the other part second. Lists stay as they are | nobody outside. An old call would still compile and be wrong, so the script turns it around |
| b | `katachi_solid_init(&s)`, `_drop`, `_error` | `katachi_solids_init(&s)`, `_drop`, `_error` | `solid_` is one solid, and these are about all of a `KatachiSolids`, as `steps_` and `params_` are | nobody outside |
| c | `katachi_set(p, "width=0.1")` | `katachi_param_set(p, "width=0.1")` | it doesn't say what it sets | ayatsuri, 1 line |
| d | `katachi_slider(&s, "width", …)` | `katachi_steps_slider(&s, "width", …)` | the same: it adds one to a list of steps | nobody outside |
| e | `KATACHI_SOLID` of a material | `KATACHI_OPAQUE` | it has nothing to do with solids. glTF says opaque | nobody outside |
| f | in lists: `keep_bent` with `from` and `to`, `seen_from` with `side = 8.4` | `low` and `high`, and `aside = 8.4` | the ends of a range are `low` and `high` everywhere else, and `side` is a word such as `"top"` in `place` | saved lists. There are none outside of this repository |

### 2. Two things that are missing

Both could have come later as well, but not before 1.1. **Decided: both now.**

- **A program says that its model can't be made**: `katachi_refuse(m, "the drawers don't fit: make it higher")`. Until now only katachi can. tawami calls `katachi_move(m, 0, …)` on purpose, so that the model isn't written without its cloth, and people read "there is
  no such part". A model whose parameters don't go together has the same need. The commands would say the text, and `check` names it `refused`. In a list it would be a step with `off`.
- **`katachi check model.glb --for kiran`** tells what kiran 2.0.0 refuses: more than 256 MB as a file, or for all that comes out of it, and more than 32 MB of JSON, which is some 45,000 parts. Its limit of 8,192 bones was added when it was written. The problem would be called `too_large`. Without the option nothing changes.
  Whether all models of a level fit into its 1 GB, or a picture is wider than a graphics card takes, can't be seen in one file; that would be in the guide.

### 3. What is promised

**Decided:**

| Frozen with 0.9.0 | Not promised |
|---|---|
| names of calls, their arguments, the order and the meaning of these, and what comes back | whatever begins with `_` |
| constants and their numbers | the bytes of a model from one version to the next. They have stayed so far, and the CHANGELOG says when not. On all targets they stay the same |
| records: their names, and the fields that a comment explains, in their order. `KatachiBuf` and `KatachiExtra` to the byte, as ayatsuri has copies of them. A `KatachiMesh` and a `KatachiParams` stay below 4,096 bytes, which is the room it gives them | fields that are called the library's own, and how large other records are |
| lists: steps, their keys, words, and what is meant when nothing is said | texts for people: errors, descriptions, help |
| the tool and the commands of a model: their words, options, exit codes, JSON, and the names of problems | how long something takes, and limits, which may grow |

New calls, steps, keys that may be left out, constants and fields at the end can come in 1.1 and later. A gate compares the code with [a list of all that is frozen](../frozen.txt), and names each line that is gone, has changed or is new.

### 4. Newer hisab and soorat

hisab 3.6.0 → 3.6.2, soorat 2.1.0 → 2.4.1, as kiran has them. Tried in a copy: all 3,314 checks pass and every model has the same bytes. The newer hisab is quicker where a third of a bevel's time goes. **Decided: both**, as a project made with `katachi new` gets hisab's version from here. cyrius stays at 6.7.24.
`katachi-view` was tried with them afterwards: its 20 approved pictures are the same.

## Looked at, and better left

- `katachi_number`, `katachi_whole` and `katachi_param` don't say `params` either. They stand in every model, and read well there.
- `katachi_triangles(m, part)` beside `katachi_part_faces(m, part)`: it is mostly asked for the whole model.
- `walls`, `rim` and `made` for what an edit has made: each says what it is.
- `katachi_copy`, `katachi_mirror` and others give back only the number of the first new part. The others follow it, which the guide says.

## For later

These only add something.

- Turning a part about its own pivot. `katachi_turn` goes about the origin of the model, also for a wheel with an axle.
- One face by its number in one call. Two carts have the same four lines for it: `katachi_choose_none`, `katachi_choice_add`, the texture, `katachi_choice_drop`.
- Copying a mesh into another one, which ayatsuri once wanted and then did without.

## For other projects

| Where | What |
|---|---|
| kiran | `kiran check` says "valid" when a model isn't there or is broken: it looks for scripts only, while its CHANGELOG says "the files that a level names" (K4 in the [plan](plan.md#5-requests-to-other-projects)) |
| kiran, soorat | the pieces of a model have no names, so a game can't turn the wheel of [the hand cart](../../examples/handcart.cyml) (K3) |
| ayatsuri | when its pin moves: the script, and `tile` in its cart as in [examples/cart.cyr](../../examples/cart.cyr) |
| tawami | when its pin moves: the functions that read katachi's records by their addresses can become `katachi_part_vertices`, `katachi_vertex_place`, `katachi_part_faces`, `katachi_face_corners`, `katachi_face_vertex` and `katachi_vertex_to`, and `_tawami_paint_last` a `katachi_choose_these` with `katachi_paint_chosen` |
| cyrius-mine-cart | its README says to write the table from katachi's `examples/cart.cyr`, which has 68 triangles and two poses. The one in use has 128 and five, and comes from ayatsuri's cart |
