# 0002 — Polygons first, solids second

**Status**: Accepted
**Date**: 2026-12-27

## Context

Shapes can be built as faces with exact corners, or as solids described by a distance function and turned into a mesh at the end. hisab has
the distance functions already, and combining solids is easy with them. Games need few triangles, texture coordinates, and edges exactly
where the author put them.

## Decision

The mesh of polygons is the main form. Faces may have any number of corners, and each corner has its own normal, UV and color. Triangles
are made on export. Solids from distance functions are a second way in, in a bundle of their own, `dist/katachi-solid.cyr` (M6).

## Consequences

- **Positive** — Low triangle counts, sharp edges and UVs from the first release. The first user has room for about 45 triangles
  ([0007](0007-mine-cart-first.md)).
- **Positive** — Bevels and subdivision work on the faces the author made, not on triangles.
- **Negative** — Cutting one shape out of another waits for M6. Until then holes come from outlines with holes.
- **Negative** — hisab's half-edge mesh holds triangles only and can't be edited, so the mesh is ours to write.

## Alternatives considered

- **Solids first.** Quick to combine, but their meshes are dense, have no UVs, and need reducing before a game can use them.
- **Exact curved surfaces, as CAD programs have.** Far more work, and games draw triangles in the end.
