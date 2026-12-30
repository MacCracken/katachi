# 0015 — An edit keeps the numbers there are, and is refused where it can't be done evenly

**Status**: Accepted
**Date**: 2026-12-29

## Context

Phase 4.2 brings the first two edits of chosen faces: pushing them out and insetting them. An edit adds faces to a part that is there already, maybe in the middle of the mesh. A model, and later
the frontend, goes on from what an edit has made. And three things about it were open: what happens where chosen faces meet, what the new faces show when the part has a texture, and what to do when no
exact result exists.

## Decision

**Numbers stay.** The chosen faces keep theirs, and so do all other faces and vertices of the part. What an edit makes comes after them, in the order of the chosen faces and their corners. So
the choice that went in still names the pushed or smaller faces, and the new ones come back as a choice of their own.

**The call says what happens where chosen faces meet**: `KATACHI_COAT`, they stay joined and each goes straight out; `KATACHI_BLOCK`, they stay joined and go one way as they are; `KATACHI_EACH`, each
goes by itself. For an inset it says whether there is one rim around all of them or one in each. The maintainer took all three on 2026-12-29.

**The texture is folded over the edge.** A wall continues the picture of its face, as paper goes around a parcel, at the scale it has at that edge. The maintainer chose this on the same day. An inset
moves no picture: each new corner gets the place that lay there before. A wall or a rim has the material of its face.

**What can't be done evenly is refused** with `KATACHI_ERR_FOLD`, and nothing changes:

- a wall that would lie on its neighbour, such as when the top of a box is pushed in along the sides, or a step up along the wall beside it;
- a coat where no point has the same distance from all faces around a vertex. Up to three planes always have one, and so have regular shapes such as a ball;
- one rim around faces that bend so that it can't be as wide everywhere;
- an inset with no room for its width, and a face that would turn over.

**The rest follows from what was decided before.** An open surface stays open and a closed one closed. An edge of a wall is sharp where the old one was or where it bends by more than 30 degrees, but
walls that go around a round thing stay round. A new vertex is a tip when the old one was. Numbers that a program knows about the vertices
([ADR 0013](0013-vertices-carry-numbers.md)) are given when the file is written, so an edit has none to pass on: they belong to the finished mesh, where the new vertices of a part follow its old
ones and the parts behind it begin later.

## Consequences

- **Positive** — An edit is one call with numbers, and the next one can go on from either choice. The post in [examples/edits.cyr](../../examples/edits.cyr) is one face, inset and pushed in a loop.
- **Positive** — A choice that was made before an edit is right after it, also one of other faces of the same part.
- **Positive** — A closed part stays closed. The fuzzer tries it on several hundred random edits a run.
- **Negative** — A box can't be made lower by pushing its top in. A cut with a lid does that ([ADR 0016](0016-cuts-and-bridges.md)); an edit that moves any face along its neighbours isn't there yet.
- **Negative** — A dented or irregular surface has no even coat. `KATACHI_BLOCK` always works there, unless it looks to all sides at once.
- **Negative** — A wall of a coat can be slightly twisted, when the pushed face isn't square to its neighbours at both ends. The sides of a loft can be, too.
- **Negative** — Walls that run into something further away are not noticed: that is `self_overlap`, phase 5.6.
- **Neutral** — Folded walls lie on other places of the picture. Wood that has to fit all around is laid on again with `katachi_uv_box`; baked light needs the packing of phase 5.2.

## Alternatives considered

- **New numbers in a tidy order**, walls next to their faces. Every choice made before would silently mean other faces.
- **One way of pushing**, the coat. Simpler, but teeth and drawers would need a loop over single faces, and that can't be recorded as one step.
- **The nearest even result**, where an exact one doesn't exist. It would always answer, and the thickness would be wrong by an amount that nobody is told.
- **The whole picture on every wall**, as on the sides of a new box. A low wall would show wood pressed flat.
- **The picture of the surface below, continued upward.** A box that is made higher this way has no seam in its sides, but open surfaces have nothing below, and after an inset both are equally good.
