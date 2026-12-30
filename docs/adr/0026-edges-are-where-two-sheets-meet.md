# 0026 — An edge is where two sheets meet, and is computed

**Status**: Accepted
**Date**: 2026-12-30

## Context

Phase 6.3 puts the edges back that a mesher cuts off. The usual way, dual contouring, takes the places and directions where the surface crosses the grid, and looks for the point that fits all these planes
best. For a box that is its corner. For the rim of a bore it is near it, and what is near it depends on the cells, so rims come out wavy. Here every place knows which sheets decide
([ADR 0024](0024-a-solid-knows-which-surface-decides.md)), so better is possible.

## Decision

**A vertex goes to the place that lies on all sheets of its piece**, found by Newton's method on their distances: on one sheet, on the line where two meet, or on the corner of three. That is exact, on round
sheets, too.

**It has to be true.** The place must be on the solid, in the vertex's own cell, and beside it each of the sheets must really be the surface. Two sheets meet along a whole line, and the edge may be only a
part of it.

**What pokes through the side of a cell gets a guest.** A corner that touches no edge of the grid lies in a cell without a vertex, and one from a cell beside it may go there.

**Then the triangles are put in order.** Lines that lead from one side of an edge to the other through the solid are swapped for the edge (Kobbelt and others 2001). Three vertices around a corner that
nobody found are joined with it (Bowyer 1981, Watson 1981).

**Where faces would go through each other, vertices go back.** Each vertex is in its own cell, so only faces that share a cell can meet, and these are compared. Their vertices go
back to the middle of their piece, which is safe.

**Edges of the solid are sharp in the mesh** where the sheets meet at more than 30 degrees, and nowhere else. Two sheets that go over into each other flow in the light as well.

## Consequences

- **Positive** — A box that stands in the cells at any angle has its volume to the last digits, and its twelve edges. The vertices on the rim of a bore are on the circle to the last digits, in cells of any
  size.
- **Positive** — `katachi_reduce` can take away nearly everything: the edges are known, and the flat sides are flat. The [bracket](../../examples/bracket.cyr) has 34,000 triangles, and 3,000 after it.
- **Positive** — In 2,000 random solids of four to six shapes every edge has two faces.
- **Negative** — 1 of 400 such solids passes through itself somewhere, in cells that are larger than its details. `check` tells it, and smaller cells help.
- **Negative** — It takes about as long again as finding the surface: 62,000 triangles in 1.5 s on a busy machine.
- **Neutral** — An edge ends where a blend begins, but not at once: next to it there are narrow triangles.

## Alternatives considered

- **Planes, as in dual contouring.** Simpler, and right for flat sides only.
- **Smaller cells instead.** Edges are then cut off by less, but never sharp, and four times as many triangles make them half as blunt.
- **Joining polygons after meshing.** What two shapes have in common would be found from triangles, which only are near them.
