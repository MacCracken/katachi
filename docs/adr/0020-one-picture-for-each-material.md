# 0020 — All pieces of a material go into one picture, at one scale

**Status**: Accepted
**Date**: 2026-12-29

## Context

Phase 5.2 puts the flat pieces of 5.1 side by side into one texture. It has to be said what belongs together, how large each piece gets, how far apart they are, and how hard to try. There is no best answer
in reasonable time: packing is one of the problems for which nobody knows a quick way.

## Decision

**What is packed is a material, or everything.** Pictures belong to materials here, and `check` looks for places that are used twice among the faces of one material. So `katachi_pack` takes a material, and
puts all faces with it into one picture, from whichever part they are. `KATACHI_ALL` does it for the whole model.

**A piece is what hangs together in the texture**, not what was unwrapped. Two faces are of one piece when they lie side by side there as they do on the part. So it also works for shapes with the places they
came with.

**All pieces get the same factor.** What was laid flat in metres stays in proportion. A part that should get more texels is unwrapped with a smaller `size`.

**The gap is a promise, in texels.** Between any two pieces, and to the rim, there are at least as many as the model asks for. Smaller copies of the picture mix neighbouring texels, so a gap of 4 lasts for
two halvings.

**Pieces stay upright unless the model lets them be turned**, by quarter turns only.

**They are set in under each other column by column, and into holes.** An inset leaves a rim around a panel, so holes are common here. Six ways to do it are tried, and for each the largest scale that fits is
searched. When not even tiny pieces fit, because the gaps alone are too many, that is an error, `KATACHI_ERR_ROOM`.

## Consequences

- **Positive** — One call after unwrapping, and `uv_overlap` has nothing to say any more.
- **Positive** — About two thirds of the picture are covered for the sample models. It takes 0.1 to 0.8 s.
- **Negative** — Two copies of a part get two places. To let them share one, pack first and copy the part afterwards: a copy has the places of what it was copied from.
- **Negative** — Pieces move when a parameter changes, all of them. A picture painted for one size of the model fits that size only.
- **Negative** — Room is lost beside slanted and round pieces, which a slow search with free angles would use.
- **Neutral** — A large texture is laid out on a raster of 512 cells. So a gap may be a few texels wider than asked for.

## Alternatives considered

- **Rectangles around the pieces.** Simple, and they cover half where this covers two thirds.
- **A bitmap of the picture, and every place tried.** It finds each hole and corner, in minutes.
- **A list of parts instead of a material.** What `check` tests and what is packed would be two different things.
