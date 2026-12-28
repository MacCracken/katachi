# Writing a model

A model is a Cyrius program with two functions. `declare` names its parameters, and `build` makes its parts. `katachi_main` does the rest.
[examples/stool.cyr](../../examples/stool.cyr) is a complete one.

```sh
cyrius build examples/stool.cyr build/stool
build/stool params
build/stool build stool.glb --set legs=4 --set height=0.6
```

## Space

Units are metres, Y is up, and the front looks along +Z. A shape is made around the origin: make it, turn it, then move it into place.

## Shapes

Each makes a new part and returns its number, from 1.

| Call | Makes |
|---|---|
| `katachi_box(m, name, width, height, depth)` | a box |
| `katachi_plane(m, name, width, depth)` | a flat rectangle that looks up, without an underside |
| `katachi_cylinder(m, name, radius, height, segments)` | a cylinder |
| `katachi_cone(m, name, bottom, top, height, segments)` | a cone from one radius to another; one of them may be 0 |
| `katachi_sphere(m, name, radius, segments, rings)` | a ball |
| `katachi_torus(m, name, radius, tube, segments, sides)` | a ring lying flat |

Round shapes are made of flat faces, and `segments` counts them around the Y axis: 12 for a chair leg, 48 for something large in view.

## Placing and painting

The part is a number, or `KATACHI_ALL`.

| Call | Does |
|---|---|
| `katachi_move(m, part, x, y, z)` | moves it |
| `katachi_turn(m, part, axis, degrees)` | turns it about `KATACHI_X`, `KATACHI_Y` or `KATACHI_Z` through the origin |
| `katachi_scale(m, part, x, y, z)` | scales it from the origin; a negative number mirrors it |
| `katachi_material(m, name, 0xRRGGBB, metal, rough)` | makes a material: metal 0 or 1, rough from 0 (mirror) to 1 (chalk) |
| `katachi_paint(m, part, material)` | gives the part that material |

## A shape of your own

```cyrius
var roof = katachi_part(m, "roof");
var a = katachi_vertex(m, -1.0, 0.0, 1.0);
var b = katachi_vertex(m, 1.0, 0.0, 1.0);
var c = katachi_vertex(m, 0.0, 1.0, 0.0);
var ids: i64[3];
ids[0] = a;
ids[1] = b;
ids[2] = c;
katachi_face(m, &ids, 3);            # counter-clockwise, seen from outside
katachi_sharpen(m, roof, 30.0);      # edges of more than 30 degrees break the light
```

A face may have more than three corners and an outline that turns inward, but no holes and no crossing lines. It should be flat.
`katachi_uv(m, corner, u, v)` places a corner of the last face in a texture.

## Parameters

`katachi_number` declares a number and `katachi_whole` a whole one: name, default, smallest, largest, and a line of help. Read them with
`katachi_param` and `katachi_param_whole`. A value outside the range never reaches the model.

## Looking at it

`build/katachi-view stool.glb stool.png` draws it from six sides ([looking at a model](looking-at-a-model.md)).

## When something is wrong

No call needs checking. The first error stays in the mesh, everything after it does nothing, and `build` says what it was and writes no file:

```text
stool: a face has no area, in part 'seat', face 3
```

## The same file everywhere

A model gives the same bytes on every target if its own arithmetic does. `+`, `-`, `*`, `/` and `f64_sqrt` are safe. For the rest use the
functions that end in `_cr`, such as `ganita_f64_sin_cr` ([why](../architecture/001-plain-math-differs-between-targets.md)).

## From another project

katachi is not released yet. A project will then list hisab 3.6.0 and katachi in its `cyrius.cyml` and include `dist/katachi.cyr`.
