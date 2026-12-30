# 0016 — A cut says what becomes of the other side, and a bridge joins two openings

**Status**: Accepted
**Date**: 2026-12-29

## Context

Phase 4.3 asks for a cut along a plane and a bridge between two openings. They are the first edits that can take something away, and [ADR 0015](0015-edits-keep-the-numbers.md) promises
that an edit keeps every number. A cut has several plausible results, and a part that a model makes has no opening yet.

## Decision

**A cut names one of three results**: `KATACHI_CUT_DIVIDE` only draws edges where the plane goes through, `KATACHI_CUT_OPEN` takes away what lies beyond it, and `KATACHI_CUT_CLOSE` puts a lid on what
is left. The plane is a direction and a distance along it from the origin, four numbers that can be recorded. The choice that comes back is what the next edit wants: the edges along the plane, or the
lid.

**A vertex in the plane stays where it is.** One that is off it by no more than a thousand-millionth of the part's size counts as lying in it. So a cut through a corner makes no sliver, and the same
cut twice does nothing the second time.

**A bridge takes its openings as edges or as faces.** Edges are those of a hole that is there. Faces are what closes it, and they go away. So a tunnel through a box is one call. Both openings have the
same number of edges. Of all ways to join their corners the shortest is taken, by the sum of the squares.

**Numbers stay as long as nothing goes away.** A divided face is the piece with its first corner afterwards, and its other pieces come last. When faces go away, those behind them move up, and so do
vertices that no face has any more.

**A new face belongs to what it hangs from**, as in ADR 0015: the walls of a bridge continue the material and the picture of the faces at the first opening. A lid has the material of a face at its
edge, and its own rectangle fills the texture, as on the lids of a plate.

**What makes no body is refused**: a lid where the section doesn't close, a bridge between openings that look the same way, touch each other or have different numbers of edges, and walls that would
lie on a face or are twisted until they turn over.

## Consequences

- **Positive** — Both edits work on parts of any shape: faces that turn inward are cut into as many pieces as it takes, and a lid can have holes, and other lids in the holes.
- **Positive** — Closed parts stay closed. The suites cut random plates more than 500 times exactly through their corners, and both halves add up in volume and surface.
- **Negative** — A choice that was made before is good for nothing after a cut that takes something away, or a bridge between faces. `KATACHI_ERR_CHOICE` finds it only when it doesn't fit.
- **Negative** — Cutting takes one part at a time. All of them at once could fail in the third and would have to undo the first two.
- **Negative** — A bridge is straight. A curved handle is made of several pushes, or swept as a part of its own.
- **Neutral** — A face whose corners lie almost on a line got triangles too thin for a file. Cuts make such faces, so `fill` avoids those triangles now. The bytes of all sample models stayed the same.

## Alternatives considered

- **Three functions for the three cuts.** They differ in one word, and that word is what a frontend offers as a choice.
- **A plane through a point.** For planes along an axis, which most are, a distance is the shorter way to say it. For others it is the product of the point and the direction.
- **Keeping the numbers by leaving empty faces.** Everything that reads a mesh would have to skip them.
- **Bridging openings with different numbers of edges** by triangles. A loft refuses it, too, and the result depends on where it begins.
