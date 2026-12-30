# 0001 — A model is a Cyrius program

**Status**: Accepted. Since 2026-12-30 a model can also be a list of steps ([ADR 0028](0028-a-model-can-be-a-list-of-steps.md))
**Date**: 2026-12-27

## Context

A model has to be written down in some form: a scene file edited in a window, a small language of its own, or a program. The people who
will use katachi write code, and so do the coding agents that work for them. AGNOS games are Cyrius programs already.

## Decision

A model is a Cyrius program that includes `dist/katachi.cyr` and gets its commands from it: `params`, `check` and `build`. Its adjustable
numbers are named parameters with a range and a default, set with `--set name=value` without compiling again.

In scope: everything that makes the shape. Out of scope: a window for editing, until the plan's M7.

## Consequences

- **Positive** — A model can be compared, reviewed, repeated and changed by one number. Loops, functions and tests come for free.
- **Positive** — No parser to write, and none to defend against hostile input.
- **Negative** — Every change to the code needs a compile. Measured with hisab's whole bundle: 1.1 to 1.3 s
  ([plan](../development/plan.md#probes)).
- **Negative** — Running someone's model is running their program. A `.glb` is what one passes on, not the source.
- **Neutral** — People who prefer to draw need the window of M7, or another tool.

## Alternatives considered

- **A model language of our own.** A second language to design, document, debug and learn, and it would grow loops and functions anyway.
- **A data file with an editor.** It needs the window first, and a file of coordinates is hard to review or to change by one number.
