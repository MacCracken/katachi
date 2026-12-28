# 0011 — A table's rows are in an order that is right for a range of viewers

**Status**: Accepted
**Date**: 2026-12-27

## Context

A game without a depth buffer draws one triangle over the other. The order was meant to be made once, for one view
([ADR 0003](0003-glb-and-integer-tables.md)). But mine-cart's camera swings up to 8 m to either side of the cart
([note 002](../architecture/002-what-mine-cart-can-draw.md)), and sorting in the game each frame is work that a table should save.

## Decision

The model names where the viewer can stand: a side, a distance, and a range to the sides and in height (`katachi_seen_from`). A triangle comes after
every one that it can hide from anywhere in that range. The game leaves out the rows that face away and draws the others as they come.

Which triangle can hide which is decided by their planes where that is enough, and otherwise by looking from 153 places in the range. When no order is
right, there is no table: the error names a part. Parts that are never seen together, such as two poses, are declared with `katachi_instead`.

## Consequences

- **Positive** — The game sorts nothing. It needs one sign for each row.
- **Positive** — A test that shares no code with the sorting draws each table over itself and compares it with a depth buffer, from random places.
- **Negative** — Some models have no such order, for example three beams that each lie on the next. They have to be built differently.
- **Negative** — The range is a promise that the game has to keep. mine-cart's own check counts the frames outside of it.
- **Neutral** — 153 places are a sample. A triangle that covers another only between two of them would be missed. The drawing test looks from other
  places and has found none.

## Alternatives considered

- **Sorting by the distance of each triangle's middle.** Short, and wrong where a long triangle lies beside a short one, as walls do beside what
  stands between them.
- **One table for each of several views.** The picture would jump from one to the next.
- **Cutting triangles until an order exists.** It always works, but takes from a small budget without asking.
