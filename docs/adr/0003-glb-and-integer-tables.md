# 0003 — glTF binary is the format, with integer tables beside it

**Status**: Accepted
**Date**: 2026-12-27

## Context

A model must reach the program that draws it. soorat loads glTF 2.0 and refuses files that break the specification. The first user,
cyrius-mine-cart, has no loader and no floating point in its drawing: it hands integer vertices to the AGNOS kernel.

## Decision

`build` writes glTF 2.0 binary (`.glb`). A second output writes a Cyrius source file with the triangles as integers, for programs without a
glTF loader. No other format is written, and none is read back into a model.

soorat's loader ignores node transforms, so the exporter applies every transform to the vertices.

The order of the triangles was to be made for one view. It is made for a range of them now ([ADR 0011](0011-rows-for-a-range-of-viewers.md)).

## Consequences

- **Positive** — One open, specified format that other programs read too. soorat's strict loader is an independent check of the writer.
- **Positive** — The tables need no loader, no file at run time and no floating point.
- **Negative** — Two writers to test. The tables fix the unit, the order of the triangles and the place in the texture when they are written,
  so they belong to one game.
- **Neutral** — soorat doesn't yet give a mesh its material's values, only its index. A request is in the
  [plan](../development/plan.md#5-requests-to-other-projects).

## Alternatives considered

- **OBJ, STL or FBX.** No AGNOS program needs them. OBJ and STL also lose materials, and FBX has no open specification.
- **A glTF loader in mine-cart.** Its triangles must be sorted and fit a small budget in any case, which is better done once, before the build.
