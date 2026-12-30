# 0036 — A choice knows when it is too old

**Status**: Accepted
**Date**: 2026-12-30

## Context

A choice holds numbers ([ADR 0014](0014-faces-are-chosen-by-what-they-are-like.md)). Some edits give faces, edges or vertices other numbers: what comes after a deleted face moves up, a face that is cut has other corners, and
an edge is named by a corner. A choice from before such an edit was only refused when a number in it was too large. Else it meant something else, without a word. A cylinder whose right side was deleted got its red
paint on the side next to the one that had been chosen. The anvil of 0.6.0 had its waist in the wrong place at first for the same reason.

ADR 0014 had accepted that. It was found again when the plan was read before the hardening, and it has to change before 1.0.0: afterwards a call that did something can't refuse it any more.

## Decision

- **Each part counts how often the numbers of its faces, edges and vertices have come to mean something else**, each kind by itself. A choice remembers the count that there was when it was made.
- **A choice whose count isn't that of the part is refused**, with `KATACHI_ERR_CHOICE`, wherever it is used.
- **What an edit gives back is up to date**, and so is a choice of a kind that the edit left alone:

| Edit | Faces | Edges | Vertices |
|---|---|---|---|
| push, inset, bevel, a cut that only divides, mirroring | good | too old | good |
| subdivide | too old | too old | good |
| a cut that takes something away, delete, weld, reduce, a bridge between faces | too old | too old | too old |
| a cut that misses, a weld that joins nothing, close, a bridge between edges, join, moving, turning, scaling | good | good | good |

- **A push makes edges too old**, also those that it doesn't touch. The edge between a pushed face and another one becomes two, one above and one below, and which of them had the name before is chance.

## Consequences

- **Positive** — a list says at which step a choice is too old, instead of making something nobody meant.
- **Positive** — a slider that moves a cut away from the part doesn't make anything too old.
- **Negative** — edges on the far side of a part have to be chosen again after a push, though their names would be right still. Choosing takes one or two steps.
- **Negative** — the count belongs to the part. A choice that is used on another mesh is still only looked at number by number.

## Alternatives considered

- **Choices that follow the edits.** The mesh would have to know all of them, wherever a program keeps them.
- **Edges named by their two vertices**, whose numbers last longer. After a push such an edge would be the lower one of the two, always: less by chance, and as wrong for somebody who meant the upper one.
- **A look at the shape**, to tell whether the numbers still mean the same. Two boxes that lie on each other have equal shapes and other faces.
