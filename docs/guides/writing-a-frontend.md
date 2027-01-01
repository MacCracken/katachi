# Writing a program around katachi

A model is a program ([writing a model](writing-a-model.md)). This is about the other side: a window, or another tool, that shows models and changes them. katachi has no window and doesn't draw, but
it has what such a program asks for.

## What to draw

`katachi_show` makes triangles of a mesh, ready for the GPU. After each change it is called again, and works out only the parts that aren't what they were.

```cyrius
var w: KatachiShow;
katachi_show_init(&w);                                        # once

katachi_show(&m, &w);                                         # after each change
for (var i = 1; i <= katachi_show_parts(&w); i = i + 1) {
    var q: *KatachiShowPart = katachi_show_part(&w, i);
    if (q.stamp == mine[i]) { continue; }                     # the GPU has it already
    # The vertices are the q.vertices.len bytes at q.vertices.ptr, KATACHI_SHOW_VERTEX (48) for each,
    # and the indices the q.indices.len bytes at q.indices.ptr, a u32 each and three for a triangle.
    # How many there are is katachi_show_vertices(q) and katachi_show_indices(q).
    mine[i] = q.stamp;
}
```

A vertex is a position, a normal, a place in the texture and a color, 3, 3, 2 and 4 f32: what soorat calls `SrVertex3D`. The color is the light that was worked out at the corner, or white.
`katachi_show_run(q, k)` tells which stretch of the indices has which material, and `katachi_show_face(&w, part, face)` where the triangles of one face are, for drawing what is marked. `katachi_show_low(&w)` and
`katachi_show_high(&w)` are the box around everything, for the camera. What a material looks like is in `katachi_material_at(&m, id)`: its color in linear values, `metal`,
`rough`, `two_sided`, and the numbers of its pictures, whose bytes `katachi_image_at(&m, number)` has. A mesh with mistakes is shown as well as it can be: a window is where they are looked for.

## What is under the mouse

What is shown can be asked what a line of sight meets.

```cyrius
var s: KatachiSight;
var hit: KatachiHit;
katachi_sight(&s, &eye, &way, 0.0, 0.004);                    # eye and way: 3 f64 each
if (katachi_pick(&w, &s, KATACHI_FACE, &hit) == 1) {
    # hit.part and hit.face are under the mouse, hit.far metres away, at hit.u and hit.v on the texture
}
```

| | |
|---|---|
| `KATACHI_FACE` | the first face that the line goes through. `hit.behind` is 1 when it is seen from its back |
| `KATACHI_EDGE` | the edge nearest to the line, by the face and the corner where it starts |
| `KATACHI_VERTEX` | the vertex nearest to the line: `hit.vertex` in `hit.part` |

An edge has no width, so the last two numbers of a sight say what is near enough: how many metres beside the line at the eye, and how many more for each metre from there. In a view with perspective
the first is 0, and the second is the size of a pixel at 1 metre times as many pixels as you want. For a picture `high` pixels high, seen at an angle of view `a` from top to bottom, one pixel is
`2 · tan(a / 2) / high`. In a parallel view the second is 0. Both leave out what is hidden behind a face
([ADR 0027](../adr/0027-an-edge-is-picked-as-it-is-seen.md)).

A click marks something. What is marked is a choice, and every edit takes one:

```cyrius
var marked: KatachiChoice;
katachi_choose_none(&m, hit.part, KATACHI_FACE, &marked);     # or KATACHI_EDGE, KATACHI_VERTEX
katachi_choice_add(&m, &marked, hit.face, hit.corner);
katachi_extrude_chosen(&m, &marked, KATACHI_COAT, 0.02, 0);
```

`katachi_choice_take` takes one out again. A double click on an edge can take all that belong to it: `katachi_choose_row` or `katachi_choose_ring`. `katachi_choice_grow` and `katachi_choice_shrink` are for a key each. When the window goes from faces to edges or vertices, `katachi_choose_from(&m, &marked, KATACHI_VERTEX, &others)` takes along what is marked.

While the mouse drags what is marked, `katachi_move_chosen` moves it. It never refuses a place because of what the model looks like there, so the picture keeps up, and `katachi_check` tells afterwards whether something
is wrong.

## A model as a list of steps

What somebody makes with a mouse is a list. Each step is a call of the library, by its name and the names of what it takes ([writing a model](writing-a-model.md) has them all). This is
[examples/mug.cyml](../../examples/mug.cyml), cut short:

```toml
name = "mug"

[[entries]]
slider = "width"
value = 0.084
low = 0.06
high = 0.12
help = "how wide the mug is, in metres"

[[entries]]
do = "cylinder"
name = "cup"
radius = "width / 2"
height = 0.095
segments = 48
---
The cup is a cylinder that stands on the ground.

[[entries]]
do = "choose_faces"
part = "cup"
name = "top"

[[entries]]
do = "keep_looking"
choice = "top"
y = 1
degrees = 1

[[entries]]
do = "inset_chosen"
choice = "top"
how = "coat"
width = 0.004
```

The same can be TOML: `[[sliders]]` with a `name` each, then `[[steps]]`, and `note` for the text below a step.

