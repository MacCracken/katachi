# katachi — Current State

> Refreshed every release. CLAUDE.md is preferences/process/procedures
> (durable); this file is **state** (volatile).

**Last updated**: 2026-12-27

## Version

`VERSION` says **0.1.0**, which is not released. It comes after M3 ([plan](plan.md#7-milestones)).

## Where it stands

- **M0 is done**: repository, decisions, probes.
- **M1 is next**: the mesh, basic shapes, materials, parameters and the glTF writer.
- `src/main.cyr` is an empty header. The only working programs are the probes.

## Toolchain

- **Cyrius pin**: `6.7.24` (in `cyrius.cyml [package].cyrius`)

## Tests

- `tests/katachi.tcyr` — the scaffold's two assertions
- `tests/katachi.bcyr`, `tests/katachi.fcyr` — stubs
- `scripts/probes/bytes.sh` — the sample cup, the same bytes on three targets

## Dependencies

- stdlib — string, fmt, alloc, io, vec, str, syscalls, math, ganita, float_text, args
- test stdlib — assert, bench
- To come in M1: hisab 3.6.0

## Consumers

- cyrius-mine-cart, from M3 ([ADR 0007](../adr/0007-mine-cart-first.md)). Nothing uses katachi yet.
