# 0029 — A change holds what comes in the place of something, and taking it back is the same once more

**Status**: Accepted
**Date**: 2026-12-30

## Context

What somebody does in a window has to be taken back, step by step, and forward again. The obvious way is to undo each edit on the mesh, or to keep a copy of it for each. The first needs an opposite for
every operation, and most have none: nothing puts back what a cut took away. The second needs much memory.

## Decision

**What is changed is the list of steps, not the mesh.** The mesh follows from the list ([ADR 0028](0028-a-model-can-be-a-list-of-steps.md)).

**A change is a place in the list, how many steps go there, and which come instead.** Applying it swaps the two, and then the change holds what went. So taking it back is applying it again. The seven
kinds of change, for steps and for sliders, are all this one operation, and what comes back is what was there, to the last letter.

**The functions are those that muharrir wants of a command.** AGNOS has a library for undo and redo, with save points and groups. katachi doesn't need it: the frontend brings it. One suite of the tests has
it, and goes back and forth through 200 random changes.

## Consequences

- **Positive** — Any change can be taken back, whatever the step does to the mesh.
- **Positive** — A history of thousands of changes is small.
- **Negative** — The mesh has to be made again after a change. Phase 7.3 makes that fast.
- **Negative** — Changes only fit the list as it was when they were made. A history keeps that order, and whoever applies them by hand has to.

## Alternatives considered

- **An opposite for every edit.** Dozens of functions, each with its own mistakes, and none for a cut or a reduction.
- **A copy of the list for each change.** Simple, and with a thousand steps and as many changes a million steps in memory.
