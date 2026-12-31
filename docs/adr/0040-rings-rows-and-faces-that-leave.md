# 0040 — Rings, rows, and faces that leave their part

**Status**: Accepted
**Date**: 2026-12-30

## Context

Whoever models with a mouse clicks an edge and wants all that belong to it: the rim of a cup, or all uprights of a sleeve. Then a line goes around there, to be pushed in or out. A list of steps could only find such edges by what they are
like, and `katachi_cut` cuts everything that its plane meets, not only one sleeve. Two more things were missing: making chosen faces a part of their own, such as a door out of a wall, and turning them over.

## Decision

- **`katachi_choose_ring` goes across faces**, like the rungs of a ladder: from an edge to the one across from it, in each face with four corners. It ends where a face has fewer or more, or none is.
- **`katachi_choose_row` goes along edges**, end to end: straight across where four edges meet, along an opening from one open edge to the next, and around a lid with more than four corners along its rim. It ends everywhere else.
- **Each edge belongs to one ring and one row**, whichever of its edges one begins with. So a click anywhere on it means the same, and a list is right when a slider changes how many faces there are.
- **`katachi_divide_chosen` puts vertices on the chosen edges, evenly, and lines where a face has two of them.** A face with one of them only gets the vertices, so nothing opens. A face keeps its number for the piece with its first corner,
  as with `katachi_cut`. The lines come back as a choice, to be moved or scaled: there is no argument for where along the edges they go.
- **A line may not leave its face.** In a face that turns inward it could. Each piece has to look where the face looked; as their areas add up to that of the face, none can then lie outside. More than two of the edges in one face are
  refused: two rings that cross are cut one after the other.
- **`katachi_split_chosen` and `katachi_copy_chosen` make a part of chosen faces.** It is painted and textured as before, turns about the same place, and hangs on what its old part hangs on. `katachi_join` and `katachi_weld` are the way
  back.
- **`katachi_flip_chosen` turns faces over**, as many as are chosen, whether or not the surface has an outside then. `katachi_check` tells.
- **`katachi_choice_grow` and `katachi_choice_shrink` take in and leave out what touches.** Faces touch at a corner, too, so a choice in a sheet stays square. Shrinking is growing of what isn't chosen. A large number takes all that hangs
  together, so there is no call of its own for that.

## Consequences

- **Positive** — a frontend has what a double click and a cut along a ring need, and a list says it without the number of any face but the one that was clicked.
- **Negative** — on a box a row is a single edge, for three edges meet at each corner, and none of them is straight across from another one.
- **Neutral** — triangles have no rings. A model that was reduced is cut with `katachi_cut`.

## Alternatives considered

- **Following the straightest edge** where three or five meet. What belongs together would depend on angles, and with it on sliders.
- **A place along the edges as an argument of the cut.** Moving the lines does it, and with more freedom.
- **A grid where two rings cross in a face.** It can be added: today that is an error, so no list would change its meaning.
