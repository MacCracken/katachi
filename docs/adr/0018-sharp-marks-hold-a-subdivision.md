# 0018 — The marks for sharp edges also hold them when a part is made finer

**Status**: Accepted
**Date**: 2026-12-29

## Context

Phase 4.5 is subdivision after Catmull and Clark, with sharp edges. The method rounds everything. To keep an edge it has to know which one, and by how much. A mesh has marks for sharp edges already: the
light breaks there. The shapes set them, so every edge of a box has one.

## Decision

**An edge where the light breaks stays an edge.** `katachi_subdivide` takes the marks that are there, and open edges besides. It rounds them only along themselves, as a curve. Where three of them meet,
and at a tip, the vertex stays. There are no half-sharp edges.

**`katachi_soften_chosen` takes marks away**, from both sides of an edge. So a pebble is a box whose edges were chosen and softened. It is the counterpart of `katachi_sharpen_chosen`.

**The old vertices keep their numbers, the faces don't.** Each face becomes as many as it has corners, so there is no face left that a number could mean. Those that come from one face follow each other.

**A face whose middle can't be seen from all of its corners is refused** with `KATACHI_ERR_FOLD`. The new faces would lie on each other. Such a face, as on a U or an even L, is divided first with
`katachi_cut`.

**All levels are made before anything changes**, in a mesh of their own.

## Consequences

- **Positive** — What looks sharp stays sharp, and what looks round gets rounder. A cylinder keeps its rims, and a box made finer is the same box in more pieces.
- **Positive** — One more level never moves the place where a vertex would end after endlessly many. The suite tests that on every vertex, by a formula of another paper.
- **Negative** — A box has to be softened before it gets round. Forgetting it gives a finer box and no error.
- **Negative** — A choice of faces from before means nothing afterwards, and if it fits by chance nobody notices.
- **Negative** — Each level has four times as many faces. Eight is the most that is allowed.
- **Neutral** — An edge that is only a little sharp is a bevel before the subdivision, or an extra line beside it with `katachi_cut`.

## Alternatives considered

- **Sharpness as a number**, as in the films of Pixar. One more field for each edge and one more argument for every call that sets it, for what a bevel does visibly.
- **Marks of their own for the subdivision.** Two kinds of sharp edges, that differ only for those who forget one of them.
- **Loop's method for triangles.** Faces here have any number of corners, and most have four.
