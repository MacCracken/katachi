# 0019 — Seams are chosen, and more are cut until everything lies flat

**Status**: Accepted
**Date**: 2026-12-29

## Context

Phase 5.1 is unwrapping: seams by hand or by angle, and flat pieces with little distortion. Two things pull against each other. Only a surface like paper can be laid flat as it is. Everything else gets
longer in one place and shorter in another, and each cut makes that less. But a cut is seen, and splits the picture.

## Decision

**A seam is a chosen edge.** `katachi_unwrap` takes a choice of edges, like every other call that works on edges. So seams by hand need nothing new. Seams by angle get `katachi_choose_bent`, which chooses
the edges where the surface bends by so many degrees or more, either way.

**The model says how much a length may be off, and the rest is cut.** `stretch` is how many times as long or as short it may get: 1.2 is a fifth, and 1 is paper. Where the chosen seams don't suffice, the
library adds others: when a piece closes on itself, when it would lie on itself, and when it would be stretched too much. The added ones come back as a second choice. That is never an error.

**The angles are kept, and the scale changes.** The picture gets a little smaller or larger from place to place and is never sheared. With one scale all along the rim the range of scales is as narrow as it
can be for such pictures, so what the limit allows is used up evenly. Where nothing bends inside a piece, all lengths are right to the last digits.

**Added seams take the shortest way from the rim to the place that is off most.** Edges where the surface bends count less, so that the seams run along them. Ways are compared in whole numbers. Of several
that are as long the first is taken, on every target.

**Pieces lie in a row, in their true size and upright.** `size` metres are one width, as in `katachi_uv_box`. Up is up on whatever stands. A pattern that repeats needs no more, and packing them into one
picture is the next phase. They don't all begin at the same corner: there two of them could fit together by chance, and would be taken for one.

`katachi_uv_scale` tells how many metres one width covers, where it is least and where most, on any face, however it got its place. So a model can check what it was promised.

## Consequences

- **Positive** — Two calls lay out any part, and the limit is a number that means something.
- **Positive** — It is exact where it can be. The strip around a cylinder is as wide as the sum of its sides, and a box comes out as its net.
- **Positive** — It is a sum, a product and a square root at a time. So it has the same bytes on every target, and a part of 1,000 faces takes 40 ms.
- **Negative** — A limit near 1 cuts a round shape into strips.
- **Negative** — Where the seams go is decided from step to step. A small change of a parameter can move them, and then a painted picture no longer fits. A model that needs them in one place chooses them.
- **Negative** — A cone's tip or a box's corner inside a piece is cut open rather than smoothed over. Coarse meshes get more seams for it.
- **Neutral** — Seams follow the edges that are there. A part of few large faces can't be cut finer than they are.

## Alternatives considered

- **The least sum of squares of all errors** (as in SLIM, 2017). It was written first. On a ball it took 15 s where this takes 0.02 s, and its worst length was off by 37 % where this one's is off by 19 %: it
  makes the sum small, not the worst.
- **An error when the chosen seams don't suffice.** A sphere without a chosen edge would be one, and every model would try and try again.
- **Marks for seams in the mesh**, like those for sharp edges. One more thing that every edit has to carry along. A choice does it, and can be thrown away.
- **Pieces that grow from seeds until they bend too much**, as many tools do. They cut a cylinder into lanes, though it could be unrolled.
