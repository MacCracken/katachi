# 0023 — No place may be inside of a part twice, and between parts the model decides

**Status**: Accepted
**Date**: 2026-12-30

## Context

Phase 5.6 adds the last two checks of the [plan](../development/plan.md): `self_overlap`, a surface that passes through itself, and `thin_part`, a wall thinner than the model allows. Neither shows at any
edge, so all the other checks can pass. Two things had to be decided: what counts as a mistake, as many good models have parts that go into each other, and what the program can know by itself.

## Decision

**Within a part no place may be inside twice.** A face is told when it passes through another one, when it lies on one that looks the same way, and when it is inside of the body. Two bodies that touch are
fine, with a whole side, along an edge or in a point, and so is a hollow, whose faces look into it. Each face is told once.

**Sheets that are seen from both sides have no inside.** Within a part they may cross each other and everything else, as blades of grass do.

**Between parts it is for the model to say.** A handle goes into its cup, and nobody sees where. `katachi_apart(m, part)` says that nothing may be in this one or pass through it; that holds for sheets, too.

**How thin is too thin is for the model to say as well**, with `katachi_thinnest(m, part, least)`. From four places on each triangle the check looks straight inward, and tells when the other side of the
wall is nearer than that. A surface that leans by more than 20 degrees is no other side but a corner, or else every wedge would be too thin at its tip.

**`check` finds this, and no edit looks for it.** An edit that goes too far for its own faces is refused; one that runs into something farther away is not ([ADR 0015](0015-edits-keep-the-numbers.md)).

## Consequences

- **Positive** — It found a mistake in katachi on its first day: round corners between very sharp edges passed through themselves. They are repaired, see [ADR 0017](0017-round-edges-leave-flat-faces-flat.md).
- **Positive** — Neither needs a number to be tuned. What counts as nothing is a thousandth of a millionth of the model's size.
- **Negative** — A check takes twice as long: 37 ms instead of 19 for 1,024 faces, and 0.7 s instead of 0.34 for 16,384.
- **Negative** — A thin place between the four that are looked at is missed. Large triangles over uneven walls are where that can happen.
- **Negative** — `katachi_reduce` with a limit far beyond what a shape can bear makes surfaces that pass through themselves. They are told and not prevented.
- **Neutral** — A model that is built of blocks standing in each other, all in one part, has problems now that it didn't have before. Each block in a part of its own has none.

## Alternatives considered

- **Every two parts of a model.** Nearly every model would be full of problems, and nobody would read them.
- **Only faces that pass through others.** Two equal boxes that are shifted by half their width share edges and corners exactly, and none goes through a face. And a body that lies in another one touches
  nothing.
- **Refusing edits that lead there.** Each would take as long as a check, and a model may pass through itself on the way to a good shape.
