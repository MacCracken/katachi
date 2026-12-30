# 0034 — One edge names an opening, and the way around it is found

**Status**: Accepted
**Date**: 2026-12-30

## Context

Nothing could be deleted, and an opening could only be closed while it was cut. Both are things that a hand does all the time: it takes a side away, and it puts one in.

An opening is a ring of edges with one face. Somebody may click one of them, or a list may choose all with `katachi_keep_open`. Three things aren't obvious. Two openings can touch in a corner; the faces around that corner
don't tell which edge belongs to which. The end of a pipe is one opening with two rings. And a lid can be made for every ring, also where it would lie on the back of a sheet.

## Decision

- **`katachi_delete_chosen` takes faces away**, or all faces that have a chosen edge or vertex, and the vertices that no face has then. It gives back the edges around what is open now. Edges that a deleted face had marked
  as sharp stay sharp. Faces and vertices behind those that went away move up, as after a cut.
- **What would leave nothing is refused**, with `KATACHI_ERR_EMPTY`. A slider that deletes everything is a mistake more often than a wish.
- **`katachi_close_chosen` closes each opening that has one of the chosen edges.** The way around is found: at a corner where several openings touch it goes on across the smallest gap.
- **A ring inside of another in the same plane is a hole in its lid.** So the end of a pipe is closed as a cut would have closed it, and the same code writes both kinds of lid.
- **A lid that would lie on the back of what is there is refused**, with `KATACHI_ERR_FOLD`, unlike what a hand moves ([ADR 0033](0033-a-hand-is-believed.md)): this call makes a face, and nobody can want that one.

## Consequences

- **Positive** — taking a side of a box away and closing it again gives the box, whatever its shape. The fuzzer does that a few hundred times a run.
- **Positive** — the edges that deleting gives back go straight into `katachi_close_chosen` or `katachi_bridge`.
- **Negative** — numbers of faces change when something is deleted. A choice from before means nothing afterwards, but for the one that was given back.
- **Negative** — when only the outer ring of a pipe's end is named, the lid goes over the hole, and the inner ring stays open. That is what was asked for, and `check` finds the open edges.

## Alternatives considered

- **Following the faces around each corner.** It needs no geometry, and it was written first. Where two openings touch it makes one ring of both, which crosses itself.
- **Keeping the numbers, with faces that are gone.** Every loop over faces would have to skip them, in this library and in every program that reads a mesh.
