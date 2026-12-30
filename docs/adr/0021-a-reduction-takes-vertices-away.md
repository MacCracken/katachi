# 0021 — A reduction takes vertices away and keeps the places of the others

**Status**: Accepted
**Date**: 2026-12-29

## Context

Phase 5.4 is reduction to a number of triangles, and levels of detail made with it. From far away nobody sees 2,500 triangles, and they cost as much as from near. The usual method pulls the two ends of an
edge together again and again. It leaves two things open: where the vertex goes that stands for both, and what becomes of everything that isn't shape: the texture, sharp edges, materials.

soorat picks one of several meshes by distance. It has no format for them, and glTF has none that is common.

## Decision

**One vertex is pulled onto its neighbour, and nothing new is made up.** Every vertex that is left was there before, with its place in the texture and its light. A best place in between would be a little
nearer to the old surface. But then its place in the texture, and whatever else it carries, would have to be guessed.

**Lines hold.** Along a sharp edge, a seam, the border of a material or an opening, a vertex is pulled only along that line. Where three lines meet it stays. So a painted picture still fits, and all levels
of detail share one.

**The harm is measured on the surface and on the picture.** It is the sum of the squares of how far a place moves from the planes it was on, and of how far the picture slides on it, which counts less.

**`katachi_reduce` stops at a number of triangles or at an error in metres**, whichever comes first. With an error of 0 it takes only what changes nothing: lines on flat faces. Not reaching the number is no
error. `katachi_budget` is there for models that must.

**A level of detail is a file of its own.** The model gets a parameter for it, and reduces itself at the end. There is no new format, and nothing in the file says that others exist.

**What doesn't change stays as it was**, faces with many corners included. The others become triangles.

## Consequences

- **Positive** — The urn has 2,542 triangles, 846 and 254, and one picture for all three. No line of its painting breaks.
- **Positive** — A box that was made finer comes back as the 12 triangles it was, to the last digit.
- **Positive** — What hangs together keeps doing so: closed bodies stay closed, and a ring stays a ring.
- **Negative** — A reduced part is mostly triangles, and bevels and subdivision work badly on those. Reduce last.
- **Negative** — It loses up to twice as much volume on a ball as the best surface with as many triangles would.
- **Negative** — A part with sharp edges everywhere has little to give. Every corner of a box stays.
- **Neutral** — `far` is a mean over many planes, scaled so that it was right for the shapes it was measured on: no place moved by more than about that.

## Alternatives considered

- **New places for the vertices**, as in the paper. See above.
- **Making the model again with fewer segments.** Every model can do that already with its parameters, and for simple ones it is better. It doesn't work after edits, or for a picture that is to fit.
- **All levels in one file**, as nodes with names, or with an extension that one engine reads. It can be added when somebody loads it.
