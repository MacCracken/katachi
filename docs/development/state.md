# katachi — Current State

> Refreshed every release. CLAUDE.md is preferences/process/procedures
> (durable); this file is **state** (volatile).

**Last updated**: 2026-12-27

## Version

`VERSION` says **0.1.0**, which is not released. It comes after M3 ([plan](plan.md#7-milestones)).

## Where it stands

- **M0 to M2 are done**: a model of basic shapes, with materials and parameters, becomes a glTF file, and `katachi-view` makes a picture of any
  `.glb` that shows its mistakes.
- **M3 is next**: real shapes, `check`, and mine-cart's cart.
- No checks yet beyond what an operation refuses: `check` comes with M3.

## Toolchain

- **Cyrius pin**: `6.7.24` (in `cyrius.cyml [package].cyrius`)

## Source

11 modules, 2,160 lines in `dist/katachi.cyr`. Two examples. `katachi-view` has 6 modules, about 1,600 lines.

## Tests

- 8 suites, run on x86_64, aarch64 (qemu) and Windows (wine)
- 3 sample models, the same bytes on all three, accepted by Khronos's validator 2.0.0-dev.3.10
- 2 fuzzers under poisoned memory: 3,000 random models a run, every file read back by soorat, and 6,000 damaged files for `katachi-view`'s reader
- 3 broken models that must show it, and 6 approved pictures, on a GPU or on Mesa's software driver
- `bash scripts/gates.sh` runs all of it in about half a minute

## Speed

`cyrius bench tests` on a Ryzen 7 5800H, 2026-12-27. A ball of 1,024 faces: made in 0.5 ms, written in 10 ms. One of 65,536 faces: 43 ms and 650 ms,
of which 470 ms are normals. From a saved change to the sheet of the
stool: about 2.4 s, 1.6 s of it compiling, or 2.0 s to a single view. On a machine with other work it can take twice as long. The sheet itself: 0.8 s on
the GPU, 1.5 s without one.

## Dependencies

- stdlib — see `cyrius.cyml`
- hisab 3.6.0 — exact vectors, and the triangulation of an outline
- soorat 2.1.0 — in the tests its strict glTF loader; for `katachi-view` its GPU half, with mabda 4.5.4, chitra 1.4.2 and kashi 1.5.0

## Consumers

- cyrius-mine-cart, from M3 ([ADR 0007](../adr/0007-mine-cart-first.md)). Nothing uses katachi yet.
