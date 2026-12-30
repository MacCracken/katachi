# 0025 — A solid becomes a closed mesh, whatever it is

**Status**: Accepted
**Date**: 2026-12-30

## Context

Phase 6.2 turns a solid into faces. The known ways are marching cubes, which looks up triangles for each cell in a table and cuts all edges off, and dual contouring, which puts one vertex into each cell and
can place it on an edge. The second is what [phase 6.3](../development/roadmap.md) needs. But with one vertex for each cell its meshes aren't always closed properly: where two pieces of the surface pass
through a cell they share a vertex, and more than two faces can meet at an edge. `check` would call that a mistake, and rightly.

## Decision

**Each piece of the surface in a cell gets its own vertex**, as in dual marching cubes (Nielson 2004). The pieces are found by following the crossed edges around the cell, without a table.

**Where a cell's side can be read in two ways, its middle is asked.** So a rod that is thinner than a cell stays a rod.

**Where the same two pieces would meet twice, one of them is cut across** and gets two vertices. Schaefer, Ju and Warren (2007) merge vertices only where that does no harm, and Wenger (2013) chooses the other
reading, which would break the thin rod apart. Cutting always works: between the two places there is always something on both sides, however many cuts there were before.

**Every other cell is not even asked.** A cube whose middle is farther from the solid than from its own corners can't have a surface in it.

**Faces are cut into triangles by the mesher**, along the diagonal that turns no triangle away from the surface. No two vertices are joined twice. When no diagonal will do, the face gets a vertex in its
middle.

## Consequences

- **Positive** — Every edge has exactly two faces that agree about the outside. That was tried with pure noise in place of a solid, 265,000 faces of it, where every case comes in every combination.
- **Positive** — The number of cells that are looked at grows with the surface and not with the space: 240,000 triangles take a second.
- **Positive** — No table of 256 cases that has to be believed.
- **Negative** — A solid has to be about twice as thick as a cell to be safe. What is thinner than that can break up, and what is much thinner can fall between the corners and be missed. Nothing tells that.
- **Negative** — In cells much too large for a shape the surface can pass through itself: 3 of 873 random solids then, and 1 of 400 since [ADR 0026](0026-edges-are-where-two-sheets-meet.md). `check` tells it.
- **Neutral** — The mesh has as many triangles in flat places as in round ones. `katachi_reduce` takes them away.

## Alternatives considered

- **Tetrahedra instead of cubes.** No case is ambiguous and none needs a cut, but there are about five times as many vertices, and their pattern shows in the light.
- **Cells of different sizes**, small ones only where the surface bends. Fewer triangles at once, and much harder to keep closed. Reducing afterwards does better, as it knows the finished surface.
