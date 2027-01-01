# 0039 — What hangs on a part goes along with it

**Status**: Accepted
**Date**: 2026-12-30

## Context

A game turns a wheel about its axle and moves a cart with all that is on it. glTF has nodes for that: each has a place, and children that go with it. Until now katachi wrote one node for each part, all beside each other and all at the
origin, so a program that turned a wheel swung it around the middle of the model.

What a model in the making does is a second question. When a cart is moved in a window, or by the next step of a list, its wheels either go along or stay behind. The maintainer decided that they go along (2026-12-30).

A third one came with it: a list of steps knows no sizes, so a lamp on a table needed the height of the table as a number.

## Decision

- **`katachi_pivot` says where a part turns**, a place in the model. In the file the node stands there, and the vertices are written around it. The pivot moves with its part. A direction isn't part of it: an axle that isn't along X, Y
  or Z can be added later without changing this.
- **`katachi_hang` hangs a part on another one**, and hanging it moves nothing. From then on moving, turning, scaling, copying, mirroring, repeating and setting around treat the part with all that hangs on it. A copy of a cart has wheels
  of its own; a copy of a wheel hangs on the same cart. Whatever is about a surface concerns the part alone: paint, textures, chosen faces, edits, checks.
- **The mesh keeps every vertex where it is in the whole model.** Only the writer thinks in the spaces of nodes. So everything else works as before: joining, checks between parts, light, tables, picking. A model in which nothing hangs has
  the same bytes as before.
- **When a part goes, what hung on it hangs on what that one hung on.** Joining two parts hands over what hung on the second one. Nothing can hang on itself in a circle.
- **`katachi_place` puts a part on a side of another one**, by the boxes around them, and `katachi_center` in its middle along an axis. The part counts with all that hangs on it, for a cart stands on its wheels; the other one counts alone.
  `katachi_bounds` and `katachi_volume` tell a program the sizes. Formulas in lists don't know sizes: a value that depends on the steps before it would have to be worked out anew at each step.
- **`KatachiSide` gets a top and a bottom.** The viewer of a table still stands on one of the first four.

## Consequences

- **Positive** — a game finds "wheel" by its name and turns it. A window moves things the way they belong together.
- **Negative** — who draws a file has to follow its nodes. soorat 2.1.0's `sr_load_gltf_meshes` doesn't: with it, use models without pivots and with nothing that hangs, or go through the nodes as kiran does.
- **Negative** — a vertex is the sum of two rounded numbers, so a wheel can be off by a last digit of an f32. That is less than a thousandth of a millimetre on a model of a few metres, and shows only where two parts share a seam. Join
  those, or let neither have a pivot.
- **Negative** — a model whose vertices follow bones has neither pivots nor children in the file (since 0.9.0). glTF takes no notice of where the node of such a mesh is, so a part with a pivot was drawn in the wrong place, by the pivot's
  distance from the origin.
- **Neutral** — there are no turned or scaled nodes. Parts are written as they stand, and only a game turns them.

## Alternatives considered

- **Only in the file**, while in katachi each part moves alone. Then every list moves the cart, and each of its four wheels after it, and forgets one.
- **Positions in the space of the part that it hangs on.** Every call that looks at two parts would have to convert, and what a program reads would depend on what hangs where.
- **A group of its own, without faces.** One can hang things on a small part as well, and names, copies and checks would have to learn a second kind.
