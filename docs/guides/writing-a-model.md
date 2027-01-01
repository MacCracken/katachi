# Writing a model

A model is a Cyrius program with two functions. (It can also be [a list of the same calls](writing-a-frontend.md#a-model-as-a-list-of-steps), without a compiler.) `declare` names its parameters, and `build` makes its parts. `katachi_main` does the rest.
[examples/stool.cyr](../../examples/stool.cyr) is a complete one, and
[examples/solids.cyr](../../examples/solids.cyr) shows what outlines become, and [examples/edits.cyr](../../examples/edits.cyr) what edits make.
[examples/radio.cyr](../../examples/radio.cyr) uses all of them for one thing.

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

## Solids from outlines

An outline is drawn in X and Y, as seen from the front, either way around. It closes by itself.

```cyrius
var o: KatachiPath;
katachi_path_init(&o);
katachi_path_rectangle(&o, 0.0, 0.0, 1.0, 0.6);
katachi_path_hole(&o);                                # what follows is a hole
katachi_path_circle(&o, 0.2, 0.0, 0.15, 24);
var plate = katachi_extrude(m, "plate", &o, 0.05);
katachi_path_drop(&o);
```

| Drawing | Does |
|---|---|
| `katachi_path_to(&o, x, y)` | a straight line to there, or the first point. The point is a corner |
| `katachi_path_curve(&o, ax, ay, bx, by, x, y, steps)` | a cubic Bézier curve to (x, y), which leaves towards a and arrives from b |
| `katachi_path_smooth(&o)` | the light flows over the last point, where a curve meets a line without a corner |
| `katachi_path_rectangle(&o, x, y, width, height)`, `katachi_path_circle(&o, x, y, radius, segments)` | around (x, y) |
| `katachi_path_hole(&o)` | ends the loop; the points that follow are a hole in it |
| `katachi_path_to3(&w, x, y, z)`, `katachi_path_curve3(…)` | the same in space, for the way of a sweep |

| Solid | From |
|---|---|
| `katachi_extrude(m, name, &o, depth)` | the outline as a plate, half its depth before and half behind the X–Y plane |
| `katachi_loft(m, name, &outlines, &at, n)` | several outlines with the same number of points, each at its place on Z, from back to front |
| `katachi_sweep(m, name, &o, &way, closed)` | the outline moved along a way: a pipe, a rail. With `closed` 1 the way's end joins its start: a frame |
| `katachi_lathe(m, name, &o, segments)` | the outline turned about the Y axis. X is the distance from the axis |

All of them are closed. For a cup, draw the wall with its inside, not only its outer line. A way must not bend more tightly than the outline is wide.

## Solids that are joined and cut

Some things are easier as solids: a plate, a boss that flows into it, and holes through both. They are put together before there are any faces.

```cyrius
include "src/lib_solid.cyr"                                   # after src/lib.cyr

var s: KatachiSolids;
katachi_solids_init(&s);
var plate = katachi_solid_box(&s, 0.12, 0.02, 0.08);
var knob = katachi_solid_sphere(&s, 0.02);
katachi_solid_move(&s, knob, -0.02, 0.01, 0.0);
var both = katachi_solid_join(&s, plate, knob, 0.01);         # flowing into each other, from 1 cm before the edge on
var hole = katachi_solid_cylinder(&s, 0.01, 0.1);
katachi_solid_move(&s, hole, 0.04, 0.0, 0.0);
var bracket = katachi_solid_cut(&s, both, hole, 0.0);         # with a sharp edge
katachi_solid_mesh(m, "bracket", &s, bracket, 0.002);         # now it is a part, made in cells of 2 mm
katachi_solids_drop(&s);
```

![A bracket for a shaft, of painted metal with a bare bore and four holes](../images/bracket.png)

| Call | Makes |
|---|---|
| `katachi_solid_box`, `_sphere`, `_cylinder`, `_cone`, `_torus` | the shapes above, without a number of segments: they are round |
| `katachi_solid_capsule(&s, radius, length)` | a rod with half a ball at each end |
| `katachi_solid_extrude(&s, &o, depth)`, `katachi_solid_lathe(&s, &o)` | an outline with a depth, or turned around Y |
| `katachi_solid_join`, `_cut`, `_common` | one from two: both, the first without the second, or what is in both. The last number is how far before the edge a blend begins, 0 for none |
| `katachi_solid_grow(&s, a, by)` | everything nearer than that as well, so its edges become round; less than 0 shrinks it |
| `katachi_solid_hollow(&s, a, wall)` | only the outermost `wall` metres |
| `katachi_solid_move`, `_turn`, `_scale`, `_paint` | what they do for a part, also for what is part of something already |
| `katachi_solid_copy(&s, a)` | another one. A solid can be used once, so take a copy for each hole |

- **The size of the cells** decides how closely the mesh follows round shapes, and how fine a detail may be: it should be two cells thick. Edges and corners are exact in any case.
- **Every flat side has many triangles at first.** `katachi_reduce(m, part, 3000, 0.001)` takes away what isn't needed, and the edges stay.
- What cuts gives its material to the hole. When it has none, the hole has that of what was cut.
- `check` tells when a surface passes through itself. Then the cells are too large for something.
- `katachi_solid_distance(&s, a, x, y, z)` is how far a place is from the solid, and less than 0 inside.

A project that uses solids lists `dist/katachi-solid.cyr` instead of `dist/katachi.cyr`. It has everything of the other one.

## Choosing faces, edges and vertices

A face has a number in its part, but the number changes with the parameters: with one more side, the lid of a cylinder has another one. So choose by what the
face is like. A choice begins with all faces, or all edges, and every condition takes some away.

```cyrius
var lid: KatachiChoice;
katachi_choose_faces(m, box, &lid);
katachi_keep_looking(m, &lid, 0.0, 1.0, 0.0, 10.0);          # up, or off it by 10 degrees at most
katachi_paint_chosen(m, &lid, steel);

var rim: KatachiChoice;
katachi_choose_border(m, &lid, &rim);                        # the edges around those faces
katachi_sharpen_chosen(m, &rim);
katachi_choice_drop(&rim);
katachi_choice_drop(&lid);
```

| Begins with | |
|---|---|
| `katachi_choose_faces(m, part, &c)`, `katachi_choose_edges`, `katachi_choose_vertices` | all of them |
| `katachi_choose_bent(m, part, degrees, &c)` | the edges where the surface bends by so many degrees or more, outward or inward |
| `katachi_choose_border(m, &faces, &c)` | the edges that have one of these faces on one side only |
| `katachi_choose_none(m, part, what, &c)` | nothing. `what` is `KATACHI_FACE`, `KATACHI_EDGE` or `KATACHI_VERTEX`. `katachi_choice_add(m, &c, face, corner)` and `katachi_choice_take` put in and out what somebody clicked on |
| `katachi_choose_from(m, &other, what, &c)` | what belongs to another choice: the edges or vertices of its faces, or the faces and edges that are chosen all around |
| `katachi_choose_row(m, &edge, &c)` | the edges that go on from this one end to end: around a sleeve, along the rim of a lid, or around an opening |
| `katachi_choose_ring(m, &edge, &c)` | the edges across from it, face after face, like the rungs of a ladder |

| Keeps | |
|---|---|
| `katachi_keep_looking(m, &c, x, y, z, degrees)` | faces that look in this direction |
| `katachi_keep_running(m, &c, x, y, z, degrees)` | edges that run along it, either way |
| `katachi_keep_bent(m, &c, low, high)` | edges where the surface bends by this many degrees: 0 is flat, 90 the edge of a box, -90 an inner corner |
| `katachi_keep_open(m, &c)` | edges with a face on one side only |
| `katachi_keep_within(m, &c, &low, &high)` | faces, edges or vertices whose middle lies in this box |
| `katachi_keep_farthest(m, &c, x, y, z)` | those that lie farthest in this direction: the topmost for (0, 1, 0) |

`katachi_choice_with` adds another choice and `katachi_choice_without` takes one away. `katachi_choice_grow(m, &c, 1)` takes in what touches the chosen ones, and `katachi_choice_shrink` leaves the outermost out. With a large number the first
takes all that hangs together. What is chosen can be painted or sharpened, and `katachi_chosen(&c)`,
`katachi_chosen_face(&c, i)`, `katachi_chosen_corner(&c, i)` and `katachi_chosen_vertex(&c, i)` give it to you one by one.

It is no error when nothing is left. A choice of faces is good after a push or an inset, too; those that were added later are not in it. What gives faces, edges or vertices other numbers makes a choice too old, and
then it is refused with `KATACHI_ERR_CHOICE`: choose again. After every edit that is so for edges, after deleting, welding and cutting something away for all three
([which edits](../adr/0036-a-choice-knows-when-it-is-too-old.md)).

## Moving what is chosen

Chosen faces, edges or vertices can go somewhere else, and what hangs on them goes along:

```cyrius
katachi_move_chosen(m, &top, 0.0, -0.1, 0.0);                # the box is 10 cm lower
katachi_scale_chosen(m, &top, KATACHI_MIDDLE, 0.5, 1.0, 0.5);        # and gets narrower towards its top
```

| Call | Does |
|---|---|
| `katachi_move_chosen(m, &c, x, y, z)` | moves them by so many metres |
| `katachi_turn_chosen(m, &c, about, axis, degrees)` | turns them about an axis through their middle, `KATACHI_MIDDLE`, or through the origin, `KATACHI_ORIGIN` |
| `katachi_scale_chosen(m, &c, about, x, y, z)` | makes them so many times as large. 0 puts them into one plane |

Nothing is added and no number changes; that is the difference to pushing, which makes walls. These calls don't look at what comes of it: a corner that goes too far turns a face over or makes it flat, and `check` tells
([ADR 0033](../adr/0033-a-hand-is-believed.md)). A side with more than three corners is only flat as long as they lie in one plane, so move all four or three of them.

## Deleting faces, and closing openings

```cyrius
var rim: KatachiChoice;
var lid: KatachiChoice;
katachi_delete_chosen(m, &top, &rim);                        # an open box, and the edges around the opening
katachi_close_chosen(m, &rim, &lid);                         # closed again, with a new face
```

| Call | Does |
|---|---|
| `katachi_delete_chosen(m, &c, &rim)` | takes the chosen faces away, or all faces with a chosen edge or vertex |
| `katachi_close_chosen(m, &c, &lids)` | closes every opening that one of these edges belongs to. One edge of each is enough |

A lid has the material of a face beside it, and the whole texture. An opening inside of another one, as at the end of a pipe, becomes a hole in the lid. Faces behind a deleted one get smaller numbers, so choose again
afterwards. Deleting everything is `KATACHI_ERR_EMPTY`.

## Faces that leave their part

| Call | Does |
|---|---|
| `door = katachi_split_chosen(m, &c, "door")` | takes the chosen faces out of their part and makes one of their own, which it returns. The old part has an opening there |
| `label = katachi_copy_chosen(m, &c, "label")` | the same, and they stay in the old part as well |
| `katachi_flip_chosen(m, &c)` | turns them over: all faces of a box make a room that is seen from within |

The new part is painted as before, turns about the same place, and hangs on what the old one [hangs on](#parts-that-hang-on-others). `katachi_join` and `katachi_weld` put it back.

## Pushing and insetting faces

Chosen faces can be pushed out or in, and made smaller with a rim around them. Both give you the faces they made as a second choice, and the first one still names the faces that were pushed or made
smaller. So the next edit goes on from either:

```cyrius
var top: KatachiChoice;
var walls: KatachiChoice;
katachi_choose_faces(m, box, &top);
katachi_keep_looking(m, &top, 0.0, 1.0, 0.0, 1.0);
katachi_inset_chosen(m, &top, KATACHI_COAT, 0.05, 0);        # 5 cm smaller all around; 0: the rim isn't needed
katachi_extrude_chosen(m, &top, KATACHI_COAT, -0.02, &walls);        # and 2 cm deeper
katachi_paint_chosen(m, &walls, steel);
katachi_choice_drop(&walls);
katachi_choice_drop(&top);
```

| Call | Does |
|---|---|
| `katachi_extrude_chosen(m, &c, how, distance, &walls)` | pushes the faces out by `distance`, or in when it is below 0, and joins them to the rest with walls |
| `katachi_inset_chosen(m, &c, how, width, &rim)` | makes them smaller by `width` all around, with a rim in the rest. The surface keeps its shape |

`how` says what happens where chosen faces meet:

| | Pushed | Inset |
|---|---|---|
| `KATACHI_COAT` | they stay joined, and each goes straight out, like a coat of paint. Top and front of a box: it is higher and deeper | one rim around all of them |
| `KATACHI_BLOCK` | they stay joined and as they are, and slide out in the direction they look in on the whole, like a drawer | the same |
| `KATACHI_EACH` | each by itself, with gaps between them, like the teeth of a gear | a rim in each |

For a single face, or for faces that don't meet, all three are the same.

A wall has the material of its face, and its picture is folded over from there. With wood that has to fit on every side, call `katachi_uv_box` for the part again afterwards. After an inset the
picture is where it was. Edges are sharp where they bend by more than 30 degrees, and what was round stays round.

`KATACHI_ERR_FOLD` means that it can't be done, and nothing has changed:

- The inset is too wide for the face, or the push turns a face over.
- A wall would lie on its neighbour. The top of a box can't be pushed in along the sides, nor a step up along the wall beside it. Inset it first, push both sides of the corner out as a coat, or make the
  box lower with `katachi_move_chosen`.
- Two flat neighbours were pushed `KATACHI_EACH`, which would leave a gap of no width between them.
- The faces bend so that a coat can't have one thickness, or a rim one width. That happens on irregular surfaces. `KATACHI_BLOCK` still pushes them, and `KATACHI_EACH` insets them.

An open surface stays open: a plane that is pushed up is a box without an underside. Whether a wall runs into something further away is not checked.

## Taking edges off

Few real things have perfectly sharp edges. `katachi_bevel_chosen` takes chosen edges off, flat or round:

```cyrius
var edges: KatachiChoice;
katachi_choose_edges(m, box, &edges);
katachi_keep_bent(m, &edges, 60.0, 180.0);                   # the outer edges, not the flat ones
katachi_bevel_chosen(m, &edges, 0.01, 4, 0);                 # 1 cm, in four steps
katachi_choice_drop(&edges);
```

The width is how far the faces on both sides draw back. With one step you get a flat chamfer, with more a round edge: 2 or 3 steps are enough for small ones, 4 to 8 for those that are seen up close. The
light runs around a round edge, and the faces beside it stay flat. The last argument names the new faces.

Three chosen edges meet in a rounded corner, two in a mitre, and one can end where exactly three faces meet. So take all edges of a corner off in one call. `KATACHI_ERR_FOLD` means that an edge ends in
another way, that it is open, or that the faces have no room. Inset and push first, or bevel first, as it suits: both work, as long as the corners stay as simple as that.

## Cutting a part, and joining openings

`katachi_cut` cuts a part along a plane. The plane is square to a direction and stands so many metres from the origin along it: `0.0, 1.0, 0.0, 0.4` is level, at a height of 0.4.

```cyrius
var lid: KatachiChoice;
katachi_cut(m, jar, KATACHI_CUT_CLOSE, 0.0, 1.0, 0.0, 0.4, &lid);        # what is higher than 0.4 goes away
katachi_paint_chosen(m, &lid, steel);
katachi_choice_drop(&lid);
```

| | What lies beyond the plane | Names afterwards |
|---|---|---|
| `KATACHI_CUT_DIVIDE` | stays. There are only new edges where the plane went through | the edges in the plane |
| `KATACHI_CUT_OPEN` | goes away | the edges of the opening |
| `KATACHI_CUT_CLOSE` | goes away, and a lid closes the rest | the faces of the lid |

To keep the other side, turn both around: `0.0, -1.0, 0.0, -0.4`. A cut with a lid needs a closed part, or at least a section that closes. When nothing would be left, it is refused.

`katachi_divide_chosen` cuts along a ring of edges, and leaves everything else as it is. So a sleeve gets a line all around, which can be moved or scaled:

```cyrius
var ring: KatachiChoice;
var line: KatachiChoice;
katachi_choose_ring(m, &upright, &ring);                     # from one upright edge to all of them
katachi_divide_chosen(m, &ring, 1, &line);                   # one line half way up
katachi_scale_chosen(m, &line, KATACHI_MIDDLE, 1.2, 1.0, 1.2);           # a belly
```

With 3 instead of 1 there are three lines, evenly spaced. In a face that has two of the edges a line goes from the one to the other; one that has a single one gets a vertex there, so nothing opens. More than two in one face are refused:
cut rings that cross one after the other.

`katachi_bridge` joins two openings with walls. Each is a choice of the edges around it, or of the faces that close it, which go away. So this is a tunnel through a wall, with the two faces inset first
so that something is left around it:

```cyrius
katachi_inset_chosen(m, &front, KATACHI_COAT, 0.2, 0);
katachi_inset_chosen(m, &back, KATACHI_COAT, 0.2, 0);
katachi_bridge(m, &front, &back, 0);
```

Two faces that look at each other get a bar between them. The openings need the same number of edges, and a straight way from one into the other: two that look the same way can't be joined.

After a cut that takes something away, and after a bridge between faces, the faces behind those that are gone have other numbers. Choose again.

## Making a coarse shape round

`katachi_subdivide(m, part, levels)` makes a part finer and rounder, after Catmull and Clark: a stone, a cushion, a handle that nobody has to draw. Build it coarsely from a few faces, with pushes and
insets, and let it be rounded. One or two levels are enough for something small, three for what is seen up close; each has four times as many faces.

Sharp edges stay edges, and the shapes have them: all edges of a box, the rims of a cylinder. Soften those that are to go.

```cyrius
var edges: KatachiChoice;
var pebble = katachi_box(m, "pebble", 0.12, 0.05, 0.08);
katachi_choose_edges(m, pebble, &edges);
katachi_soften_chosen(m, &edges);
katachi_choice_drop(&edges);
katachi_subdivide(m, pebble, 3);
```

The part gets smaller by this, as everything moves towards the middle of what is around it. All faces have new numbers afterwards. `KATACHI_ERR_FOLD` means that the middle of a face can't be seen from
all of its corners, as in a U: divide it first with `katachi_cut` and `KATACHI_CUT_DIVIDE`.

## Making parts one

```cyrius
katachi_join(m, body, wing);                                 # the wing belongs to the body now
katachi_weld(m, body, 0.0001);                               # and where vertices of both meet, they are one
```

| Call | Does |
|---|---|
| `katachi_join(m, part, other)` | makes `other` a piece of `part`. Its faces keep their materials |
| `katachi_weld(m, part, near)` | joins vertices within `near` metres of each other, or in exactly the same place for 0. Faces that lie back to back then go away, both |
| `katachi_delete(m, part)` | takes a part away |

To make something the same on both sides, make one half that is open in the middle, mirror it, join, and weld. A side that `katachi_scale_chosen` has made a line or a point needs a weld as well: it takes the faces
without an area away.

A part that was joined or deleted leaves its number, so those of the others stay right. A loop over all parts leaves it out:

```cyrius
for (var part = 1; part <= katachi_parts(m); part = part + 1) {
    if (katachi_part_faces(m, part) < 0) { continue; }
```

## The same part again

| Call | Makes |
|---|---|
| `katachi_copy(m, part)` | a copy in the same place |
| `katachi_mirror(m, part, axis)` | a mirror image on the other side of the origin |
| `katachi_repeat(m, part, count, x, y, z)` | `count` in a row, the first one included |
| `katachi_around(m, part, count, axis)` | `count` evenly around an axis, the first one included |

Each returns the number of the first new part; the others follow it. Paint a part before you copy it. What [hangs on the part](#parts-that-hang-on-others) is copied with it.

## Placing and painting

The part is a number, or `KATACHI_ALL`.

| Call | Does |
|---|---|
| `katachi_move(m, part, x, y, z)` | moves it |
| `katachi_turn(m, part, axis, degrees)` | turns it about `KATACHI_X`, `KATACHI_Y` or `KATACHI_Z` through the origin |
| `katachi_scale(m, part, x, y, z)` | scales it from the origin; a negative number mirrors it |
| `katachi_material(m, name, 0xRRGGBB, metal, rough)` | makes a material: metal 0 or 1, rough from 0 (mirror) to 1 (chalk) |
| `katachi_two_sided(m, material)` | lets it be seen from both sides: a flag, a ground without an underside |
| `katachi_paint(m, part, material)` | gives the part that material |

### Parts that hang on others

A game turns a wheel about its axle, and moves a cart with all that is on it. For that the file has to say where the axle is, and what hangs on what:

```cyrius
katachi_pivot(m, wheel, 0.4, 0.2, 0.3);                      # where it turns, a place in the model
katachi_hang(m, wheel, cart);
katachi_move(m, cart, 0.0, 0.0, 2.0);                        # the wheel goes along, and so does its axle
```

| Call | Does |
|---|---|
| `katachi_pivot(m, part, x, y, z)` | says about which place the part turns: an axle, a hinge, a joint. Without it that is the origin of the model |
| `katachi_hang(m, part, on)` | hangs it on another part; 0 takes it off again. Nothing moves now |

From then on **moving, turning, scaling and copying a part does the same to all that hangs on it**. Paint, textures, chosen faces and edits concern the part alone. `katachi_turn` still turns about the origin of the model: the pivot is for
the game. When a part is deleted, what hung on it hangs on what that one hung on.

What draws the file has to follow its nodes, as kiran does, and soorat's `sr_load_gltf_model` since 2.1.2. Its older `sr_load_gltf_meshes` doesn't: a part with a pivot, or on one that has, would be in the wrong place there. kiran 2.0.0 draws every part where it
belongs, but doesn't know its name, so a wheel that a game turns has to be a model of its own there, on an entity that hangs on the cart. Of a model with bones ([numbers for each vertex](#numbers-for-each-vertex)) the bones say where everything is, and the file has no pivots.

### One part on another

| Call | Does |
|---|---|
| `katachi_place(m, lamp, table, KATACHI_TOP, 0.0)` | moves the lamp up or down until it stands on the table. Also `KATACHI_BOTTOM`, `KATACHI_LEFT`, `KATACHI_RIGHT`, `KATACHI_FRONT` and `KATACHI_BACK`; the last number is a gap, less than 0 for what sinks in |
| `katachi_center(m, lamp, table, KATACHI_X)` | moves it along that axis until their middles are at the same place |
| `katachi_bounds(m, part, &low, &high)` | tells how large it is: the lowest and the highest corner of the box around it |

Both parts count as large as the boxes around them, and the first one with all that hangs on it: a cart stands on its wheels.

### Glass, holes and glow

| Call | Does |
|---|---|
| `katachi_see_through(m, glass, opacity)` | lets what is behind it be seen. 0.2 is a window, 0.6 dark glass |
| `katachi_holes(m, leaf, limit)` | makes holes where the alpha of the color map is less than `limit`: leaves, a fence, a net. Mostly together with `katachi_two_sided` |
| `katachi_glow(m, lamp, rgb, strength)` | lets it glow in this color, also in the dark. More than 1 is brighter than white paper |

A glow lights nothing around it: put a light there in the game. `KATACHI_GLOW_MAP` is a picture that glows only where it isn't black, for a screen or windows at night.

## Pictures on a material

A material can have a PNG or JPEG for its color, for its bumps, and for occlusion, roughness and metalness in one, with the channels that glTF gives them.
[hada](https://github.com/MacCracken/hada) makes such pictures.

```cyrius
var oak = katachi_material(m, "oak", 0xFFFFFF, 0.0, 1.0);
katachi_map_file(m, oak, KATACHI_COLOR_MAP, "examples/textures/oak-color.png");
katachi_map_file(m, oak, KATACHI_NORMAL_MAP, "examples/textures/oak-normal.png");
katachi_map_file(m, oak, KATACHI_ORM_MAP, "examples/textures/oak-orm.png");
```

| Call | Does |
|---|---|
| `katachi_map_file(m, material, map, path)` | gives the material the picture in a file |
| `katachi_map(m, material, map, bytes, len)` | the same with bytes in memory, which are copied |

The material's own color, metal and roughness multiply what the pictures say. White and a roughness of 1 show them as they are; another color tints them.

The path is looked for from the folder where the program is started. From elsewhere, `--images FOLDER` names the one to look from:

```sh
cd /tmp && ~/Repos/katachi/build/stool build stool.glb --images ~/Repos/katachi
```

The pictures go into the `.glb` as they are, and one that several materials use is in it once. A texture repeats beyond its edge, so the places may lie outside
of 0 to 1. `katachi_uv_box` with the width of the board in metres is right for wood: the grain runs along v. To cut two parts from different places of the
board, move a part before that call and back after it, as the legs of the [stool](../../examples/stool.cyr) do.

## Places in a texture

Every shape comes with places for its corners: u to the right and v down, 0 to 1 across the texture. These replace them.

| Call | Does |
|---|---|
| `katachi_uv_box(m, part, size)` | lays the texture on each face from the side it looks to, `size` metres to one width: wood, stone |
| `katachi_uv_flat(m, part, axis)` | projects it along an axis, so that the part fills it |
| `katachi_uv_fit(m, part, left, top, right, bottom)` | stretches what the part has to a rectangle: one tile of many in an image |
| `katachi_uv_box_chosen(m, &c, size)`, `katachi_uv_flat_chosen(m, &c, how, axis)`, `katachi_uv_fit_chosen(m, &c, how, …)` | the same for chosen faces |
| `katachi_uv_move_chosen(m, &c, u, v)`, `katachi_uv_turn_chosen(m, &c, how, degrees)`, `katachi_uv_scale_chosen(m, &c, how, u, v)` | moves the picture on them, turns it, or makes it larger |
| `katachi_unwrap(m, &seams, stretch, size, &made)` | cuts the part along seams and lays it flat, `size` metres to one width. See below |
| `katachi_pack(m, material, how, texels, gap)` | puts all pieces of a material side by side into one picture. See below |
| `katachi_uv_size(m, part, face, &size)` | reads how many metres one width covers there, on a face or for `KATACHI_ALL` on the part: 2 f64, where it is least and where most |

`how` is `KATACHI_BLOCK` for one picture over all chosen faces, or `KATACHI_EACH` for the whole picture on each. Wood whose grain should run along a board instead of across it takes one more line:

```cyrius
katachi_uv_box(m, crate, 1.0);
katachi_uv_turn_chosen(m, &boards, KATACHI_EACH, 90.0);
```

### Laying a part flat

The first three lay a picture on from outside, so it is stretched wherever the surface leans away. `katachi_unwrap` takes the skin off instead: it cuts the part along seams and rolls it out.

```cyrius
var seams: KatachiChoice;
katachi_choose_bent(m, vase, 45.0, &seams);
katachi_unwrap(m, &seams, 1.2, 0.5, 0);              # half a metre to one width of the texture
katachi_choice_drop(&seams);
```

![Six shapes, and in front of each its skin laid flat](../images/nets.png)

Seams are chosen edges, by angle as here or by hand with any of the calls above. A cylinder needs its rims and one line down its side, and unrolls exactly. A ball can't be laid flat as it is.
`stretch` says how many times as long or as short a length may get, and where the seams don't suffice for that, more are cut. With 1.2 a length is off by a fifth at most. With 1 nothing is stretched at all,
as with paper, and round shapes fall into strips. With 2 there are few seams. Give a new choice instead of the last 0 to get those that were added.

- The picture is never sheared: a circle on it stays a circle, a little smaller or larger.
- Up is up on what stands. What lies flat is seen from the front, as with `katachi_uv_box`.
- Seams that are added go along edges where the surface bends, when there are any on the way. They can move when a parameter changes. Choose them by hand for a picture that was painted to fit.
- The pieces lie in a row, as far to the right as it takes. That is right for a pattern that repeats, like wood or cloth. A picture of its own needs them packed.

`examples/nets.cyr` made the picture above. `KATACHI_ERR_FOLD` comes only from a single face that is so twisted that it would lie on itself.

### One picture for all of it

A painted picture, or baked light, needs a place of its own for every face:

```cyrius
katachi_pack(m, painted, KATACHI_TURNED, 1024, 4);
```

![The same skins on one board](../images/packed.png)

This takes every face that has the material `painted`, from all parts, and puts the pieces into one picture of 1,024 by 1,024 texels, with 4 texels between them and to the rim. `KATACHI_ALL` takes all faces.
`KATACHI_TURNED` allows quarter turns, which saves room; `KATACHI_UPRIGHT` leaves up where it is, for text.

- All pieces get the same factor. Lay a part flat with a smaller `size` first when it should get more texels than the others.
- Copies get places of their own. Pack before `katachi_copy`, `katachi_mirror` or `katachi_repeat`, and they share those of the first.
- `katachi_uv_size` tells afterwards how many metres one width of the picture covers.
- `KATACHI_ERR_ROOM` means that the gaps alone need more texels than there are.

## Fewer triangles

```cyrius
katachi_reduce(m, KATACHI_ALL, 800, 0.02);
```

takes triangles away until 800 are left, or until the next one would move some place by more than about 2 cm. A part's number or `KATACHI_ALL` says from what; for all together they go where they are missed
least. With 0 metres it takes only what changes nothing, such as lines on flat faces.

![An urn in three levels of detail](../images/urn.png)

Sharp edges, seams and the borders of materials stay where they are, and every vertex keeps its place in the texture. So one picture does for all levels of detail. `examples/urn.cyr` has a parameter for
them:

```cyrius
var many = katachi_triangles(m, KATACHI_ALL);        # how many it has as it is
if (detail == 1) { katachi_reduce(m, KATACHI_ALL, many / 3, 0.02); }
if (detail == 2) { katachi_reduce(m, KATACHI_ALL, many / 10, 0.05); }
```

Do it last. What was changed is triangles afterwards, choices from before mean nothing, and vertices have other numbers. When the number can't be reached, nothing says so but `katachi_triangles`, or
`check` when there is a `katachi_budget`.

## Light that stays

A program without lamps shows every side of a model in the same color. Light can be worked out once and kept:

```cyrius
katachi_light_sky(m, KATACHI_ALL, 0.75, 0.3, 256);           # darker where something within 30 cm is in the way
katachi_light_sun(m, KATACHI_ALL, 0.5, -0.6, 1.0, 1.2);      # and a sun at the upper left in front
```

| Call | Does |
|---|---|
| `katachi_light_sky(m, part, bright, far, rays)` | adds `bright` where nothing is in the way of light, less where something nearer than `far` metres is. 64 `rays` are rough, 1,024 are good |
| `katachi_light_sun(m, part, bright, x, y, z)` | adds `bright` where a sun in this direction shines straight on, less where it comes in slanting, nothing in its shadow |
| `katachi_face_light(m, part, face, corner)` | reads how bright a corner is, from 0 to 1 |

All parts are in the way, also when one alone is lit. The file has the brightness at its vertices, as `COLOR_0`, and glTF multiplies the color of the material by it. More than 1 is 1.

Light is kept at the corners, so a shadow is as fine as the faces it falls on. Divide a large one with `katachi_cut`. Do it last: a corner that an edit makes later is as bright as can be. Copies keep their
light, and so does what `katachi_reduce` leaves. `build/radio build radio.glb --set lit=1` shows it.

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

`katachi_vertex_to(m, part, vertex, x, y, z)` puts one vertex somewhere else later. Everything else about it stays: its faces, their places in the texture, and their
sharp edges. Faces with more than three corners should stay flat.

## Reading a model

Vertices and faces are numbered from 0 in their part, in the order they were made, and corners from 0 in their face. Nothing here changes the model. What
isn't there is -1, or 0 where a place is asked for.

| Call | Gives |
|---|---|
| `katachi_part_find(m, name)` | the number of the part, or 0 |
| `katachi_part_vertices(m, part)`, `katachi_part_faces(m, part)` | how many it has |
| `katachi_bounds(m, part, &low, &high)`, `katachi_volume(m, part, &cubic)` | the box around it, and how many cubic metres it holds, when it is closed |
| `katachi_part_hangs(m, part)`, `katachi_part_pivot(m, part, &at)` | what it hangs on, or 0, and where it turns |
| `katachi_vertex_place(m, part, vertex, &at)` | where it is, as three numbers |
| `katachi_vertex_number(m, part, vertex)` | its number in the whole mesh, which numbers for each vertex go by |
| `katachi_face_corners(m, part, face)`, `katachi_face_vertex(m, part, face, corner)` | how many corners, and the vertex at one |
| `katachi_face_uv(m, part, face, corner, &uv)`, `katachi_face_material(m, part, face)` | its place in the texture, and the material |
| `katachi_face_looks(m, part, face, &way)`, `katachi_face_middle(m, part, face, &at)` | where it looks, and the middle of its corners |

An edge starts at a corner of a face and goes to the next one. What lies on its other side takes one more step:

```cyrius
var l: KatachiLinks;
katachi_links(m, part, &l);                                  # which faces meet at which edges
var other, corner = katachi_across(&l, face, 0);             # the face across, and where the edge starts there; or -1
katachi_links_drop(&l);
```

`katachi_edge_faces` counts the faces at an edge, `katachi_edge_bend` measures the angle between its two, and `katachi_edge_sharp` tells whether it was sharpened.

## Numbers for each vertex

A program that knows more about the vertices than their place can have it written into the file: which bones move them, or how warm they are. katachi only brings each number to the right
vertices of the file, of which a corner of a box has three.

```cyrius
var x: KatachiExtra;
x.name = "_WARMTH";                                          # glTF wants a _ before names of your own
x.component = 5126;                                          # f32; the numbers are glTF's
x.many = 1;                                                  # 1 to 4 for each vertex
x.data = warmth;                                             # for every vertex of the mesh, in the order they were made
katachi_glb_with(m, &out, 0, &x, 1);
```

Bytes and 16-bit numbers have to fill whole words: four bytes, two or four 16-bit ones. What a file can't hold is refused with `KATACHI_ERR_EXTRA`.

## Parameters

`katachi_number` declares a number and `katachi_whole` a whole one: name, default, smallest, largest, and a line of help. Read them with
`katachi_param` and `katachi_param_whole`. A value outside the range never reaches the model.

## Checking it

```sh
build/stool check                 # or --json
```

It prints each problem with a fixed name, the part, the face and the place, and exits with 1 when there is one.

| Name | Means |
|---|---|
| `open_edge` | a hole: no other face shares this edge |
| `flipped_face` | a face looks inward, or its neighbour does. Without a face it means the whole part |
| `shared_edge` | more than two faces on one edge |
| `flat_face` | a face without area |
| `no_uv`, `uv_overlap` | a face without a place in the texture, or on another one's |
| `too_many_triangles` | more than the model allows |
| `self_overlap` | a face passes through another one of its part, lies on it, or is inside of the body |
| `thin_part` | a wall is thinner than the model allows |
| `bad_number`, `refused` | what the model asked for can't be made or written, with the reason |
| `too_large` | only from [the tool](using-the-tool.md#looking-for-mistakes-in-any-file), with `--for kiran`: more than kiran reads |

Some of them need a word from the model: `katachi_budget(m, 500)` sets the most triangles it may have, and `katachi_textured(m, part, once)` says that a
part has a texture; a part whose material has a picture is looked at anyway. `once` is 1 when no two faces may lie on the same place.

`katachi_thinnest(m, part, 0.002)` says that no wall may be thinner than 2 mm. And `katachi_apart(m, part)` says that nothing may stand in this part or pass through it: for a
wheel that has to turn freely, but not for a handle that goes into its cup. Within one part that is always looked at, but for sheets that are seen from both sides, which may
cross like blades of grass. So give a body that stands in another one a part of its own.

## Looking at it

`build/katachi-view stool.glb stool.png` draws it from six sides ([looking at a model](looking-at-a-model.md)).

## When something is wrong

No call needs checking. The first error stays in the mesh, everything after it does nothing, and `build` says what it was and writes no file:

```text
stool: a face has no area, in part 'seat', face 3
```

A model can say so itself, when its parameters don't go together:

```cyrius
if (3.0 * drawer > height) { return katachi_refuse(m, "three drawers don't fit: make it higher, or the drawers lower"); }
```

```text
cupboard: the model can't be made like this: three drawers don't fit: make it higher, or the drawers lower
```

In a list of steps that is `do = "refuse"` with a `why`, and `off` says when all is well: `off = "3 * drawer <= height"`.

A model may have some 11 million triangles ([ADR 0041](../adr/0041-a-model-has-an-end.md)). A call that would make more says that memory is refused.

## The same file everywhere

A model gives the same bytes on every target if its own arithmetic does. `+`, `-`, `*`, `/` and `f64_sqrt` are safe. For the rest use the
functions that end in `_cr`, such as `ganita_f64_sin_cr` ([why](../architecture/001-plain-math-differs-between-targets.md)).

## For a game without a loader

`build/cart table cart.cyr` writes a Cyrius source file with the triangles as whole numbers, in an order that needs no depth buffer. The model says
where it is seen from, and in which units:

```cyrius
katachi_seen_from(m, KATACHI_BACK, 9.92, 8.4, 2.4, 8.0);     # behind it, up to 8.4 m to a side, 2.4 to 8 m up
katachi_table_units(m, 0.08 / 256.0, 128);                   # metres to one unit, and the texture's width
```

The file explains its rows at the top. The program that includes it draws them as they come and leaves out those that face away.
`katachi_instead(m, part, other)` is for two poses of the same thing, of which the program draws one. When two parts pass through each other, no order
is right, and the command says so. [examples/cart.cyr](../../examples/cart.cyr) is the cart of cyrius-mine-cart, made this way.

## From another project

A project lists hisab and katachi in its `cyrius.cyml`, as the one does that `katachi new` makes, and gets `dist/katachi.cyr`, or `dist/katachi-solid.cyr` for solids. A game that only uses a table needs neither: it holds
the written file, as cyrius-mine-cart does.
