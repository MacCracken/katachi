# 0035 — A part that went away leaves its number, and joined vertices keep a place that there was

**Status**: Accepted
**Date**: 2026-12-30

## Context

Two things were missing at the end of [phase 8.3](0034-the-way-around-an-opening-is-found.md): making two parts one, and joining vertices that lie on each other. The first takes a part away, which nothing had done before. A
program keeps numbers of parts in variables, a list keeps them by names, and a window keeps what it has drawn by them.

Joining vertices is called merging by distance elsewhere. Which of them goes where, and what becomes of the faces between them, decides whether a box on a box becomes one box.

## Decision

- **`katachi_join` puts everything of one part behind what another one has.** The numbers in that one stay.
- **The part that was joined, or taken away with `katachi_delete`, is gone, and nothing else gets its number.** It has no name, no vertices and no faces; calls refuse it with `KATACHI_ERR_PART`, those for all parts leave
  it out, and a file doesn't have it. `katachi_parts` still counts it, as the highest number there is.
- **`katachi_weld` lets each vertex become the first one that is near enough and stays itself.** Nothing else moves, no vertex moves farther than `near`, and in a row of vertices each closer than that they don't all fall
  into one.
- **Faces that come to lie on each other back to back go away, both.** They would be a wall inside of one body. Of two that look the same way the later one goes. Two sides of a leaf that had the same vertices before stay.
- **What it can't do well is refused**, as in the other edits: a face that would have one vertex twice, lose its area or be twisted too much.

## Consequences

- **Positive** — a box on a box is one box, two halves of a log are a log, and a side that was scaled to a line is a roof.
- **Positive** — variables, lists and windows keep their numbers for all other parts.
- **Negative** — a program that goes through the parts by number has to leave out those that are gone: `katachi_part_faces` is -1 for them. Only what joins or deletes parts makes such numbers.
- **Negative** — faces that lie on each other but are divided in another way, a square on two triangles, stay. `check` finds their edges.

## Alternatives considered

- **Numbers that move up**, as for faces. Faces are chosen anew by what they are like; a part is held by its number for as long as the model is made.
- **The middle of the joined vertices.** Then a vertex that has a right place, on the mirror's plane or on a corner of the other part, would leave it.
- **Joining across chains.** The rim of a cup with short edges would fall into one point.
