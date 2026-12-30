# 0024 — A solid is made of distances, and knows which surface decides

**Status**: Accepted
**Date**: 2026-12-30

## Context

Polygons are katachi's way to make things ([plan](../development/plan.md), D4). For some they are the wrong one: a bracket with a boss that flows into its plate, and holes through both. As polygons that is a
lot of cutting; as solids it is three shapes and two words. Phase 6.1 adds them. Their distance functions are partly in [hisab](https://github.com/MacCracken/hisab): a ball, a box, a rod, and four ways to
combine two distances. What a mesher needs besides is the direction of the surface, and it has to find sharp edges, which a distance alone doesn't show.

## Decision

**A solid is a record of its own**, `KatachiSolids`, beside the mesh, as a path is. Shapes are added to it and combined, each has a number, and the first error stays. Everything stays movable after it was
combined, because a frontend will want to move a hole. Each solid is part of at most one other; `katachi_solid_copy` makes another one.

**A place is asked, and answers with four things**: how far it is from the solid, in which direction that grows, which sheet decides there, and of which shape that is. A sheet is one smooth surface, such as
one side of a box, and it goes on beyond its edges. So an edge is where two sheets meet, and it can be computed to the last digits, however coarse the mesh is. Meshers usually guess edges from
directions.

**Shapes have their exact distance.** Combining keeps the promise that matters: a place that is 1 cm away has nothing within 1 cm.

**An outline is a shape, too**, with a depth or turned around Y: the same `KatachiPath` as for polygons, with holes. A cylinder and a cone are turned outlines.

**A blend is given by its width**: how far before the edge it begins. It is hisab's formula, a parabola across the edge.

**The bundle `dist/katachi-solid.cyr` is katachi with solids**, and a project lists it instead of `dist/katachi.cyr`. Every bundle has to compile by itself, so one that needs the other isn't possible.

## Consequences

- **Positive** — hisab's functions check these: 9,000 distances agree to the last digit but one or two.
- **Positive** — A part that is far away isn't asked. A plate with a hundred holes costs little more than one with ten.
- **Negative** — Balls, boxes, rods and blends are in hisab and here, because hisab gives a distance and nothing else. The day it says which side of a box decided, these can go.
- **Negative** — `katachi_solid_grow` rounds the edges of shapes, and of shapes that were joined. After a cut the distance outside is only a bound, and its sharp edges stay sharp.
- **Negative** — No shape can be stretched along one axis: distances wouldn't be distances any more. `katachi_scale` does it to the finished part.
- **Neutral** — What nobody painted in a cut keeps the material of what was cut.

## Alternatives considered

- **Joining and cutting polygons.** The result has exactly the faces one would draw, and the number of special cases is notorious. `katachi_cut` and `katachi_bridge` do the part that can be done well.
- **A formula written by the user**, as a function of a place. It can be anything, and nothing is known about it: not where its edges are, nor how far it is safe to skip.
- **Only the main bundle, with solids in it.** Models without solids would carry them. The compiler leaves out what isn't called, but every build reads it.