- **Numbers** are numbers, or formulas in quotes with the names of sliders: `"width / 2 - 0.01"`, `"sin(pi / 5) * r"`, `"n > 4"`. [abaco](https://github.com/MacCracken/abaco) works them out.
- **Names** stand for what a step has made: parts, materials, choices, outlines (`do = "path"`) and solids. Each can be had once. `leg:2` is the second part called leg, for copies, and `all` is every part.
- **Words** are the ends of the library's constants: `"coat"`, `"y"`, `"close"`.
- **What a function gives back** is named by `name`. That is needed for solids, and may be left out for copies.
- **A list can refuse**: `do = "refuse"`, with `why` for people and an `off` for when all is well.
- **`off`** leaves a step out: `off = true`, or a formula such as `off = "handle == 0"`.
- **A click** is `do = "choose_these"`: the numbers of the faces in `these`, and in `of` how many faces the part had. When a slider gives it others, the step is refused instead of doing something to the
  wrong face. What a face is like (`keep_looking` and the others) holds for all sliders.

```cyrius
var s: KatachiSteps;
katachi_steps_init(&s);
if (katachi_steps_load(&s, "mug.cyml") != KATACHI_ERR_NONE) { ... katachi_steps_explain(&s, &out) ... }
katachi_steps_run(&s, &m, 0);
```

An explanation reads like `step 6, bevel_chosen, width: the formula can't be worked out: widht (there is no slider with this name)`.

| | |
|---|---|
| `katachi_step_init(&a, "box")`, `katachi_step_set(&a, "width", "w / 2")` | a new step, and its arguments as texts |
| `katachi_steps_step(&s, i)`, `katachi_step_get(a, "width")` | reads one |
| `katachi_steps_sliders(&s)` | the sliders, as a model's parameters: `katachi_param_set(…, "width=0.1")` |
| `katachi_params_count(p)`, `katachi_param_at(p, i)` | each of them: name, range, help, and where it stands |
| `katachi_steps_save(&s, "mug.toml")`, `katachi_steps_write` | as a file, or as bytes |
| `katachi_calls()`, `katachi_call_name(i)`, `katachi_call_arg(i, k, &arg)` | every call there is, and what each argument is: enough to build a panel for any step |

**From a list to a program** and back into one: `katachi_steps_program(&s, &out)` writes it as a Cyrius program that makes the same bytes, with the sliders as parameters. And a program takes a list in with
one line, on top of what it has made, with its own parameters in reach of the formulas:

```cyrius
katachi_steps_file(m, p, "details.cyml");
```

## Taking changes back

Every change of a list is made first, and then applied. The change then holds what was there before:

```cyrius
var c: KatachiChange;
if (katachi_change_set(&c, &s, 3, "width", "0.006") == KATACHI_ERR_NONE) {
    katachi_change_apply(&c, &s);
}
```

| | |
|---|---|
| `katachi_change_insert(&c, &s, at, &a)`, `katachi_change_remove(&c, &s, at, n)` | puts a step in, takes some out |
| `katachi_change_set(&c, &s, at, key, text)`, `katachi_change_move(&c, &s, from, to)` | changes one, or puts it somewhere else |
| `katachi_change_slider(&c, &s, name, value)`, `_slider_add`, `_slider_remove` | the same for sliders |
| `katachi_change_apply(&c, &s)`, `katachi_change_reverse(&c, &s)` | there and back |
| `katachi_change_about(&c)` | "set width of bevel_chosen", for a menu |

[muharrir](https://github.com/MacCracken/muharrir) keeps them in a history. Its table of functions takes katachi's as they are:

```cyrius
var ops: MuharrirCommandOps;
ops.apply = &katachi_change_apply;
ops.reverse = &katachi_change_reverse;
ops.describe = &katachi_change_about;
ops.drop = &katachi_change_free;

var command: MuharrirCommand;
command.data = katachi_change_keep(&c);                       # on the heap; 0 when there is no memory
command.ops = &ops;
muharrir_command_history_execute(&history, &command, &s);
```

## A list that is followed

While a slider moves, only the steps that depend on it should run. `KatachiLive` sees to that:

```cyrius
var l: KatachiLive;
katachi_live_init(&l, &s);                                    # once

katachi_param_set(katachi_steps_sliders(&s), "width=0.1");          # or a change that was applied, or both
if (katachi_live_update(&l) != KATACHI_ERR_NONE) { ... katachi_steps_explain(&s, &out) ... }
katachi_show(katachi_live_mesh(&l), &w);
```

When a step fails, the mesh is what the steps before it have made, so there is something to see while somebody mends it. While the mouse holds a slider, set it directly as above; when it lets go, put it back to
where it was and apply one change with `katachi_change_slider`, so that the whole way is one step back.

On a Ryzen 7 5800H and a ball of 10,000 faces whose upper part is pushed up, a slider takes 24 to 34 ms from its number to the triangles, and 3 ms when it only concerns the last part. The mug takes 11 ms.
A busy machine may need twice as long.

## An example

[view/list.cyr](../../view/list.cyr) is all of this in 200 lines: `katachi-view` reads a list, follows it, gives what is shown to the GPU, and marks what is under a pixel. It has no window, and does what a window has to
do between two frames ([looking at a model](looking-at-a-model.md#options)). `kv_sight` in [view/camera.cyr](../../view/camera.cyr) makes the line of sight from a place in the picture.

## What a project needs

`dist/katachi-steps.cyr` has everything: the library, solids and lists. A project lists it instead of the others, with hisab, abaco 2.11.0, and the standard library's `bayan` and `hashmap`. With
cyrius 6.7.20 to 6.7.24 such a program has to be built with `CYRIUS_DCE=0`: their dead-code elimination refuses one that works out formulas.
