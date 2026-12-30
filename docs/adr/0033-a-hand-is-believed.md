# 0033 — What a hand moves goes where it says, and mistakes are found afterwards

**Status**: Accepted
**Date**: 2026-12-30

## Context

In a window somebody takes hold of a corner, an edge or a side and puts it somewhere else. Until 0.5.0 a choice held faces or edges, and the edits that take one make new faces. A box could only get lower by a cut. What
was missing is what a hand does most: moving, turning and scaling what is marked.

The edits of [ADR 0015](0015-edits-keep-the-numbers.md) refuse what can't be done evenly. Moving a corner has no such rule. While somebody drags it across an edge, the model passes through states that are wrong, and it has
to go on being seen.

## Decision

- **A choice can hold vertices**, by their numbers. All conditions about places work on them, and two choices of vertices can be joined or taken from each other.
- **`katachi_choose_from` goes from one kind to another**, as the modes of a window do. To something smaller it takes all of it: a face's edges and vertices. To something larger it takes what is chosen all around.
- **`katachi_move_chosen`, `_turn_chosen` and `_scale_chosen` move the vertices of what is chosen**, each once, whichever kind it is. No face, number, mark or place in the texture changes.
- **Turning and scaling go by the middle of what is chosen**, the mean of its vertices, or by the origin as for a part. The call says which.
- **Nothing is refused because of what it does to the shape.** A face without an area, one that is twisted, or a part turned inside out is a mistake that `katachi_check` names. Refused are only places that are none, and
  scaling by less than 0, which would turn faces inside out that nobody pointed at. Scaling by 0 is allowed: it makes flat what isn't quite.

## Consequences

- **Positive** — a box gets lower, a post gets thinner towards its top and a roof gets its ridge with one step each, and steps can be taken back.
- **Positive** — with all vertices of a part the calls do what those for parts do, to the last digit.
- **Negative** — such a step can make a model that can't be written. The list says so where it is written, not at the step that did it.
- **Neutral** — the light that was worked out for a corner stays with it. Lighting comes last, as it did.

## Alternatives considered

- **Refusing what turns a face over**, as the edits do. Dragging would stop at walls that nobody sees, and a movement in two steps couldn't pass through a state that is wrong for a moment.
- **The middle of the box around what is chosen.** It depends on how the part lies on the axes: after a turn of the part, the same step would do something else.
- **The place to turn about as three numbers.** Moving, turning and moving back does the same in a list, and the middle is what is wanted nearly always.
