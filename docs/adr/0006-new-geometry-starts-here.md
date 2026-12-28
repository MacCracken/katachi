# 0006 — New geometry code starts here and moves to hisab when a second project needs it

**Status**: Accepted
**Date**: 2026-12-27

## Context

hisab owns mathematics for AGNOS: vectors, curves, distance functions, triangulation. Much of what katachi needs is new, such as an editable
mesh, bevels and subdivision, and could live in either place. The house rule is to extract code when several projects share it.

## Decision

katachi uses what hisab has and doesn't write it again. What is new is written here. It moves to hisab when a second project needs it.

## Consequences

- **Positive** — The code can change freely while it is young, without a hisab release for each step.
- **Positive** — hisab doesn't grow for one user. Its bundle is 4.4 MB, every program that uses it compiles all of it, and it is most of a
  model's compile time: about 1.2 s with it and 0.3 s without.
- **Negative** — A later move is work, and changes names.
- **Neutral** — hisab isn't a dependency yet. M1 adds it, with a tag.

## Alternatives considered

- **Everything in hisab from the start.** Slower for every other user of hisab, and it would fix an interface before anyone has used it.
