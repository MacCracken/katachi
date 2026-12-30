# 0017 — A round edge takes the light of the faces beside it and leaves them flat

**Status**: Accepted
**Date**: 2026-12-29

## Context

Phase 4.4 takes edges off: a flat chamfer, or several steps that make a round one. The [plan](../development/plan.md) says to begin with edges where two or three faces meet and to refuse the rest. Two
questions were open: what the width means, and how a round edge is lit. Normals are not stored, they are computed from the finished shape, each corner being the sum of the faces around it, weighted by
their angles. With a round edge beside it, a large flat face then gets tilted normals at its corners and looks puffed up all over. With a sharp edge between the two, every round edge has a hard line on
both sides. Both were drawn, and both look wrong.

## Decision

**The width is how far the faces draw back**, measured on them, square to the edge. It is the same on both sides and for every edge of a call. The radius follows from it: at a right angle it is the
width, at others the width divided by the tangent of half the angle by which the edge bends. The points of the steps lie on that circle.

**The end of an edge has one of three forms.** It meets two more chosen edges, in a corner; or one more, in a mitre; or none, where exactly three faces meet and the third one cuts it off. Everything
else is refused with `KATACHI_ERR_FOLD`: open edges, four chosen edges in a point, an edge that ends among four faces, a width without room, and a round mitre between edges that bend differently.

**A corner of three is a piece of a ball** when the three edges bend by the same angle, as in a box, and near one otherwise. It always meets its three strips exactly.

*Changed on 2026-12-30:* a ball that is near only counts while the corners miss it by less than half the width, and in full up to a quarter. Beyond that the corner is the flat triangle between its three
ends, bulged as its sides are. With the ball, corners passed through themselves where an edge was sharper than 30 degrees, in three steps, or than 50, in five; [ADR 0023](0023-no-place-is-inside-twice.md) found it.

**Corners can be quiet.** Such a corner takes the light of the faces around it and adds nothing to it. The outermost corners of a round edge are quiet, so the flat face beside it stays flat, and the
round edge begins with exactly its light. A flat chamfer has none; its edges are sharp where they bend by more than 30 degrees, as everywhere.

**The rest is as in [ADR 0015](0015-edits-keep-the-numbers.md)**: other faces and vertices keep their numbers, the new faces come last and are given back, and the material and the picture of the face that
names an edge go on over it.

## Consequences

- **Positive** — A rounded box looks as if it had been cast: flat sides, and a highlight along each edge. Nobody has to know about normals.
- **Positive** — Models without round edges have the bytes they had.
- **Negative** — A corner in the mesh has a fifth field, 8 bytes more. Whoever copies corners has to copy it, too.
- **Negative** — An edge that ends among four faces is common on balls and other round things. They are refused, and their edges are rarely ones to take off.
- **Negative** — A blade of 3 degrees that meets nearly flat edges can still pass through itself at its corners, with many steps. That was 1 of 9,500 random shapes, and `check` tells it.
- **Negative** — All edges of a call have one width. Where a wide and a narrow one meet there is no mitre.
- **Neutral** — An edge that another one crosses later has to be taken off together with it. Two calls that meet in a corner find more than three faces there.

## Alternatives considered

- **A radius instead of a width.** At sharp angles a small radius draws the faces back far, and whether there is room can't be seen from the number.
- **Normals weighted by the area of the faces.** Large faces would stay nearly flat, and all models with round shapes would change.
- **Normals that are stored in the mesh.** Every function that changes a shape would have to keep them right.
