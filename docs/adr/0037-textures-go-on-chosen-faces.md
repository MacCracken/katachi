# 0037 — Textures go on chosen faces, together or each by itself

**Status**: Accepted
**Date**: 2026-12-30

## Context

`katachi_uv_fit` and `katachi_uv_flat` took the number of a face, or `KATACHI_ALL`. They were made for the cart, before there were choices. Everything else that is done to some faces takes a choice
([ADR 0014](0014-faces-are-chosen-by-what-they-are-like.md)), because a number means another face as soon as a slider changes how many there are. In a list of steps the number stood in the file.

A hand also wants to move a picture, turn it so that the grain runs the other way, and make it larger, and could do none of that.

## Decision

- **The number is gone** (the maintainer, 2026-12-30). `katachi_uv_box`, `_flat` and `_fit` are for a part, and `katachi_uv_box_chosen`, `_flat_chosen` and `_fit_chosen` for chosen faces, as `katachi_paint` and `katachi_paint_chosen` are.
- **`how` says whether chosen faces are taken together or each by itself**, with the words that pushing has: `KATACHI_BLOCK` lays one picture over all of them, `KATACHI_EACH` gives each the whole of it.
- **`katachi_uv_move_chosen`, `_turn_chosen` and `_scale_chosen` say what happens to the picture**, not to the places of the corners: turned to the left, it has turned to the left for who looks at the face, and scaled by 2 it is
  twice as large. They go by the mean of all corners, so that two turns by 45 degrees are one by 90.
- **`katachi_uv_size` reads what `katachi_uv_scale` did**: metres to one width, which is `size` in `katachi_uv_box`. Reading takes the number of a face still, as all reading does.
- **A pick says where on the texture it is** (`hit.u`, `hit.v`), for a program that paints there. katachi doesn't paint.

## Consequences

- **Positive** — a list that puts a label on the front of a crate stays right when the crate gets another side.
- **Negative** — a break one release after the names were settled. It touches five places outside of tests, and `scripts/rename.sh` does those that meant a whole part ([guide](../guides/moving-to-0.7.md)).
- **Neutral** — a turn takes the texture as a square. On one that is wider than it is high the picture leans by as much.

## Alternatives considered

- **Both ways side by side.** Then the fragile one would be there until 2.0.0, and in files for longer.
- **Turning about the middle of the rectangle around the places.** It is another one after each turn, so that turning there and back would leave the picture somewhere else.
