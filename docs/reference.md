# All calls

Every call, record and constant of the library, in the order of its modules. This page is written from the comments in the code by [`scripts/reference.sh`](../scripts/reference.sh). For a beginning, see [writing a
model](guides/writing-a-model.md) and [writing a program around katachi](guides/writing-a-frontend.md).

- **An error code** is `KATACHI_ERR_NONE` (0) or what went wrong. A mesh, a list, an outline and a set of solids each keep their first error, and later calls do nothing then. A call that fails changes nothing.
- **A part** is a number from 1 on, or `KATACHI_ALL` where a comment says so. Faces, corners and vertices are counted from 0.
- **`do = "…"`** is how a list of steps names the call. It takes what the call takes, by the same names ([lists](guides/writing-a-frontend.md#a-model-as-a-list-of-steps)). What is a record here, such as an outline or a choice, has a
  name there: `path`, `choice`, or `name` for a new one.
- **`KatachiBuf`** is a block of memory that grows: `ptr`, and `len` things in it.

## error

What can go wrong, as codes and as text.

```cyrius
# Codes are append-only and never renumbered.
enum KatachiErrorCode {
    KATACHI_ERR_NONE = 0;
    KATACHI_ERR_MEMORY = 1;          # an allocation was refused
    KATACHI_ERR_SIZE = 2;            # a length, angle or position that is not finite, zero, negative or too large
    KATACHI_ERR_COUNT = 3;           # too few or too many of something, such as segments, copies or sliders
    KATACHI_ERR_PART = 4;            # there is no such part
    KATACHI_ERR_VERTEX = 5;          # a face names a vertex its part doesn't have, or one vertex twice
    KATACHI_ERR_FACE = 6;            # a face with fewer than three corners, or no such corner
    KATACHI_ERR_FLAT = 7;            # a face without area
    KATACHI_ERR_OUTLINE = 8;         # an outline that crosses or touches itself, or a hole that isn't inside it
    KATACHI_ERR_MATERIAL = 9;        # there is no such material, or its color or a value is out of range
    KATACHI_ERR_EMPTY = 10;          # no part, or a part without faces
    KATACHI_ERR_NAME = 11;           # a name that is empty or not UTF-8
    KATACHI_ERR_TOO_BIG = 12;        # more than a glTF binary file can hold
    KATACHI_ERR_FILE = 13;           # the file can't be written
    KATACHI_ERR_PARAM_UNKNOWN = 14;  # there is no such parameter
    KATACHI_ERR_PARAM_VALUE = 15;    # not a number, or not a whole one
    KATACHI_ERR_PARAM_RANGE = 16;    # outside the parameter's range
    KATACHI_ERR_PARAM_TWICE = 17;    # a parameter declared twice, or with a range that doesn't hold its default
    KATACHI_ERR_WAY = 18;            # a sweep that can't follow its way
    KATACHI_ERR_ORDER = 19;          # triangles that no order of drawing gets right
    KATACHI_ERR_VIEW = 20;           # a table without a viewer, or with one inside the model
    KATACHI_ERR_IMAGE = 21;          # a picture that can't be read, or is no PNG or JPEG
    KATACHI_ERR_EXTRA = 22;          # numbers for the vertices that a file can't hold, or with a name that is taken
    KATACHI_ERR_CHOICE = 23;         # a choice of the wrong kind or part, or one that is too old
    KATACHI_ERR_FOLD = 24;           # an edit that goes too far: a face would turn over, vanish or lie on another
    KATACHI_ERR_ROOM = 25;           # a picture with too few texels for its pieces and the gaps between them
    KATACHI_ERR_SOLID = 26;          # no such solid, one that is part of another, or one with nothing left
    KATACHI_ERR_STEP = 27;           # no such call, or a step without what it needs, or with what it can't have
    KATACHI_ERR_UNKNOWN = 28;          # nothing with that name, or two things with it
    KATACHI_ERR_FORMULA = 29;        # a formula that can't be worked out
    KATACHI_ERR_STEPS_FILE = 30;     # a file of steps that isn't one
    KATACHI_ERR_READ = 31;           # a file that can't be read
    KATACHI_ERR_REFUSED = 32;        # the model's program says that it can't be made (katachi_refuse)
}
```

### `fn katachi_error_text(code): cstring`
The text for a code, in lower case and without a full stop.

## buf

A growing block of memory on the freelist, for bytes and records.

```cyrius
# `ptr` is 0 while nothing is allocated; `len` counts elements, `cap` the bytes of the block.
struct KatachiBuf { ptr; len; cap; }
```

### `fn katachi_buf_init(b: *KatachiBuf): i64`
Makes `b` empty without freeing anything: for a new record.

### `fn katachi_buf_drop(b: *KatachiBuf): i64`
Frees what `b` holds and leaves it empty.

## path

Points in a row: outlines, and the ways they are moved along.

```cyrius
struct KatachiPath { points: KatachiBuf; loops: KatachiBuf; error; }
```

### `fn katachi_path_init(p: *KatachiPath): i64`
`do = "path"`

Makes `p` an empty path. Call it on a new record before anything else.

### `fn katachi_path_drop(p: *KatachiPath): i64`
Frees what `p` holds and makes it empty, its error gone.

### `fn katachi_path_points(p: *KatachiPath): i64`
How many points there are.

### `fn katachi_path_error(p: *KatachiPath): i64`
The first thing that went wrong with the outline, or KATACHI_ERR_NONE.

### `fn katachi_path_to(p: *KatachiPath, x: f64, y: f64): i64`
`do = "path_to"`

A straight line to (x, y), or the first point of a loop: a corner. An error code.

### `fn katachi_path_to3(p: *KatachiPath, x: f64, y: f64, z: f64): i64`
`do = "path_to3"`

The same in space, for a way.

### `fn katachi_path_curve3(p: *KatachiPath, ax: f64, ay: f64, az: f64, bx: f64, by: f64, bz: f64, x: f64, y: f64, z: f64, steps): i64`
`do = "path_curve3"`

A curve in `steps` straight lines from the last point to (x, y, z): a cubic Bézier curve. It leaves towards (ax, ay,
az) and arrives from (bx, by, bz). An error code.

### `fn katachi_path_curve(p: *KatachiPath, ax: f64, ay: f64, bx: f64, by: f64, x: f64, y: f64, steps): i64`
`do = "path_curve"`

The same in X and Y, for an outline.

### `fn katachi_path_smooth(p: *KatachiPath): i64`
`do = "path_smooth"`

Lets the light flow over the last point, for lines that meet without a corner. An error code.

### `fn katachi_path_hole(p: *KatachiPath): i64`
`do = "path_hole"`

Closes the loop: the points that follow draw a hole. An error code.

### `fn katachi_path_rectangle(p: *KatachiPath, x: f64, y: f64, width: f64, height: f64): i64`
`do = "path_rectangle"`

A rectangle around (x, y). An error code.

### `fn katachi_path_circle(p: *KatachiPath, x: f64, y: f64, radius: f64, segments): i64`
`do = "path_circle"`

A circle around (x, y), of `segments` straight lines. An error code.

## mesh

The mesh: named parts made of vertices and of faces with any number of corners.

```cyrius
struct KatachiMesh {
    vertices: KatachiBuf; corners: KatachiBuf; faces: KatachiBuf; parts: KatachiBuf; materials: KatachiBuf;
    error; error_part; error_face;
    budget;                                          # the most triangles it may have, or 0
    view: _KatachiView;
    images: KatachiBuf; folder; lost;                # see src/image.cyr; lost is what the error is about, or 0
}
```

```cyrius
# Stands for every part where a function takes one.
const KATACHI_ALL = -1;
```

```cyrius
enum KatachiAxis {
    KATACHI_X = 0;
    KATACHI_Y = 1;
    KATACHI_Z = 2;
}
```

```cyrius
# What a mesh is made of, for picking and choosing.
enum KatachiElement {
    KATACHI_FACE = 0;
    KATACHI_EDGE = 1;
    KATACHI_VERTEX = 2;
}
```

### `fn katachi_init(m: *KatachiMesh): i64`
Makes `m` an empty mesh. Call it on a new record before anything else.

### `fn katachi_drop(m: *KatachiMesh): i64`
Frees everything `m` holds and makes it empty, its error gone.

### `fn katachi_error(m: *KatachiMesh): i64`
The first thing that went wrong with `m`, or KATACHI_ERR_NONE.

### `fn katachi_error_part(m: *KatachiMesh): i64`
The part where it went wrong, or 0.

### `fn katachi_error_face(m: *KatachiMesh): i64`
The number of the face where it went wrong, in its part, or -1.

### `fn katachi_refuse(m: *KatachiMesh, why: cstring): i64`
`do = "refuse"`

Says that the model can't be made, and why: for a program whose parameters don't go together, or a library whose share
of the model has failed. `why` is for people, without a full stop, and is copied; or it is 0. From then on it is like
any error: nothing more is made or written, and katachi_error_about has the text. One that is there already stays. An
error code.

### `fn katachi_parts(m: *KatachiMesh): i64`
How many parts were made: the highest number that one has. A part that was taken away is among them and has no name,
no vertices and no faces: see katachi_delete.

### `fn katachi_vertices(m: *KatachiMesh): i64`
How many vertices the mesh has.

### `fn katachi_faces(m: *KatachiMesh): i64`
How many faces it has.

### `fn katachi_part_name(m: *KatachiMesh, id): cstring`
The name of part `id`, or 0 when there is none.

### `fn katachi_part(m: *KatachiMesh, name: cstring): i64`
`do = "part"`

Begins a new part called `name`: its number, or 0. Vertices and faces go to the part begun last.

### `fn katachi_vertex(m: *KatachiMesh, x: f64, y: f64, z: f64): i64`
`do = "vertex"`

Adds a vertex to the last part: its number there, or -1.

### `fn katachi_face(m: *KatachiMesh, vertices, n): i64`
`do = "face"`

Adds a face to the last part. `vertices` points to `n` words, the numbers of its vertices counter-clockwise seen from
outside, no vertex twice. Its number in the part, or -1. Its edges are smooth until they are marked.

### `fn katachi_uv(m: *KatachiMesh, corner, u: f64, v: f64): i64`
`do = "uv"`

Puts this `corner` of the face made last at (u, v) in the texture: u to the right, v down, 0 to 1 across it. An error
code.

### `fn katachi_sharp(m: *KatachiMesh, corner): i64`
`do = "sharp"`

Marks the edge from this `corner` of the face made last to its next one as sharp: the light breaks there. An error
code.

## material

What a surface looks like: a color, whether it is metal, and how rough it is.

```cyrius
# What can be seen through a surface.
enum KatachiSurface {
    KATACHI_OPAQUE = 0;               # nothing
    KATACHI_HOLES = 1;               # what is behind its holes: where the color map has little alpha
    KATACHI_GLASS = 2;               # what is behind it, more or less
}
```

```cyrius
# A material. red, green, blue: its color as linear values, from 0 to 1. metal and rough are as they were given, and
# two_sided is 1 when both sides are seen. surface: a KatachiSurface, and opacity and limit belong to it. glow: how
# bright it glows, 0 when it doesn't, in the color glow_red, glow_green and glow_blue, linear as well. color_map,
# normal_map, orm_map, glow_map: the numbers of its pictures, or 0 (src/image.cyr).
struct KatachiMaterial {
    name; red: f64; green: f64; blue: f64; metal: f64; rough: f64; two_sided; surface; opacity: f64; limit: f64;
    glow: f64; glow_red: f64; glow_green: f64; glow_blue: f64; color_map; normal_map; orm_map; glow_map;
}
```

### `fn katachi_materials(m: *KatachiMesh): i64`
How many materials the mesh has.

### `fn katachi_material_at(m: *KatachiMesh, id): *KatachiMaterial`
Material `id`, from 1, or 0 when there is none. It may be read, and holds until the mesh gets another one.

### `fn katachi_material_find(m: *KatachiMesh, name: cstring): i64`
The first material of the mesh that is called `name`, or 0.

### `fn katachi_material(m: *KatachiMesh, name: cstring, rgb, metal: f64, rough: f64): i64`
`do = "material"`

Adds a material: its number, or 0. `rgb` is 0xRRGGBB. `metal` is 0 for paint, wood or stone and 1 for bare metal.
`rough` goes from 0, a mirror, to 1, chalk.

### `fn katachi_two_sided(m: *KatachiMesh, material): i64`
`do = "two_sided"`

Lets `material` be seen from both sides: for a leaf, a flag or a ground without an underside. Its faces need no
neighbours, so an open edge is not a mistake there. An error code.

### `fn katachi_see_through(m: *KatachiMesh, material, opacity: f64): i64`
`do = "see_through"`

Lets what is behind `material` be seen through it. `opacity` is how much of that it hides: 0.2 for a window, 0.6
for dark glass. The alpha of a color map is multiplied with it, so 1 leaves it to the picture. Without this call that
alpha means nothing. An error code.

### `fn katachi_holes(m: *KatachiMesh, material, limit: f64): i64`
`do = "holes"`

Gives `material` holes where the alpha of its color map is less than `limit`, and makes it solid elsewhere: for
leaves, a fence or a net on flat faces. 0.5 suits most pictures. Such a surface is mostly two-sided as well. An error
code.

### `fn katachi_glow(m: *KatachiMesh, material, rgb, strength: f64): i64`
`do = "glow"`

Lets `material` glow in the color `rgb`, 0xRRGGBB, whatever light falls on it: a lamp, a screen, embers. `strength`
is how bright: with 1 it looks as the color does in full light, and more makes it brighter than white paper. It lights
nothing around it; that is a light's work, in the program that shows the model. A glow map is multiplied with it. An
error code.

### `fn katachi_paint(m: *KatachiMesh, part, material): i64`
`do = "paint"`

Gives every face of `part`, or of KATACHI_ALL, this `material`. Faces without one are written in plain light grey. An
error code.

## image

The maps of a material: pictures of its color, its bumps, and its occlusion, roughness and metalness.

```cyrius
# Which map a picture is, with the channels that glTF gives them. KATACHI_COLOR_MAP: colors in sRGB.
# KATACHI_NORMAL_MAP: directions, y pointing up. KATACHI_ORM_MAP: occlusion in red, roughness in green, metalness in
# blue. KATACHI_GLOW_MAP: colors in sRGB, black where nothing glows.
enum KatachiMap {
    KATACHI_COLOR_MAP = 1;
    KATACHI_NORMAL_MAP = 2;
    KATACHI_ORM_MAP = 3;
    KATACHI_GLOW_MAP = 4;
}
```

```cyrius
# The two kinds of picture that glTF knows.
enum KatachiImageSort {
    KATACHI_PNG = 1;
    KATACHI_JPEG = 2;
}
```

```cyrius
# A picture, as it was given: `len` bytes, and `sort` says which of the two kinds it is. In the word before the bytes it
# says how many meshes share them.
struct KatachiImage { bytes; len; sort; }
```

### `fn katachi_images(m: *KatachiMesh): i64`
How many different pictures the mesh has.

### `fn katachi_image_at(m: *KatachiMesh, id): *KatachiImage`
Picture `id`, from 1, or 0 when there is none. It may be read, and holds until the mesh gets another one.

### `fn katachi_map(m: *KatachiMesh, material, map, bytes, len): i64`
Gives `material` the PNG or JPEG in the `len` bytes at `bytes` as its map `map`, a KatachiMap; they are copied. The
material's own color, metal, roughness and glow multiply what the maps say, so 0xFFFFFF, 1.0 and 1.0 show them as they
are. A glow map makes the material glow as it says, unless katachi_glow has said something else. An error code.

### `fn katachi_map_file(m: *KatachiMesh, material, map, file: cstring): i64`
`do = "map_file"`

The same with the file `file`. It is looked for from the folder that katachi_images_in named, or else from the one
where the program was started. When it can't be used, katachi_error_about names it.

### `fn katachi_images_in(m: *KatachiMesh, folder: cstring): i64`
Says from which folder katachi_map_file looks for its files. The text has to stay. The commands of a model take it
from --images.

### `fn katachi_error_about(m: *KatachiMesh): cstring`
What the error is about: the path of the picture that couldn't be used, the step of a list that failed, or what
katachi_refuse was told; or 0. The mesh keeps it.

## move

Moving, turning and scaling parts.

### `fn katachi_vertex_to(m: *KatachiMesh, part, vertex, x: f64, y: f64, z: f64): i64`
`do = "vertex_to"`

Puts vertex `vertex` of `part` to (x, y, z), and nothing else: its faces keep their corners, their places in the
texture and their marks. An error code.

### `fn katachi_move(m: *KatachiMesh, part, x: f64, y: f64, z: f64): i64`
`do = "move"`

Moves `part` by (x, y, z) metres, with all that hangs on it (src/hang.cyr). An error code.

### `fn katachi_scale(m: *KatachiMesh, part, x: f64, y: f64, z: f64): i64`
`do = "scale"`

Scales `part` by x, y and z, seen from the origin, with all that hangs on it. A negative number mirrors it, and its
faces still look outward. An error code.

### `fn katachi_turn(m: *KatachiMesh, part, axis, degrees: f64): i64`
`do = "turn"`

Turns `part` by `degrees` about an axis through the origin, KATACHI_X, KATACHI_Y or KATACHI_Z: counter-clockwise
for someone the axis points at. All that hangs on it turns along. An error code.

## hang

Parts that hang on others, the place about which a part turns, how large it is, and putting it somewhere.

### `fn katachi_pivot(m: *KatachiMesh, part, x: f64, y: f64, z: f64): i64`
`do = "pivot"`

Says about which place `part` turns: the axle of a wheel, the hinge of a door, the joint of a lamp. (x, y, z) is a
place in the model, and moves with the part from then on. In the file the part stands there and is made around it, so
that a game can turn it. An error code.

### `fn katachi_hang(m: *KatachiMesh, part, on): i64`
`do = "hang"`

Hangs `part` on the part `on`: moving, turning, scaling, copying and mirroring that one does the same to `part`, here
and in a game. 0 takes it off again. Nothing moves now. Painting, cutting and chosen faces concern a part alone.
KATACHI_ERR_PART when there is no such part, or `on` hangs on `part` itself. An error code.

### `fn katachi_part_hangs(m: *KatachiMesh, part): i64`
The part that `part` hangs on, or 0 when it hangs on none; -1 when there is no such part.

### `fn katachi_part_pivot(m: *KatachiMesh, part, out: *f64): i64`
The place about which `part` turns: 3 f64 at `out`. 1, or 0 when nobody has said it, or there is no such part.

### `fn katachi_bounds(m: *KatachiMesh, part, low: *f64, high: *f64): i64`
The box around `part`, or around all of them for KATACHI_ALL: its lowest and its highest corner, 3 f64 each. What
hangs on the part doesn't count. 1, or 0 when there is no such part or it has no vertices.

### `fn katachi_volume(m: *KatachiMesh, part, out: *f64): i64`
How many cubic metres `part` holds, at `out`: for a weight, say. 1, or 0 when there is no such part, or it isn't
closed: every edge has to have two faces. Memory that is refused is 0, too. A part that is inside out has less than 0.

### `fn katachi_place(m: *KatachiMesh, part, other, side, gap: f64): i64`
`do = "place"`

Moves `part`, with all that hangs on it, straight up, down or sideways until it stands on that side of `other`:
KATACHI_TOP, KATACHI_BOTTOM, KATACHI_LEFT, KATACHI_RIGHT, KATACHI_FRONT or KATACHI_BACK. `gap` metres stay between
them, less than 0 for what sinks in. Both count as large as the boxes around them. The other two directions stay as
they are: see katachi_center. An error code.

### `fn katachi_center(m: *KatachiMesh, part, other, axis): i64`
`do = "center"`

Moves `part`, with all that hangs on it, along `axis` until the middle of its box is where that of `other` is. An
error code.

## shapes

The basic shapes. Each is a new part around the origin; move it afterwards.

```cyrius
# The most segments, rings or sides.
const KATACHI_MAX_SEGMENTS = 4096;
```

### `fn katachi_plane(m: *KatachiMesh, name: cstring, width: f64, depth: f64): i64`
`do = "plane"`

A flat rectangle that looks up, `width` along X and `depth` along Z: its part, or 0. It has no underside.

### `fn katachi_box(m: *KatachiMesh, name: cstring, width: f64, height: f64, depth: f64): i64`
`do = "box"`

A box, `width` along X, `height` along Y and `depth` along Z: its part, or 0. Each side has the whole texture.

### `fn katachi_cone(m: *KatachiMesh, name: cstring, bottom: f64, top: f64, height: f64, segments): i64`
`do = "cone"`

A cone cut off flat, `bottom` and `top` being its radii and `height` along Y: its part, or 0. One radius may be 0,
which gives a pointed cone.

### `fn katachi_cylinder(m: *KatachiMesh, name: cstring, radius: f64, height: f64, segments): i64`
`do = "cylinder"`

A cylinder of radius `radius`, `height` along Y: its part, or 0.

### `fn katachi_sphere(m: *KatachiMesh, name: cstring, radius: f64, segments, rings): i64`
`do = "sphere"`

A ball of radius `radius`, `rings` counting its bands from pole to pole, at least 2: its part, or 0.

### `fn katachi_torus(m: *KatachiMesh, name: cstring, radius: f64, tube: f64, segments, sides): i64`
`do = "torus"`

A ring lying flat: `radius` from its middle to the middle of the tube, `tube` the tube's own radius and smaller, and
`sides` the faces around the tube. Its part, or 0.

## solid

Solids made from outlines: extrude, loft, sweep and lathe.

### `fn katachi_loft(m: *KatachiMesh, name: cstring, outlines: *i64, at: *f64, n): i64`
`do = "loft"`

A form that goes from one outline to the next: `n` of them, `outlines` pointing to their addresses and `at` to one f64
each, where they stand on the Z axis, from back to front. They have the same number of points in the same loops, and
point i of one is joined to point i of the next. The part, or 0.

### `fn katachi_extrude(m: *KatachiMesh, name: cstring, outline: *KatachiPath, depth: f64): i64`
`do = "extrude"`

The outline as a plate `depth` thick, half of it before and half behind the X–Y plane: its part, or 0.

### `fn katachi_sweep(m: *KatachiMesh, name: cstring, outline: *KatachiPath, way: *KatachiPath, closed): i64`
`do = "sweep"`

The outline moved along `way`, whose points lie in space: a pipe, a rail, a frame. The way goes through the outline's
origin. `closed` is 1 for a way whose end joins its start. It has to bring the outline back as it was, as every way in
a plane does. The part, or 0.

### `fn katachi_lathe(m: *KatachiMesh, name: cstring, outline: *KatachiPath, segments): i64`
`do = "lathe"`

The outline turned about the Y axis in `segments` flat steps: its part, or 0. X is the distance from the axis, so no
point may have one below 0. A line on the axis disappears: a solid cone is a triangle with one side there.

## copy

The same part again: copied, mirrored, in a row, or around an axis.

### `fn katachi_copy(m: *KatachiMesh, part): i64`
`do = "copy"`

A copy of `part`, or of KATACHI_ALL, in the same place. Its number, or 0.

### `fn katachi_mirror(m: *KatachiMesh, part, axis): i64`
`do = "mirror"`

A mirror image of `part`, or of KATACHI_ALL, on the other side of the origin along `axis`: the left hand for a right
hand. Its number, or 0.

### `fn katachi_repeat(m: *KatachiMesh, part, count, x: f64, y: f64, z: f64): i64`
`do = "repeat"`

Makes `part` the first of `count` in a row, each (x, y, z) further than the one before. With a count of 1 nothing is
made, and the number returned is `part`.

### `fn katachi_around(m: *KatachiMesh, part, count, axis): i64`
`do = "around"`

Makes `part` the first of `count` that stand evenly around `axis`, like the legs of a stool. A count of 1 is as above.

## normals

The direction each corner faces, computed from the finished shape.

```cyrius
# faces: 3 f64 for each face, its unit normal. corners: 3 f64 for each corner.
struct KatachiNormals { faces; corners; }
```

### `fn katachi_normals_drop(n: *KatachiNormals): i64`
Frees the arrays of `n`.

### `fn katachi_normals(m: *KatachiMesh, out: *KatachiNormals): i64`
Computes the normals of `m` into `out`, to be freed with katachi_normals_drop. An error code: KATACHI_ERR_FLAT for a
face without area, noted in the mesh with its part and number.

### `fn katachi_sharpen(m: *KatachiMesh, part, degrees: f64): i64`
`do = "sharpen"`

Marks as sharp each edge of `part`, or of KATACHI_ALL, where two faces meet at more than `degrees`: 30 suits most
things made by hand. Edges marked before stay marked. An error code.

## read

Reading a mesh: its vertices, faces and corners, and what lies on the other side of an edge.

```cyrius
# What the edges of `part` join. first: a word for each face, where its corners begin. other: a word for each corner,
# the corner that the edge starting there starts at on its other side: or -1 when it is open. many: a word for each, how
# many faces share it. faces, corners: how many the part had.
struct KatachiLinks { part; first; other; many; faces; corners; }
```

### `fn katachi_vertex_number(m: *KatachiMesh, part, vertex): i64`
The number of vertex `vertex` of part `part` in the whole mesh, or -1. The numbers that vertices carry into a file
(KatachiExtra) are in this order.

### `fn katachi_part_find(m: *KatachiMesh, name: cstring): i64`
The first part called `name`, or 0.

### `fn katachi_part_called(m: *KatachiMesh, text: cstring): i64`
The part that `text` means: the one of that name, or 0. When several have it, as the copies of a leg do, leg:2 is the
second one that was made. `all` is KATACHI_ALL.

### `fn katachi_part_vertices(m: *KatachiMesh, part): i64`
How many vertices the part has, or -1 when there is no such part.

### `fn katachi_part_faces(m: *KatachiMesh, part): i64`
How many faces it has, or -1.

### `fn katachi_triangles(m: *KatachiMesh, part): i64`
How many triangles the part has when it is written, or the whole model for KATACHI_ALL; -1 when there is no such part.

### `fn katachi_vertex_place(m: *KatachiMesh, part, vertex, out: *f64): i64`
Where vertex `vertex` of `part` is: 3 f64 at `out`. 1, or 0 when there is none.

### `fn katachi_face_corners(m: *KatachiMesh, part, face): i64`
How many corners face `face` of `part` has, or -1.

### `fn katachi_face_vertex(m: *KatachiMesh, part, face, corner): i64`
The vertex at corner `corner` of the face, by its number in the part, or -1. They go around counter-clockwise, seen
from outside.

### `fn katachi_face_uv(m: *KatachiMesh, part, face, corner, out: *f64): i64`
Where that corner lies in the texture: u and v at `out`. 1, or 0 when there is none.

### `fn katachi_edge_sharp(m: *KatachiMesh, l: *KatachiLinks, face, corner): i64`
1 when the edge that starts at that corner is marked as sharp, on this side of it or on the other. -1 when there is
none.

### `fn katachi_face_material(m: *KatachiMesh, part, face): i64`
The material of the face, or 0 for the plain grey; -1 when there is no such face.

### `fn katachi_face_looks(m: *KatachiMesh, part, face, out: *f64): i64`
The direction in which the face looks, of length 1: 3 f64 at `out`. 1, or 0 when there is no such face or it has no
area.

### `fn katachi_face_middle(m: *KatachiMesh, part, face, out: *f64): i64`
The middle of its corners: 3 f64 at `out`. 1, or 0 when there is no such face.

### `fn katachi_links_drop(l: *KatachiLinks): i64`
Frees what `l` holds.

### `fn katachi_links(m: *KatachiMesh, part, l: *KatachiLinks): i64`
Finds out for `part` which faces meet at which edges, into the new record `l`, to be freed with katachi_links_drop. It
holds until a face is added or turned around; moving vertices doesn't matter. An error code.

### `fn katachi_edge_faces(l: *KatachiLinks, face, corner): i64`
How many faces share the edge that starts at that corner: 2 on a closed surface, 1 where it is open. 0 when there is
no such edge.

### `fn katachi_across(l: *KatachiLinks, face, corner): (i64, i64)`
The face on the other side of the edge that starts at that corner, and the corner where the edge starts there: or -1
and -1 when there is no such edge, or not exactly two faces share it.

### `fn katachi_edge_bend(m: *KatachiMesh, l: *KatachiLinks, face, corner, out: *f64): i64`
The angle in degrees by which the surface bends at the edge that starts at that corner, at `out`: 0 where it goes on
flat, 90 at the edge of a box, -90 in an inner corner. 1, or 0 when not exactly two faces with an area meet there.

## choose

Choosing faces, edges or vertices of a part by what they are like, and not by their numbers.

```cyrius
# what: a KatachiElement. list: a word for each, in growing order: the face * 2^32 + the corner, or the vertex. round:
# the part's own count when it was made (_katachi_round): when that has moved on, the numbers mean something else.
struct KatachiChoice { part; what; list: KatachiBuf; round; }
```

### `fn katachi_choice_drop(c: *KatachiChoice): i64`
Frees what the choice holds and leaves it empty.

### `fn katachi_chosen(c: *KatachiChoice): i64`
How many faces, edges or vertices are chosen.

### `fn katachi_chosen_face(c: *KatachiChoice, i): i64`
The face of number `i` of them, from 0, or -1. For an edge, the face that has it first. A vertex has none.

### `fn katachi_chosen_corner(c: *KatachiChoice, i): i64`
The corner of that face where the edge starts, or -1. 0 for a face.

### `fn katachi_chosen_vertex(c: *KatachiChoice, i): i64`
The vertex of number `i` of them, by its number in the part, or -1 when this is no choice of vertices.

### `fn katachi_choose_faces(m: *KatachiMesh, part, c: *KatachiChoice): i64`
`do = "choose_faces"`

Chooses all faces of `part`, into the new record `c`, to be freed with katachi_choice_drop. An error code.

### `fn katachi_choose_vertices(m: *KatachiMesh, part, c: *KatachiChoice): i64`
`do = "choose_vertices"`

Chooses all vertices of `part`, also those that no face has. An error code.

### `fn katachi_choose_edges(m: *KatachiMesh, part, c: *KatachiChoice): i64`
`do = "choose_edges"`

Chooses all edges of `part`, each once. An error code.

### `fn katachi_choose_bent(m: *KatachiMesh, part, degrees: f64, c: *KatachiChoice): i64`
`do = "choose_bent"`

Chooses the edges of `part` where the surface bends by `degrees` or more, outward as at the edge of a box or inward:
for seams, and for edges to take off. An error code.

### `fn katachi_choose_none(m: *KatachiMesh, part, what, c: *KatachiChoice): i64`
Begins a choice of faces, edges or vertices of `part` with nothing in it, for those that somebody picks one by one.
`what` is a KatachiElement. An error code.

### `fn katachi_choose_these(m: *KatachiMesh, part, what, these: *i64, n, of, c: *KatachiChoice): i64`
`do = "choose_these"`

Chooses faces of `part` by their `n` numbers at `these`, or edges when `what` is KATACHI_EDGE, each by two numbers:
its face and the corner where it starts, so that `n` is twice as many. This is for what somebody has clicked on. Such
numbers are right for one shape only, so `of` says how many faces the part had then: with more or fewer it is
KATACHI_ERR_CHOICE, and `c` is empty. An error code.

### `fn katachi_choice_add(m: *KatachiMesh, c: *KatachiChoice, face, corner): i64`
Adds face `face` to the choice, or the edge that starts at its corner `corner`, by whichever of its two names, or the
vertex at that corner. katachi_pick gives both numbers. One that is in it already stays in it once. An error code.

### `fn katachi_choice_take(m: *KatachiMesh, c: *KatachiChoice, face, corner): i64`
Takes that face, edge or vertex out of the choice again. One that isn't in it is no error. An error code.

### `fn katachi_choose_border(m: *KatachiMesh, faces: *KatachiChoice, c: *KatachiChoice): i64`
`do = "choose_border"`

Chooses the edges around the chosen faces: those with one of these faces on the one side, and another face or none on
the other. `c` is another record than `faces`. An error code.

### `fn katachi_choose_from(m: *KatachiMesh, from: *KatachiChoice, what, c: *KatachiChoice): i64`
`do = "choose_from"`

Chooses faces, edges or vertices, as `what` says, a KatachiElement, that belong to those in `from`. Of a larger thing
that is all of the smaller ones: the edges or vertices of the chosen faces, and the ends of the chosen edges. Of a
smaller one it is what is chosen all around: faces with all of their edges or vertices, and edges with both ends. `c`
is another record than `from`. An error code.

### `fn katachi_keep_looking(m: *KatachiMesh, c: *KatachiChoice, x: f64, y: f64, z: f64, degrees: f64): i64`
`do = "keep_looking"`

Keeps the faces that look in the direction (x, y, z), or off it by `degrees` at most. Faces without an area look
nowhere, so they go. An error code.

### `fn katachi_keep_running(m: *KatachiMesh, c: *KatachiChoice, x: f64, y: f64, z: f64, degrees: f64): i64`
`do = "keep_running"`

Keeps the edges that run along the direction (x, y, z), to either side, or off it by `degrees` at most. An error code.

### `fn katachi_keep_bent(m: *KatachiMesh, c: *KatachiChoice, low: f64, high: f64): i64`
`do = "keep_bent"`

Keeps the edges at which the surface bends by `low` to `high` degrees: 0 is flat, 90 the edge of a box, and below 0
are inner corners. Edges that don't have two faces go. An error code.

### `fn katachi_keep_open(m: *KatachiMesh, c: *KatachiChoice): i64`
`do = "keep_open"`

Keeps the edges that only one face has: the rims of holes. An error code.

### `fn katachi_keep_within(m: *KatachiMesh, c: *KatachiChoice, low: *f64, high: *f64): i64`
`do = "keep_within"`

Keeps the faces, edges or vertices whose middle lies in the box from `low` to `high`, 3 f64 each, or on its sides,
where a thousand-millionth of the largest of these numbers is no matter. An error code.

### `fn katachi_keep_farthest(m: *KatachiMesh, c: *KatachiChoice, x: f64, y: f64, z: f64): i64`
`do = "keep_farthest"`

Keeps the faces, edges or vertices whose middle lies farthest in the direction (x, y, z): the topmost for (0, 1, 0),
whatever the height is. All that lie as far, but for a thousand-millionth of the largest place, stay. An error code.

### `fn katachi_choice_without(m: *KatachiMesh, c: *KatachiChoice, other: *KatachiChoice): i64`
`do = "choice_without"`

Takes out of `c` what is in `other`, a choice of the same kind and part. An error code.

### `fn katachi_choice_with(m: *KatachiMesh, c: *KatachiChoice, other: *KatachiChoice): i64`
`do = "choice_with"`

Adds to `c` what is in `other`, a choice of the same kind and part. An error code, and then `c` is as it was.

### `fn katachi_choice_grow(m: *KatachiMesh, c: *KatachiChoice, times): i64`
`do = "choice_grow"`

Takes what lies around the chosen ones into the choice, `times` times: faces that share a corner with one of them,
edges that end where one of them does, or vertices at the other end of an edge. It ends early when nothing more is
there, so a large number takes all that hangs together. An error code.

### `fn katachi_choice_shrink(m: *KatachiMesh, c: *KatachiChoice, times): i64`
`do = "choice_shrink"`

Takes the outermost ones out of the choice, `times` times: those that touch one which isn't chosen, as above. An error
code.

### `fn katachi_paint_chosen(m: *KatachiMesh, c: *KatachiChoice, material): i64`
`do = "paint_chosen"`

Gives the chosen faces this `material`. An error code.

### `fn katachi_sharpen_chosen(m: *KatachiMesh, c: *KatachiChoice): i64`
`do = "sharpen_chosen"`

Marks the chosen edges as sharp: the light breaks there. An error code.

### `fn katachi_soften_chosen(m: *KatachiMesh, c: *KatachiChoice): i64`
`do = "soften_chosen"`

Takes the marks from the chosen edges, on both of their sides: the light flows over them, and katachi_subdivide rounds
them. An error code.

## reshape

Moving, turning and scaling what is chosen, as a hand does it in a window.

```cyrius
# What turning and scaling go by. Codes are append-only.
enum KatachiAbout {
    KATACHI_MIDDLE = 0;              # the mean of all places that are moved
    KATACHI_ORIGIN = 1;              # the origin, as for a whole part
}
```

### `fn katachi_move_chosen(m: *KatachiMesh, c: *KatachiChoice, x: f64, y: f64, z: f64): i64`
`do = "move_chosen"`

Moves the chosen faces, edges or vertices by (x, y, z) metres. What hangs on them stretches. An error code.

### `fn katachi_turn_chosen(m: *KatachiMesh, c: *KatachiChoice, about, axis, degrees: f64): i64`
`do = "turn_chosen"`

Turns them by `degrees` about an axis that runs along KATACHI_X, KATACHI_Y or KATACHI_Z: counter-clockwise for someone
the axis points at. `about` is a KatachiAbout and says through what it goes: with KATACHI_MIDDLE they stay where they
are. An error code.

### `fn katachi_scale_chosen(m: *KatachiMesh, c: *KatachiChoice, about, x: f64, y: f64, z: f64): i64`
`do = "scale_chosen"`

Makes them x, y and z times as large along the axes, seen from what `about` says, a KatachiAbout. 0 puts all of them
into one plane, which makes flat what isn't quite; less than 0 is KATACHI_ERR_SIZE. An error code.

## edit

Edits of chosen faces: pushing them out, and insetting them.

```cyrius
# What happens where chosen faces meet. Codes are append-only.
enum KatachiHow {
    KATACHI_COAT = 0;                # they stay joined, and each goes straight out: like a coat of paint
    KATACHI_BLOCK = 1;               # they stay joined and as they are, and all go the same way: like a drawer
    KATACHI_EACH = 2;                # each goes by itself, and gaps open between them: like the teeth of a gear
}
```

### `fn katachi_extrude_chosen(m: *KatachiMesh, c: *KatachiChoice, how, distance: f64, walls: *KatachiChoice): i64`
`do = "extrude_chosen"`

Pushes the faces in `c` out by `distance` metres, or in when it is below 0, and joins them to what was around them
with new faces, the walls. `how` is a KatachiHow and says what happens where chosen faces meet. `walls` is a new
record that will name the walls, to be freed with katachi_choice_drop, or 0; `c` still names the faces that were
pushed.

With KATACHI_BLOCK each block of faces that hang together goes by `distance` in the direction in which it looks on the
whole. An open surface stays open: a pushed plane is a box without an underside.

A wall gets the material of its face and the texture folded over from it. Its edges are sharp where they bend by more
than 30 degrees, unless they go around a round thing.

KATACHI_ERR_FOLD when a wall would lie on its neighbour, as when the top of a box is pushed in along the sides; when a
coat can't have the same thickness on all faces around a vertex; or when a face would turn over. An error code.

### `fn katachi_inset_chosen(m: *KatachiMesh, c: *KatachiChoice, how, width: f64, rim: *KatachiChoice): i64`
`do = "inset_chosen"`

Makes the faces in `c` smaller, `width` metres all around, and fills the rest of each with new faces, the rim. The
surface keeps its shape. With KATACHI_EACH every face gets a rim of its own; with the others there is one around all
that hang together. `rim` is a new record that will name the new faces, to be freed with katachi_choice_drop, or 0;
`c` still names the smaller ones.

The new faces get the material of the face they were cut from, and the texture stays where it was.

KATACHI_ERR_FOLD when there is no room for a rim of that width, or when faces that hang together bend so that it can't
be as wide everywhere. An error code.

## uv

Where a surface lies in its texture: projections, and fitting a face into a rectangle.

### `fn katachi_uv_fit(m: *KatachiMesh, part, left: f64, top: f64, right: f64, bottom: f64): i64`
`do = "uv_fit"`

Stretches the places of `part`, or of each part for KATACHI_ALL, so that they fill the rectangle from (left, top) to
(right, bottom). left may lie to the right of right, which mirrors them. A rectangle without width or height gives
every corner the same color. An error code.

### `fn katachi_uv_flat(m: *KatachiMesh, part, axis): i64`
`do = "uv_flat"`

Lays the texture on `part` as a slide projector would that stands far out on `axis`, on its positive side: what it
shines on fills it. Faces that look away get it mirrored. An error code.

### `fn katachi_uv_box(m: *KatachiMesh, part, size: f64): i64`
`do = "uv_box"`

Lays the texture on each face of `part` straight from the side it looks to most, `size` metres to one width of the
texture. It repeats, and the right way around on every side: for wood, stone and the like. An error code.

### `fn katachi_uv_fit_chosen(m: *KatachiMesh, c: *KatachiChoice, how, left: f64, top: f64, right: f64, bottom: f64): i64`
`do = "uv_fit_chosen"`

Stretches the places of the chosen faces so that they fill the rectangle from (left, top) to (right, bottom), as
katachi_uv_fit does. `how` is KATACHI_BLOCK for all of them together, as one picture on several faces, or KATACHI_EACH
for every face by itself. An error code.

### `fn katachi_uv_flat_chosen(m: *KatachiMesh, c: *KatachiChoice, how, axis): i64`
`do = "uv_flat_chosen"`

Lays the texture on the chosen faces along `axis`, as katachi_uv_flat does. `how` says whether they fill it together
or each by itself. An error code.

### `fn katachi_uv_box_chosen(m: *KatachiMesh, c: *KatachiChoice, size: f64): i64`
`do = "uv_box_chosen"`

Lays the texture on the chosen faces, each from the side it looks to most, `size` metres to one width of it, as
katachi_uv_box does. An error code.

### `fn katachi_uv_move_chosen(m: *KatachiMesh, c: *KatachiChoice, u: f64, v: f64): i64`
`do = "uv_move_chosen"`

Moves the places of the chosen faces in the texture by u to the right and v down, 1 being its whole width and height.
An error code.

### `fn katachi_uv_turn_chosen(m: *KatachiMesh, c: *KatachiChoice, how, degrees: f64): i64`
`do = "uv_turn_chosen"`

Turns the picture on the chosen faces by `degrees`, counter-clockwise for somebody who looks at them: so the grain of
wood runs another way. They keep their size, about the middle of all of them for a `how` of KATACHI_BLOCK, or each
about its own for KATACHI_EACH. The texture is taken as a square. An error code.

### `fn katachi_uv_scale_chosen(m: *KatachiMesh, c: *KatachiChoice, how, u: f64, v: f64): i64`
`do = "uv_scale_chosen"`

Makes the picture on the chosen faces u times as wide and v times as high, about the middle of all of them or of each.
Less than 0 mirrors it. 0 is KATACHI_ERR_SIZE. An error code.

## cut

Cutting a part along a plane.

```cyrius
# What becomes of the two sides. Codes are append-only.
enum KatachiCut {
    KATACHI_CUT_DIVIDE = 0;          # both stay: there are only edges where the plane went through
    KATACHI_CUT_OPEN = 1;            # what lies beyond the plane goes away and leaves an opening
    KATACHI_CUT_CLOSE = 2;           # the same, and a lid closes it
}
```

### `fn katachi_cut(m: *KatachiMesh, part, how, x: f64, y: f64, z: f64, distance: f64, made: *KatachiChoice): i64`
`do = "cut"`

Cuts `part` along the plane that is square to the direction (x, y, z) and stands `distance` metres from the origin
along it, or behind it when that is below 0. `how` is a KatachiCut and says what becomes of what lies beyond the
plane, on the side where the direction points.

`made` is a new record, to be freed with katachi_choice_drop, or 0. With a lid it will name the lid's faces. Without
one it will name edges: those of the opening, or with KATACHI_CUT_DIVIDE all that lie in the plane.

When nothing goes away, every face and vertex keeps its number: a face that was cut is now the piece with its first
corner, and the other pieces come last. When something does, those behind it move up. The pieces have the material,
the texture and the marks of their face. A lid is one face, or triangles when it has holes; the outline's own
rectangle fills the texture, and its material is that of a face at its edge.

KATACHI_ERR_EMPTY when nothing would be left; KATACHI_ERR_OUTLINE when a face crosses itself, or an opening can't be
closed: a lid needs an edge all around; KATACHI_ERR_FLAT when a lid would have no area; and KATACHI_ERR_FOLD when a
face is so twisted that a piece of it would turn over. An error code.

## open

Deleting chosen faces, and closing openings.

### `fn katachi_delete_chosen(m: *KatachiMesh, c: *KatachiChoice, made: *KatachiChoice): i64`
`do = "delete_chosen"`

Deletes the chosen faces, or all faces that have a chosen edge or a chosen vertex, and the vertices that no face has
then. Edges that they had marked as sharp stay so. `made` is a new record that will name the edges around the opening,
to be freed with katachi_choice_drop, or 0. `c` is used up: its numbers mean something else now.

KATACHI_ERR_EMPTY when no face would be left; katachi_delete takes a whole part away. An error code.

### `fn katachi_close_chosen(m: *KatachiMesh, c: *KatachiChoice, made: *KatachiChoice): i64`
`do = "close_chosen"`

Closes openings with new faces. `c` are chosen edges that only one face has. One of them is enough for the opening
that it belongs to: the way around is found. An opening inside of another one in the same plane, as at the end of a
pipe, becomes a hole in its lid. `made` is a new record that will name the lids, to be freed with
katachi_choice_drop, or 0.

All numbers stay, and the new faces come last. A lid is one face, or triangles when it has holes. It has the material
of a face at its edge, its own rectangle fills the texture, and its edges are sharp where the surface bends by more
than 30 degrees.

KATACHI_ERR_OUTLINE when an edge isn't open, or there is no way around, or a lid would cross itself; KATACHI_ERR_FLAT
when it would have no area; and KATACHI_ERR_FOLD when it would be twisted too much, or lie on the back of what is
there, as for a plane. An error code.

## ring

Edges that belong together, found from one of them, and cutting along them.

### `fn katachi_choose_ring(m: *KatachiMesh, from: *KatachiChoice, c: *KatachiChoice): i64`
`do = "choose_ring"`

Chooses the ring of each chosen edge: the edge across from it in a face with four corners, the one across from that
in the next face, and so on, like the rungs of a ladder. It ends at faces with fewer or more corners and where the
surface is open. `c` is another record than `from`. An error code.

### `fn katachi_choose_row(m: *KatachiMesh, from: *KatachiChoice, c: *KatachiChoice): i64`
`do = "choose_row"`

Chooses the row of each chosen edge: the edges that go on from it end to end. Where four edges meet it goes on
straight across, along an opening from one open edge to the next, and around a lid with more than four corners along
its rim. Everywhere else it ends. `c` is another record than `from`. An error code.

### `fn katachi_divide_chosen(m: *KatachiMesh, c: *KatachiChoice, cuts, made: *KatachiChoice): i64`
`do = "divide_chosen"`

Cuts the faces along the chosen edges, which are mostly a ring: `cuts` new vertices stand evenly on each of these
edges, and where a face has two of them, lines go across it from the one to the other. Textures, light and marks go on
over the lines. A face with one of the edges gets their corners and no line, so nothing opens.

`made` is a new record that will name the lines, to move or scale them, say, or 0; free it with katachi_choice_drop.
Faces keep their numbers, each for the piece with its first corner. KATACHI_ERR_FOLD when a face has more than two of
the edges, or a line would leave it. An error code.

## split

Chosen faces as a part of their own, and chosen faces turned over.

### `fn katachi_split_chosen(m: *KatachiMesh, c: *KatachiChoice, name: cstring): i64`
`do = "split_chosen"`

Splits the chosen faces off as a part `name`, whose number it returns, or 0 when that can't be done. Their old part
has an opening there. The new one is painted and textured as before, turns about the same place, and hangs on what the
old one hangs on. Edges that were marked as sharp are so on both sides. `c` is used up: its numbers mean something
else now. KATACHI_ERR_EMPTY when nothing is chosen, or everything.

### `fn katachi_copy_chosen(m: *KatachiMesh, c: *KatachiChoice, name: cstring): i64`
`do = "copy_chosen"`

Makes a part `name` of copies of the chosen faces: its number, or 0. Everything else is as with katachi_split_chosen,
but the old part stays whole, and `c` is still good.

### `fn katachi_flip_chosen(m: *KatachiMesh, c: *KatachiChoice): i64`
`do = "flip_chosen"`

Turns the chosen faces over, so that they look the other way: all of a box for a room that is seen from within, or a
few that came in the wrong way round. Pictures on them are seen in a mirror then. Next to faces that aren't turned
over the surface has no outside any more, and katachi_check says so. The faces keep their numbers. An error code.

## bridge

Joining two openings of a part with walls: a tunnel, a handle, a sleeve between two pipes.

### `fn katachi_bridge(m: *KatachiMesh, from: *KatachiChoice, to: *KatachiChoice, made: *KatachiChoice): i64`
`do = "bridge"`

Joins two openings of a part with walls, one for each edge. `from` and `to` are each a choice of the edges around an
opening, or of the faces that close it, which go away. Both have as many edges. Of all ways to join their corners the
shortest is taken. `made` is a new record that will name the walls, to be freed with katachi_choice_drop, or 0.

Two sides of a box give a tunnel through it, and two faces that look at each other a bar between them. The walls hang
from the faces around the first opening, with their material and their texture folded over. What was round stays
round.

Without faces that go away every number stays, and the walls come last. Else those behind them move up, and `from`
and `to` are good for nothing afterwards.

KATACHI_ERR_OUTLINE when the edges are no opening, which means open edges that go around once; KATACHI_ERR_COUNT when
one has more of them than the other; KATACHI_ERR_FOLD when the openings touch, when a wall would lie on a face or be
twisted too much, or when no straight way leads out of one opening and into the other. An error code.

## bevel

Taking the edge off: a flat chamfer, or a round one of several steps.

```cyrius
# The most steps.
const KATACHI_MAX_BEVEL_STEPS = 64;
```

### `fn katachi_bevel_chosen(m: *KatachiMesh, c: *KatachiChoice, width: f64, steps, made: *KatachiChoice): i64`
`do = "bevel_chosen"`

Takes the chosen edges off: the faces beside each draw back by `width` metres, and `steps` narrow faces go from the
one to the other. With one step that is a flat chamfer, with more it is round. `made` is a new record that will name
the new faces, to be freed with katachi_choice_drop, or 0.

At its end an edge can meet two more chosen ones, in a rounded corner; one more, in a mitre; or none, where exactly
three faces meet and the third one cuts it off. All other faces and vertices keep their numbers, the new faces come
last, and `c` is used up: the edges it named are gone.

The new faces have the material of the face that names the edge, and its picture goes on over them.

KATACHI_ERR_FOLD when an edge doesn't have two faces, or an open one is at its end; when it ends in another way than
those above; when the faces have no room for the width, or can't draw back evenly; or when two edges that bend
differently meet in a round mitre. KATACHI_ERR_COUNT when there are less than 1 or more than KATACHI_MAX_BEVEL_STEPS
steps. An error code.

## subdivide

Making a coarse part finer and rounder, after Catmull and Clark.

```cyrius
# The most levels: each has four times as many faces as the one before.
const KATACHI_MAX_LEVELS = 8;
```

### `fn katachi_subdivide(m: *KatachiMesh, part, levels): i64`
`do = "subdivide"`

Makes `part` finer and rounder in `levels` steps. In each, a face with n corners becomes n faces with four, and what
isn't marked as sharp gets rounder: 1 or 2 levels for something small, 3 for what is seen up close. Sharp and open
edges stay edges and are rounded only along themselves, so soften those that are to go: katachi_soften_chosen.

The old vertices keep their numbers, and all faces get new ones: those of one face follow each other, in the order of
its corners. Material, texture and marks are those of the face.

KATACHI_ERR_COUNT for less than 1 or more than KATACHI_MAX_LEVELS levels, and KATACHI_ERR_FOLD when the middle of a
face can't be seen from all of its corners, as in a U. An error code.

## join

Taking a part away, making two parts one, and joining vertices that lie on each other.

### `fn katachi_delete(m: *KatachiMesh, part): i64`
`do = "delete"`

Takes `part` away. The other parts keep their numbers, and nothing has this one any more. What hung on it stays, and
hangs on what it hung on. An error code.

### `fn katachi_join(m: *KatachiMesh, part, other): i64`
`do = "join"`

Makes `other` a piece of `part`. Its vertices and faces come behind those that are there, with their materials, and
`other` is no part any more. What was said about `part`, such as katachi_textured, holds for all of it. Vertices of
both in the same place are still two: see katachi_weld. What hung on `other` hangs on `part`. An error code.

### `fn katachi_weld(m: *KatachiMesh, part, near: f64): i64`
`do = "weld"`

Joins the vertices of `part` that lie within `near` metres of each other, 0 for those in exactly the same place: each
becomes the first one that is so near and stays itself, and nothing else moves. This makes one surface of two that
meet, as after katachi_join, or of a side that was scaled to a line or a point.

Edges between joined vertices go away, and faces that have fewer than three corners then. Faces that come to lie on
each other back to back go away both, as where one box stands on another, and of two that look the same way the later
one. What is left keeps its order, and all marks, materials and places in the texture.

KATACHI_ERR_FOLD when a face would have one vertex twice or be twisted too much, KATACHI_ERR_FLAT when one would lose
its area, and KATACHI_ERR_EMPTY when none would be left. An error code.

## unwrap

Laying a part out flat in its texture, cut along seams, so that a picture on it is hardly stretched.

### `fn katachi_unwrap(m: *KatachiMesh, seams: *KatachiChoice, stretch: f64, size: f64, made: *KatachiChoice): i64`
`do = "unwrap"`

Lays the part of the edges in `seams` out flat in its texture, cut along them. `stretch` is how many times as long or
as short as it is a length may get there: 1.2 is a fifth, and 1 allows only what paper does. Where the seams don't
suffice for that, more edges are cut, and `made`, a new record or 0, then holds those. `size` metres are one width of
the texture. The pieces lie in a row there, the right way around, and with up where it is on the model. An error
code: KATACHI_ERR_FLAT and KATACHI_ERR_OUTLINE for a face that can't be written either.

### `fn katachi_uv_size(m: *KatachiMesh, part, face, out: *f64): i64`
How many metres of the surface one width of the texture covers, on face number `face` of `part` or on all of them for
KATACHI_ALL: 2 f64 at `out`, where and in which direction it is least and most. Both are the same where a picture
isn't stretched. Triangles that have hardly an area don't count: rounding decides what theirs would be. 1, or 0 when
there is no such face, or one has no area, on the part or in the texture.

## glb

Writes a mesh as a glTF 2.0 binary file (Khronos Group, "glTF 2.0 Specification").

```cyrius
# Numbers that every vertex of the mesh carries: `many` of them, 1 to 4, for each vertex at `data`, vertex after vertex
# in the order they were made in, part after part. `component` is glTF's: 5126 for f32, 5120 and 5121 for i8 and u8,
# 5122 and 5123 for i16 and u16. Those of one vertex have to fill whole words of 4 bytes. `name` is what the attribute
# is called in the file.
struct KatachiExtra { name; component; many; data; }
```

```cyrius
# How much a file holds.
struct KatachiSummary { parts; vertices; triangles; images; bytes; }
```

### `fn katachi_glb(m: *KatachiMesh, out: *KatachiBuf, told: *KatachiSummary): i64`
Writes `m` as a glTF binary file into `out`, a buffer of bytes that the caller has initialized and will drop. What it
holds is counted in `told`, unless that is 0. An error code; on an error `out` is empty.

### `fn katachi_glb_with(m: *KatachiMesh, out: *KatachiBuf, told: *KatachiSummary, extras: *KatachiExtra, count): i64`
The same, and every vertex carries the `count` things at `extras` into the file. They are read here and not kept. What
they mean is the caller's business, and so is a number that glTF doesn't allow for a name of its own. With JOINTS_0
among them no part has a pivot in the file or hangs on another one: the bones say where everything is.

### `fn katachi_save(m: *KatachiMesh, path: cstring, told: *KatachiSummary): i64`
Writes `m` to the file `path`. The file is replaced whole or not at all. An error code.

## table

Writes a mesh as a Cyrius source file with its triangles as integers, for a program without a glTF loader and without a depth buffer.

```cyrius
enum KatachiSide {
    KATACHI_FRONT = 1;
    KATACHI_BACK = 2;
    KATACHI_LEFT = 3;
    KATACHI_RIGHT = 4;
    KATACHI_TOP = 5;                 # nobody looks at a table from there; for katachi_place
    KATACHI_BOTTOM = 6;
}
```

```cyrius
const KATACHI_MAX_TABLE_TRIANGLES = 512;                      # the most triangles a table may have
```

```cyrius
# What a table holds: how many triangles, and the most that face the viewer at the same time.
struct KatachiTable { triangles; most; }
```

### `fn katachi_seen_from(m: *KatachiMesh, from, distance: f64, aside: f64, low: f64, high: f64): i64`
`do = "seen_from"`

Says where a table's viewer stands: on one side of the model, KATACHI_FRONT, KATACHI_BACK, KATACHI_LEFT or
KATACHI_RIGHT, `distance` from the origin, up to `aside` further left or right, and from `low` to `high` above it. An
error code.

### `fn katachi_table_units(m: *KatachiMesh, step: f64, texels): i64`
`do = "table_units"`

Sets a table's units: `step` metres to one unit, and a texture of `texels` by `texels`. Without it a unit is a
millimetre and the texture 256 wide. An error code.

### `fn katachi_instead(m: *KatachiMesh, part, other): i64`
`do = "instead"`

Says that `part` is shown in place of `other` and never with it, like two poses of a figure. A table has both, and
they may lie in each other. An error code.

### `fn katachi_table(m: *KatachiMesh, title: cstring, out: *KatachiBuf, told: *KatachiTable): i64`
Writes `m` as a table into `out`, a buffer of bytes that the caller has initialized and will drop. `title` begins the
names in it. What it holds is counted in `told`, unless that is 0. An error code; on an error `out` is empty.

### `fn katachi_save_table(m: *KatachiMesh, title: cstring, path: cstring, told: *KatachiTable): i64`
Writes `m` as a table to the file `path`. The file is replaced whole or not at all. An error code.

## check

Finds what is wrong with a finished model, by name and place.

```cyrius
# The names are for programs and never change; codes are append-only.
enum KatachiProblemKind {
    KATACHI_OPEN_EDGE = 1;
    KATACHI_FLIPPED_FACE = 2;
    KATACHI_SHARED_EDGE = 3;
    KATACHI_FLAT_FACE = 4;
    KATACHI_NO_UV = 5;
    KATACHI_UV_OVERLAP = 6;
    KATACHI_TOO_MANY_TRIANGLES = 7;
    KATACHI_BAD_NUMBER = 8;
    KATACHI_REFUSED = 9;
    KATACHI_SELF_OVERLAP = 10;
    KATACHI_THIN_PART = 11;
    KATACHI_TOO_LARGE = 12;          # only from the tool: katachi check FILE --for kiran
}
```

```cyrius
# part: from 1, or 0; face: its number in the part, or -1; error: for KATACHI_BAD_NUMBER and KATACHI_REFUSED the
# mesh's; about: a text that says more, or 0. For these two it is katachi_error_about's, which the mesh keeps.
struct KatachiProblem { kind; part; face; x: f64; y: f64; z: f64; error; about; }
```

```cyrius
# list: the problems, at most KATACHI_MAX_KEPT of each kind. counts: how many there are of each, by code. triangles:
# those that count against the budget.
struct KatachiReport { list: KatachiBuf; counts: KatachiBuf; triangles; }
```

```cyrius
const KATACHI_MAX_KEPT = 100;
```

### `fn katachi_report_drop(r: *KatachiReport): i64`
Frees what `r` holds.

### `fn katachi_problems(r: *KatachiReport, kind): i64`
How many problems were found: of `kind`, or of every kind for KATACHI_ALL.

### `fn katachi_problems_kept(r: *KatachiReport): i64`
How many problems are in the list.

### `fn katachi_problem(r: *KatachiReport, i): *KatachiProblem`
Number `i` of the problems in the list, from 0, or 0 when there is none.

### `fn katachi_problem_name(kind): cstring`
The fixed name of a kind of problem.

### `fn katachi_problem_text(kind): cstring`
What a kind of problem means, in lower case and without a full stop.

### `fn katachi_budget(m: *KatachiMesh, triangles): i64`
`do = "budget"`

The most triangles the model may have. When it says where it is seen from (katachi_seen_from), those count that face
the viewer at the same time.

### `fn katachi_textured(m: *KatachiMesh, part, once): i64`
`do = "textured"`

Says that `part` has a texture, so that each of its faces needs a place there. `once` is 1 when no two faces of the
parts with that material may lie on the same place, as for baked light.

### `fn katachi_check(m: *KatachiMesh, r: *KatachiReport): i64`
Checks `m` and fills `r`, to be freed with katachi_report_drop: KATACHI_ERR_NONE, whatever it found, or
KATACHI_ERR_MEMORY. What the mesh refuses to write is among the problems, and is its error afterwards.

## pack

Putting the pieces of a texture side by side into one picture, so that none lies on another.

```cyrius
# How the pieces may lie. Codes are append-only.
enum KatachiPacked {
    KATACHI_UPRIGHT = 0;             # as they are: what was up stays up
    KATACHI_TURNED = 1;              # by quarter turns where that saves room
}
```

```cyrius
const KATACHI_MAX_TEXELS = 16384;
```

### `fn katachi_pack(m: *KatachiMesh, material, how, texels, gap): i64`
`do = "pack"`

Puts all pieces of the texture that `material` has, or of every material for KATACHI_ALL, side by side into one
picture of `texels` by `texels`, with `gap` texels between them and to its rim. All get the same scale, the largest
that is found. `how` is KATACHI_UPRIGHT or KATACHI_TURNED. An error code: KATACHI_ERR_ROOM when there are too many
pieces for so few texels.

## reduce

The same shape with fewer triangles, for a level of detail farther away.

### `fn katachi_reduce(m: *KatachiMesh, part, triangles, error: f64): i64`
`do = "reduce"`

Takes triangles away from `part`, or from all parts together for KATACHI_ALL, until `triangles` are left, or until
the next one would move some place on the surface by more than about `error` metres; 0 takes only what changes
nothing. Its vertices are some of those it had. A choice from before means nothing afterwards. An error code:
KATACHI_ERR_FLAT and KATACHI_ERR_OUTLINE for a face that can't be written either.

## bake

Light that is worked out once and kept at the corners, for programs that have none.

```cyrius
const KATACHI_MAX_RAYS = 4096;
```

### `fn katachi_light_sky(m: *KatachiMesh, part, bright: f64, far: f64, rays): i64`
`do = "light_sky"`

Lights the corners of `part`, or of all parts for KATACHI_ALL, by an even sky: `bright` where nothing is in the way,
and less by what is nearer than `far` metres. Everything in the model is in the way of light. `rays` is how many
directions are looked in from each corner: 64 is rough, 1024 is good. An error code.

### `fn katachi_light_sun(m: *KatachiMesh, part, bright: f64, x: f64, y: f64, z: f64): i64`
`do = "light_sun"`

Lights the corners of `part`, or of all parts for KATACHI_ALL, by a sun that stands in the direction (x, y, z):
`bright` where it shines straight on, less where it comes in slanting, and nothing where a part of the model is in
between. An error code.

### `fn katachi_face_light(m: *KatachiMesh, part, face, corner): f64`
How bright corner `corner` of the face is, from 0 to 1: 1 when no light has been worked out for it, or -1 when there
is no such corner.

## walls

Two mistakes that no edge shows: a surface that passes through itself, and a wall that is too thin.

### `fn katachi_apart(m: *KatachiMesh, part): i64`
`do = "apart"`

Says that nothing may be in `part` or pass through it, or for KATACHI_ALL in any part: `check` looks for that then. An
error code.

### `fn katachi_thinnest(m: *KatachiMesh, part, least: f64): i64`
`do = "thinnest"`

Says that no wall of `part`, or of any part for KATACHI_ALL, may be thinner than `least` metres. An error code.

## show

What a window needs of a mesh: triangles that are ready to draw, and to be asked what is under the mouse (src/pick.cyr).

```cyrius
const KATACHI_SHOW_VERTEX = 48;                      # bytes: position 3 f32, normal 3, place in the texture 2, color 4
```

```cyrius
# A stretch of a part's indices that has one material.
struct KatachiShowRun { material; first; count; }
```

```cyrius
# A part. stamp: another number after each change. vertices: one for each corner, KATACHI_SHOW_VERTEX bytes; the color
# is the light at the corner as a grey, for what glTF calls COLOR_0. indices: u32, three for each triangle, material by
# material. The `len` of these two is how many bytes they are, as the GPU wants it; katachi_show_vertices and
# katachi_show_indices say how many there are. runs: KatachiShowRun. where: a word for each face, where its triangles
# begin among the indices. low, high: the box around it, 3 f64 each.
#
# The rest is the library's own. was_: the part as it was in the mesh when this was made, with first_vertex and
# first_corner. up: for each corner the one that stands for all that share its normal. cut: three corners for each
# triangle, face by face. normals: 3 f64 for each face. For picking, made when somebody first asks (src/pick.cyr): ready
# is 1 then; place, 9 f64 for each triangle; owner, its face; order, the triangles, box by box; and boxes, _KatachiBox.
struct KatachiShowPart {
    stamp; vertices: KatachiBuf; indices: KatachiBuf; runs: KatachiBuf; where: KatachiBuf; low: f64[3]; high: f64[3];
    was_vertices: KatachiBuf; was_corners: KatachiBuf; was_faces: KatachiBuf; first_vertex; first_corner;
    up: KatachiBuf; cut: KatachiBuf; normals: KatachiBuf;
    ready; place: KatachiBuf; owner: KatachiBuf; order: KatachiBuf; boxes: KatachiBuf;
}
```

```cyrius
# parts: KatachiShowPart. stamp: the last one given. low, high: the box around all of it, 3 f64 each, or all 0 when
# there is nothing.
struct KatachiShow { parts: KatachiBuf; stamp; low: f64[3]; high: f64[3]; }
```

### `fn katachi_show_low(w: *KatachiShow): *f64`
The low corner of the box around everything, 3 f64.

### `fn katachi_show_high(w: *KatachiShow): *f64`
Its high corner.

### `fn katachi_show_part_low(q: *KatachiShowPart): *f64`
The low corner of the box around a part.

### `fn katachi_show_part_high(q: *KatachiShowPart): *f64`
Its high corner.

### `fn katachi_show_init(w: *KatachiShow): i64`
Makes `w` show nothing. Call it on a new record before anything else.

### `fn katachi_show_parts(w: *KatachiShow): i64`
How many parts there are.

### `fn katachi_show_part(w: *KatachiShow, i): *KatachiShowPart`
Part `i`, from 1 as in the mesh, or 0.

### `fn katachi_show_vertices(q: *KatachiShowPart): i64`
How many vertices a part has.

### `fn katachi_show_indices(q: *KatachiShowPart): i64`
How many indices.

### `fn katachi_show_runs(q: *KatachiShowPart): i64`
How many stretches of one material.

### `fn katachi_show_run(q: *KatachiShowPart, i): *KatachiShowRun`
Stretch `i` of them, from 0, or 0.

### `fn katachi_show_face(w: *KatachiShow, part, face): (i64, i64)`
Where the triangles of face `face` of part `part` begin among the part's indices, and how many indices they are: for
drawing what is marked. (-1, 0) when there is no such face.

### `fn katachi_show_drop(w: *KatachiShow): i64`
Frees what `w` holds and makes it show nothing.

### `fn katachi_show(m: *KatachiMesh, w: *KatachiShow): i64`
Brings `w` up to date with the mesh: KATACHI_ERR_NONE, or KATACHI_ERR_MEMORY, which the mesh doesn't note, and then
nothing is shown. A mesh with an error is shown as far as it was made.

## pick

What a line of sight meets first: the face, the edge or the vertex under the mouse.

```cyrius
# A line of sight. eye: where it begins, and way: where it goes, with the length 1, 3 f64 each. across and up: two
# directions square to it and to each other. wide: how far an edge or a vertex may lie beside it where it begins, and
# spread: how much farther with each metre, both in metres.
#
# An eye in one point has a `wide` of 0. A view in which all lines of sight are parallel has a `spread` of 0.
struct KatachiSight { eye: f64[3]; way: f64[3]; across: f64[3]; up: f64[3]; wide: f64; spread: f64; }
```

```cyrius
# What a line of sight meets. what: a KatachiElement. part, and face in it: the first one that has the edge or the
# vertex, where that is asked for. corner: the corner of the face where the edge starts, or that has the vertex; -1 for
# a face. vertex: the number of the vertex in its part, or -1. at: the place on the face or the edge, 3 f64. far: how
# far from the eye that is along the line. off: how far beside the line, from 0 in the middle of the circle to 1 at its
# rim. behind: 1 when it is a face and seen from its back. u, v: where on the texture a face was hit, as
# katachi_face_uv has it, for a program that paints there.
struct KatachiHit {
    what; part; face; corner; vertex; behind; at: f64[3]; far: f64; off: f64; u: f64; v: f64;
}
```

### `fn katachi_sight(s: *KatachiSight, eye: *f64, way: *f64, wide: f64, spread: f64): i64`
Makes `s` the line of sight from `eye` in the direction `way`, 3 f64 each, the second of any length. An
error code: KATACHI_ERR_SIZE when these are no place and no direction, or `wide` or `spread` is below 0. With both of
them 0 only faces can be hit.

### `fn katachi_pick(w: *KatachiShow, s: *KatachiSight, what, hit: *KatachiHit): i64`
What the line of sight meets first of the kind `what`, a KatachiElement, at `hit`: 1, or 0 when it is nothing, or
there was no memory to look for it.

## params

A model's parameters: named numbers with a range, a default and a line of help.

```cyrius
# A parameter. whole: 1 when it only takes whole numbers. value: where it stands, and initial, where it stood at first.
struct KatachiParam { name; help; whole; value: f64; initial: f64; low: f64; high: f64; }
```

```cyrius
# The parameters of a model. missing: a name that was asked for and never declared, or 0.
struct KatachiParams { list: KatachiBuf; error; missing; }
```

### `fn katachi_params_init(p: *KatachiParams): i64`
Makes `p` an empty list. Call it on a new record before anything else.

### `fn katachi_params_drop(p: *KatachiParams): i64`
Frees what `p` holds and makes it empty. Names and help are the caller's own texts and stay.

### `fn katachi_params_count(p: *KatachiParams): i64`
How many parameters there are.

### `fn katachi_param_at(p: *KatachiParams, i): *KatachiParam`
Parameter `i`, from 0, or 0 when there is none: its name, its range and where it stands, for whoever shows them all.
It may be read, and holds until another one is declared. katachi_param_set changes it.

### `fn katachi_params_error(p: *KatachiParams): i64`
The first thing that went wrong with the list, or KATACHI_ERR_NONE.

### `fn katachi_number(p: *KatachiParams, name: cstring, initial: f64, low: f64, high: f64, help: cstring): i64`
Declares a number: its name (letters, digits, _ and -), its default, and the smallest and largest it may be. An error
code.

### `fn katachi_whole(p: *KatachiParams, name: cstring, initial, low, high, help: cstring): i64`
Declares a whole number, such as a count of legs. An error code.

### `fn katachi_param(p: *KatachiParams, name: cstring): f64`
The value of parameter `name`. One that was never declared gives 0 and is an error of the list.

### `fn katachi_param_whole(p: *KatachiParams, name: cstring): i64`
The same as an integer, for a parameter declared with katachi_whole.

### `fn katachi_param_set(p: *KatachiParams, text: cstring): i64`
Sets a parameter from the text "name=value". An error code; on an error the list is as it was, and not in error
itself: the text came from outside.

## run

The commands that every model has. A model's program ends with

### `fn katachi_main(title: cstring, declare, build): i64`
Runs the model called `title`: the exit code. `declare` and `build` are the addresses of its two functions; the first
may be 0.

## field

Solids: shapes that are joined, cut and blended before there is any mesh.

```cyrius
const KATACHI_MAX_SOLIDS = 4096;                     # in one record
```

```cyrius
# stale: 1 when something was moved since the bounds were worked out.
struct KatachiSolids { nodes: KatachiBuf; frames: KatachiBuf; lines: KatachiBuf; error; stale; }
```

### `fn katachi_solids_init(s: *KatachiSolids): i64`
Makes `s` an empty record. Call it on a new one before anything else.

### `fn katachi_solids_drop(s: *KatachiSolids): i64`
Frees what `s` holds and makes it empty, its error gone.

### `fn katachi_solids_error(s: *KatachiSolids): i64`
The first thing that went wrong, or KATACHI_ERR_NONE.

### `fn katachi_solid_sphere(s: *KatachiSolids, radius: f64): i64`
`do = "solid_sphere"`

A ball around the origin: its number, or 0, as for everything here.

### `fn katachi_solid_box(s: *KatachiSolids, width: f64, height: f64, depth: f64): i64`
`do = "solid_box"`

A box around the origin. Its number, or 0.

### `fn katachi_solid_capsule(s: *KatachiSolids, radius: f64, length: f64): i64`
`do = "solid_capsule"`

A rod along Y with half a ball at each end, `length` long with both of them. Its number, or 0.

### `fn katachi_solid_torus(s: *KatachiSolids, radius: f64, tube: f64): i64`
`do = "solid_torus"`

A ring around Y: `radius` is that of the middle of its tube, and `tube` the tube's own. Its number, or 0.

### `fn katachi_solid_extrude(s: *KatachiSolids, outline: *KatachiPath, depth: f64): i64`
`do = "solid_extrude"`

The outline as a plate `depth` thick, half of it before and half behind the X–Y plane. Its number, or 0.

### `fn katachi_solid_lathe(s: *KatachiSolids, outline: *KatachiPath): i64`
`do = "solid_lathe"`

What the outline becomes when it is turned around Y. It lies at X = 0 or to the right of it. Its number, or 0.

### `fn katachi_solid_cone(s: *KatachiSolids, bottom: f64, top: f64, height: f64): i64`
`do = "solid_cone"`

A cone along Y around the origin, or what is left of one: `bottom` and `top` are its radii, and one of them may be 0.
Its number, or 0.

### `fn katachi_solid_cylinder(s: *KatachiSolids, radius: f64, height: f64): i64`
`do = "solid_cylinder"`

A cylinder along Y around the origin. Its number, or 0.

### `fn katachi_solid_join(s: *KatachiSolids, a, b, soft: f64): i64`
`do = "solid_join"`

`a` and `b` as one. With `soft` above 0 they flow into each other: where they meet the blend begins `soft` metres
before the edge, and adds up to a quarter of that. Its number, or 0.

### `fn katachi_solid_cut(s: *KatachiSolids, a, b, soft: f64): i64`
`do = "solid_cut"`

`a` without what is in `b`. `soft` takes the edge off that comes of it. Its number, or 0.

### `fn katachi_solid_common(s: *KatachiSolids, a, b, soft: f64): i64`
`do = "solid_common"`

What is in `a` and in `b`. `soft` takes the edge off that comes of it. Its number, or 0.

### `fn katachi_solid_grow(s: *KatachiSolids, solid, by: f64): i64`
`do = "solid_grow"`

`solid` with everything that is nearer than `by` metres: its edges become round. Less than 0 takes as much away, and
edges stay sharp. For shapes and what was joined of them that is exact. After a cut its sharp edges stay sharp. Its
number, or 0.

### `fn katachi_solid_hollow(s: *KatachiSolids, solid, wall: f64): i64`
`do = "solid_hollow"`

Only the outermost `wall` metres of `solid`. There is no way in before something cuts it open. Its number, or 0.

### `fn katachi_solid_move(s: *KatachiSolids, solid, x: f64, y: f64, z: f64): i64`
`do = "solid_move"`

Moves `solid` and all that it is made of. An error code, as for the following.

### `fn katachi_solid_turn(s: *KatachiSolids, solid, axis, degrees: f64): i64`
`do = "solid_turn"`

Turns it by `degrees` about an axis through the origin, KATACHI_X, KATACHI_Y or KATACHI_Z: counter-clockwise for
someone the axis points at. An error code.

### `fn katachi_solid_scale(s: *KatachiSolids, solid, times: f64): i64`
`do = "solid_scale"`

Makes it `times` as large, from the origin. An error code.

### `fn katachi_solid_paint(s: *KatachiSolids, solid, material): i64`
`do = "solid_paint"`

Gives every shape that it is made of `material`, one of the mesh it will become part of. A face has that of the shape
whose surface it lies on; in a blend, of the nearer one. 0 is for none. An error code.

### `fn katachi_solid_copy(s: *KatachiSolids, solid): i64`
`do = "solid_copy"`

Another one like it, in the same place: its number, or 0.

## distance

How far a place in space is from a solid, less than 0 inside, and what decides about it there.

### `fn katachi_solid_distance(s: *KatachiSolids, solid, x: f64, y: f64, z: f64): f64`
How far (x, y, z) is from `solid`, less than 0 inside of it. For shapes, and what is joined of them outside, that is
the exact distance; for the rest it is no more than that. When there is no such solid, it is as far away as can be.

## mesher

Turning a solid into a part with faces.

```cyrius
const KATACHI_MAX_CELLS = 1024;                      # along the longest side of a solid
```

### `fn katachi_solid_mesh(m: *KatachiMesh, name: cstring, s: *KatachiSolids, solid, cell: f64): i64`
`do = "solid_mesh"`

Makes `solid`, one of `s`, a new part, where it stands: its number, or 0. `cell` is how large the cells are in metres.
What is at least twice as thick holds together; what is thinner can break up or be missed. KATACHI_ERR_COUNT when
there would be more than KATACHI_MAX_CELLS along one side, and KATACHI_ERR_SOLID when there is no such solid, or
nothing is left of it.

## calls

The library's calls as a table: what each is named, what it takes, and what kind of thing each of that is. Steps (src/step.cyr) are checked, run, saved and written as a program by it, and a frontend can build a panel for any of them.

```cyrius
# What an argument is. Codes are append-only.
enum KatachiArgKind {
    KATACHI_ARG_NONE = 0;
    KATACHI_ARG_NUMBER = 1;
    KATACHI_ARG_WHOLE = 2;
    KATACHI_ARG_YES = 3;                             # true or false
    KATACHI_ARG_COLOR = 4;                           # 0xRRGGBB
    KATACHI_ARG_FILE = 5;
    KATACHI_ARG_WORD = 6;                            # one of a few
    KATACHI_ARG_NUMBERS = 7;
    KATACHI_ARG_WHOLES = 8;
    KATACHI_ARG_PATHS = 9;
    KATACHI_ARG_PART = 10;                           # from here to KATACHI_ARG_SOLID, the name of a thing
    KATACHI_ARG_MATERIAL = 11;
    KATACHI_ARG_CHOICE = 12;
    KATACHI_ARG_PATH = 13;
    KATACHI_ARG_SOLID = 14;
    KATACHI_ARG_TEXT = 15;                           # for people
    _KATACHI_ARG_MESH = 101;                         # and these three aren't in a step
    _KATACHI_ARG_SOLIDS = 102;
    _KATACHI_ARG_MANY = 103;
}
```

```cyrius
# An argument. key: what it is called, in up to 15 letters. makes: 1 when it names something new, given: 0 when the
# function doesn't get that name. needed: 0 when the step may leave it out; then `initial` is meant, if there is one.
# words: where its words are described, and base, the number of the first. many: how many numbers there have to be, or
# 0.
struct KatachiArg { kind; makes; given; needed; has_initial; initial; words; base; many; key: u8[16]; }
```

### `fn katachi_calls(): i64`
How many calls there are. Fills the table at the first time.

### `fn katachi_call_name(i): cstring`
The name of call `i`, from 0, without katachi_ before it, or 0.

### `fn katachi_call_find(name: cstring): i64`
The number of the call named `name`, or -1.

### `fn katachi_call_args(i): i64`
How many arguments a step with call `i` can have, or -1.

### `fn katachi_call_arg(i, k, a: *KatachiArg): i64`
Argument `k`, from 0, of call `i`, at `a`: 1, or 0 when there is none.

### `fn katachi_arg_word(a: *KatachiArg, n, out): i64`
Word `n` of an argument that is one of a few, from 0, at `out`, which has room for 16 bytes: 1, or 0 when there is
none.

## formula

Numbers that are worked out from the sliders, such as "width / 2 - 0.01", by abaco.

### `fn katachi_formula(p: *KatachiParams, text: cstring): f64`
The value of the formula `text` with the parameters of a model, such as katachi_formula(p, "width / 2 - 0.01"). One
that can't be worked out gives 0 and is an error of the list. The text has to stay.

### `fn katachi_formula_whole(p: *KatachiParams, text: cstring): i64`
The same as an integer. One that isn't a whole number is an error of the list, too.

## step

A model as a list of steps: each is one call of the library, with its arguments as texts.

```cyrius
# A step. call: its number among the calls. off: a formula, or 0: the step is left out when that isn't 0. note: a text
# for whoever reads the list, or 0. args: for each argument of the call its text, or 0. All texts are the step's own.
struct KatachiStep { call; off; note; args; }
```

```cyrius
# A list. title: what the model is called, or 0. sliders: its parameters. error: the first thing that went wrong when it
# was read or run, at: in which step, or -1, key: at which argument of it, or -1, line: in which line of the file, or 0,
# and about: what it is about, a text of the list's own, or 0. why: more about a formula, by abaco's number. stale: the
# first step that has changed since the list was played last (src/live.cyr).
struct KatachiSteps { steps: KatachiBuf; sliders: KatachiParams; title; error; at; key; line; about; why; stale; }
```

```cyrius
const KATACHI_MAX_LIST_STEPS = 65536;
```

```cyrius
const KATACHI_MAX_SLIDERS = 4096;
```

### `fn katachi_steps_sliders(s: *KatachiSteps): *KatachiParams`
The sliders of a list, as the parameters of a model: katachi_param_set and katachi_param work on them.

### `fn katachi_step_init(a: *KatachiStep, name: cstring): i64`
Makes the new record `a` a step of the call `name`, with none of its arguments yet: an error code. It is to be dropped
or given to a list.

### `fn katachi_step_drop(a: *KatachiStep): i64`
Frees what the step holds.

### `fn katachi_step_copy(a: *KatachiStep, to: *KatachiStep): i64`
Makes the new record `to` a step like `a`: an error code.

### `fn katachi_step_set(a: *KatachiStep, key: cstring, text: cstring): i64`
Sets the argument `key` of the step: a number or a formula, a name, a word such as "coat" or "y", "true", or a list
with commas. 0 takes it away again. An error code: KATACHI_ERR_STEP when the call has no such argument, or it can't
be that. Two more keys work for each call: "off", a formula, leaves the step out when it isn't 0, and "note" is a
text for whoever reads it.

### `fn katachi_step_get(a: *KatachiStep, key: cstring): cstring`
The argument `key` of the step as it was set, or 0.

### `fn katachi_steps_init(s: *KatachiSteps): i64`
Makes `s` an empty list. Call it on a new record before anything else.

### `fn katachi_steps_drop(s: *KatachiSteps): i64`
Frees what the list holds and makes it empty.

### `fn katachi_steps_count(s: *KatachiSteps): i64`
How many steps there are.

### `fn katachi_steps_step(s: *KatachiSteps, i): *KatachiStep`
Step `i`, from 0, which the list keeps, or 0. It may be read; katachi_change_set changes it so that it can be
taken back.

### `fn katachi_steps_add(s: *KatachiSteps, a: *KatachiStep): i64`
Adds the step at the end of the list, which has it from then on. An error code, and then `a` is dropped.

### `fn katachi_steps_title(s: *KatachiSteps, title: cstring): i64`
Names the model: an error code. 0 takes the name away.

### `fn katachi_steps_slider(s: *KatachiSteps, name: cstring, value: f64, low: f64, high: f64, whole, help: cstring): i64`
Adds a slider at the end: `value` is where it stands, from `low` to `high`, `whole` is 1 for one that has only whole
numbers, and `help` says what it is for, or is 0. The texts are copied. An error code: KATACHI_ERR_NAME for a name
that formulas can't have, KATACHI_ERR_PARAM_TWICE for one that is there, or a value outside its range, and
KATACHI_ERR_COUNT when there are KATACHI_MAX_SLIDERS of them.

### `fn katachi_steps_error(s: *KatachiSteps): i64`
The first thing that went wrong when the list was read or run last, or KATACHI_ERR_NONE.

### `fn katachi_steps_error_step(s: *KatachiSteps): i64`
In which step that was, or -1.

### `fn katachi_steps_explain(s: *KatachiSteps, out: *KatachiBuf): i64`
Says at the end of `out` what went wrong and where, such as "step 4, bevel_chosen, width: the formula can't be worked
out: widht (there is no slider with this name)". Steps are counted from 1 there. After the
text there is a 0 that `out` doesn't count, so that out.ptr can be used as it is. An error code: only
KATACHI_ERR_MEMORY can happen.

## play

Runs a list of steps: every step is one call of the library, and the mesh is what a program with the same calls would have made, to the last byte.

### `fn katachi_steps_run(s: *KatachiSteps, m: *KatachiMesh, p: *KatachiParams): i64`
Runs the list on the mesh `m`, which may have parts already: steps can use them by their names. `p` are the parameters
of the program around it, or 0. A formula finds a name there first, and among the list's own sliders after that. An
error code; the list then says more (katachi_steps_explain), and the mesh notes it as well.

## stepfile

Lists of steps as files, in CYML or in TOML. Both have the same in them, and bayan reads both.

```cyrius
enum KatachiStepsFormat {
    KATACHI_CYML = 0;
    KATACHI_TOML = 1;
}
```

### `fn katachi_steps_read(s: *KatachiSteps, text, len, format): i64`
Reads a list from the `len` bytes at `text`, which are in `format`, into `s`: what it had goes. An error code; then
the list is empty, but it still can explain (katachi_steps_explain) what is wrong with the file and where. `text`
isn't needed afterwards.

### `fn katachi_steps_format(path: cstring): i64`
The format of the file `path` by the end of its name: KATACHI_CYML, KATACHI_TOML, or -1.

### `fn katachi_steps_load(s: *KatachiSteps, path: cstring): i64`
Reads a list from the file `path`, whose name ends with .cyml or .toml, as katachi_steps_read does. An error code.

### `fn katachi_steps_file(m: *KatachiMesh, p: *KatachiParams, path: cstring): i64`
Runs the list in the file `path` on the mesh, in a program that makes a model: what somebody has made with a mouse on
top of what the program made. `p` are the program's parameters, which formulas in the list can use, or 0. An error
code, which the mesh notes.

### `fn katachi_steps_write(s: *KatachiSteps, format, out: *KatachiBuf): i64`
Writes the list in `format` at the end of `out`: an error code, KATACHI_ERR_MEMORY or KATACHI_ERR_STEPS_FILE for a
format that there isn't. What is read from it is the same list.

### `fn katachi_steps_save(s: *KatachiSteps, path: cstring): i64`
Writes the list into the file `path`, whose name ends with .cyml or .toml: an error code. The file is replaced as a
whole or not at all.

## change

Changes of a list of steps that can be taken back, one by one.

```cyrius
# What a change is about, for a menu.
enum KatachiChangeKind {
    KATACHI_CHANGE_INSERT = 1;
    KATACHI_CHANGE_REMOVE = 2;
    KATACHI_CHANGE_SET = 3;
    KATACHI_CHANGE_MOVE = 4;
    KATACHI_CHANGE_SLIDER = 5;                       # where it stands
    KATACHI_CHANGE_SLIDER_ADD = 6;
    KATACHI_CHANGE_SLIDER_REMOVE = 7;
}
```

```cyrius
# at: where in the list the change begins, and many: how many it takes from there. held: what comes in their place,
# steps or sliders. about: what it says for the menu.
struct KatachiChange { kind; at; many; held: KatachiBuf; about: KatachiBuf; }
```

### `fn katachi_change_drop(c: *KatachiChange): i64`
Frees what the change holds: what would have come, or what it took away.

### `fn katachi_change_keep(c: *KatachiChange): *KatachiChange`
Puts the change on the freelist and empties `c`: its address there, for who keeps many of them, or 0, and then `c` is
as it was. katachi_change_free gives it back.

### `fn katachi_change_free(c: *KatachiChange): i64`
Frees a change that katachi_change_keep has kept.

### `fn katachi_change_about(c: *KatachiChange): cstring`
What the change does, for a menu: "set radius of cylinder".

### `fn katachi_change_apply(c: *KatachiChange, s: *KatachiSteps): i64`
Applies the change to the list: an error code, and then nothing changed. The list has to be as it was when the change
was made, but for others that have been applied and taken back since.

### `fn katachi_change_reverse(c: *KatachiChange, s: *KatachiSteps): i64`
Takes the change back: an error code, and then nothing changed. What was applied last has to be taken back first.

### `fn katachi_change_insert(c: *KatachiChange, s: *KatachiSteps, at, a: *KatachiStep): i64`
A change that puts the step `a` before step `at`, or at the end when that is how many there are. It has the step from
then on. An error code, and then the step is dropped.

### `fn katachi_change_remove(c: *KatachiChange, s: *KatachiSteps, at, n): i64`
A change that takes `n` steps away from step `at` on. An error code.

### `fn katachi_change_set(c: *KatachiChange, s: *KatachiSteps, at, key: cstring, text: cstring): i64`
A change that sets the argument `key` of step `at` to `text`, as katachi_step_set does. An error code.

### `fn katachi_change_move(c: *KatachiChange, s: *KatachiSteps, from, to): i64`
A change that puts step `from` where step `to` is now, and those in between one place on. An error code.

### `fn katachi_change_slider(c: *KatachiChange, s: *KatachiSteps, name: cstring, value: f64): i64`
A change that moves the slider `name` to `value`. An error code: KATACHI_ERR_PARAM_UNKNOWN, KATACHI_ERR_PARAM_RANGE,
or KATACHI_ERR_PARAM_VALUE for one of whole numbers.

### `fn katachi_change_slider_add(c: *KatachiChange, s: *KatachiSteps, name: cstring, value: f64, low: f64, high: f64, whole, help: cstring): i64`
A change that adds a slider, as katachi_steps_slider does. An error code.

### `fn katachi_change_slider_remove(c: *KatachiChange, s: *KatachiSteps, name: cstring): i64`
A change that takes the slider `name` away. Formulas that use it can't be worked out then. An error code.

## live

A list of steps whose mesh is kept up to date: after a change only the steps from there on are run again.

```cyrius
# steps: the list. now: how things stand, now.at being the first step that isn't in it, or -1 when the last run failed
# and it can't be gone on from. kept: _KatachiState, with growing `at`. sliders: where they stood at the last update, by
# name. from: where the last update began.
struct KatachiLive { steps: *KatachiSteps; now: _KatachiState; kept: KatachiBuf; sliders: KatachiParams; from; folder; }
```

### `fn katachi_live_init(l: *KatachiLive, s: *KatachiSteps): i64`
Makes the new record `l` follow the list `s`, which has to stay as long as it does. Nothing is run before
katachi_live_update.

### `fn katachi_live_drop(l: *KatachiLive): i64`
Frees what `l` holds, its mesh included. The list stays.

### `fn katachi_live_mesh(l: *KatachiLive): *KatachiMesh`
The mesh as of the last update. It belongs to `l`: it may be read, shown and written, and not changed.

### `fn katachi_live_images_in(l: *KatachiLive, folder: cstring): i64`
Says from which folder pictures are looked for, as katachi_images_in does. The text has to stay.

### `fn katachi_live_update(l: *KatachiLive): i64`
Runs what has to be run again after changes of the list or its sliders. An error code: the list then explains what is
wrong with which step, as after katachi_steps_run, and the mesh is what the steps before that have made.

## transcript

Writes a list of steps as a Cyrius program, for whoever wants to go on in code: with loops, functions and tests. It makes the same model, to the last byte, has the same sliders as parameters, and keeps the formulas. There is no way back from a program to a list.

### `fn katachi_steps_program(s: *KatachiSteps, out: *KatachiBuf): i64`
Writes the list as a program at the end of `out`: an error code, which the list explains. The program includes
nothing: in a project the manifest names dist/katachi-steps.cyr, or a smaller one when it has no formulas or no
solids.
