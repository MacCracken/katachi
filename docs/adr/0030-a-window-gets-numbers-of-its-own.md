# 0030 — A window gets numbers of its own, quick and nearly the same, and only for what has changed

**Status**: Accepted
**Date**: 2026-12-30

## Context

Phase 7.3: a slider on a model of 10,000 faces is to answer within a frame or two, which is 17 to 33 ms. Measured first, it took 107 ms: 8 for making the shape, 73 for the normals, and 26 for the
triangles. Seven tenths of that went into hisab's exact vectors, which round every result correctly, so that a file has the same bytes on every machine ([ADR 0005](0005-same-bytes-on-every-target.md)).

## Decision

**A window doesn't get the file's numbers.** `katachi_show` works out triangles and normals with plain arithmetic. They are right to the last digit or two of an f32, which nobody sees, and files are written as
before. The only other difference: a flat face with two equal diagonals may be cut along the other one.

**It keeps the parts, and makes only those again that have changed.** It has a copy of each part as it was and compares. That works for programs, for lists and for edits by hand, and nobody has to say what
they changed. When a part has only moved or changed its size, which corners share a normal and how large faces are cut stays as it was, too. Each part has a stamp, which tells the window what to give to the
GPU again.

**A list is run again from the first step that changed.** `KatachiLive` keeps how things stood before a few of the steps: before the first one that uses the slider being moved, and before the last,
the last two, four, eight and so on, where changes are taken back. The mesh is the one that a run of the whole list gives, to the last byte.

**In the library itself, exact arithmetic only decides where plain arithmetic isn't sure.** Which faces look up and which edges bend is a comparison with a limit. Far from the limit the plain result says
the same, and near it the exact one is asked. So choices are the same, and take a small part of the time.

## Consequences

- **Positive** — The slider takes 16 ms on a ball of 10,000 faces, everything included, and 24 to 34 ms with a push after it. On the last part of a list it takes 3 ms.
- **Positive** — All sample models have the bytes that they had, and are made a little faster.
- **Negative** — It takes a copy of the model for what is shown, and up to sixteen for a list, but no more than 1 GB for those.
- **Negative** — hisab's exact products take fifty times as long when two directions are square or parallel to each other, which on made things they often are. Bevels are slow because of that. The remedy belongs into
  hisab.

## Alternatives considered

- **Exact numbers everywhere**, faster ones from hisab. It would be welcome, and still several times slower than plain arithmetic.
- **Being told what has changed.** Quicker by half a millisecond, and wrong whenever somebody forgets it.
- **A copy before every step.** Every change would begin right there, and a hundred steps on a large model would need gigabytes.
