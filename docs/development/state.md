# katachi — Current State

> Refreshed every release. CLAUDE.md is preferences/process/procedures
> (durable); this file is **state** (volatile).

**Last updated**: 2026-12-27

## Version

`VERSION` says **0.1.0**, which is not released. It comes after M3 ([plan](plan.md#7-milestones)).

## Where it stands

- **M0 and M1 are done**: a model of basic shapes, with materials and parameters, becomes a glTF file.
- **M2 is next**: `katachi-view`, a picture from any `.glb`.
- No checks yet beyond what an operation refuses: `check` comes with M3.

## Toolchain

- **Cyrius pin**: `6.7.24` (in `cyrius.cyml [package].cyrius`)

## Source

11 modules, 2,160 lines in `dist/katachi.cyr`. Two examples.

## Tests

- 7 suites, run on x86_64, aarch64 (qemu) and Windows (wine)
- 3 sample models, the same bytes on all three, accepted by Khronos's validator 2.0.0-dev.3.10
- 1 fuzzer: 3,000 random models a run, every file read back by soorat, under poisoned memory
- `bash scripts/gates.sh` runs all of it in about half a minute

## Speed

`cyrius bench tests` on a Ryzen 7 5800H, 2026-12-27. A ball of 1,024 faces: made in 0.5 ms, written in 10 ms. One of 65,536 faces: 43 ms and 650 ms,
of which 470 ms are normals. From a saved change to a picture of the stool: about 1.7 s, 1.6 s of it compiling.

## Dependencies

- stdlib — see `cyrius.cyml`
- hisab 3.6.0 — exact vectors, and the triangulation of an outline
- soorat 2.1.0 — in the tests only: its strict glTF loader

## Consumers

- cyrius-mine-cart, from M3 ([ADR 0007](../adr/0007-mine-cart-first.md)). Nothing uses katachi yet.
