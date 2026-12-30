# 0027 — An edge is picked as it is seen: near the line, and not hidden

**Status**: Accepted
**Date**: 2026-12-30

## Context

Phase 7.1: a frontend has to know what is under the mouse. For a face that is clear: the first one that the line of sight goes through. An edge or a vertex has no width, so no line ever meets
one. Something has to say what is near enough, and what happens with those on the far side of the model.

## Decision

**A line of sight has a circle around it**, whose size is `wide` metres at the eye and `spread` metres more for each metre farther away. With a `wide` of 0 it looks the same size at every distance, like
the few pixels around the mouse. With a `spread` of 0 it fits a view without perspective. So one record serves both kinds of view, and katachi doesn't need to know the camera.

**The nearest one to the middle is taken, as it looks from there**, not the nearest in space. An edge that runs away from the eye is near in the picture where it is seen near.

**What is hidden isn't picked.** From the eye to the place on the edge there must be no face in between. Of two at the same place in the picture the one in front wins, and then the one with the lower
number, so that the answer never depends on chance.

**A picker is a thing of its own**, made once for each state of the mesh, and it keeps what it needs. The mesh can change while the window still shows, and asks about, the last picture.

**Any mesh can be picked in**, also one that `check` finds fault with. A face without area can't be hit, but its edges and vertices can, because somebody has to be able to repair it.

**What is picked goes into a choice** with `katachi_choice_add` and out of it with `katachi_choice_take`. All edits take a choice ([ADR 0014](0014-faces-are-chosen-by-what-they-are-like.md)), so marking
by hand and choosing by conditions lead to the same place.

## Consequences

- **Positive** — A face is found in 9 µs on a model of 10,000 faces, an edge in 0.1 ms: many times in each frame.
- **Positive** — It needs no GPU, and gives the same answer everywhere. The tests compare it with the planes of a body and with angles.
- **Negative** — The picker has to be made again after a change. That takes about as long as getting the triangles ready to draw.
- **Neutral** — A face that is seen exactly from its edge is neither hit nor hides anything.

## Alternatives considered

- **Drawing the numbers of the faces into a picture and reading a pixel back.** Exactly what is seen, but it needs a GPU, waits for it, and edges get as wide as they are drawn.
- **A fixed distance in metres.** Right in a view without perspective only: far edges would be hard to hit, and near ones would cover everything.
- **All that is under the mouse, the hidden included.** That can come as another question, for "select through". A click means what one sees.
