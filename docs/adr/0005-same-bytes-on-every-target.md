# 0005 — The same model gives the same bytes on every target

**Status**: Accepted
**Date**: 2026-12-27

## Context

If the result may vary, a test can only ask whether two files are close, and somebody has to decide how close. If it may not, one checksum
tests a whole model. Other AGNOS libraries, such as muharrir, already promise it for x86_64 Linux, aarch64 Linux and Windows.

The standard library's plain functions don't promise that. Measured on cyrius 6.7.24, `f64_exp`, `f64_ln` and `f64_atan` give other results
on aarch64 than on x86_64 ([architecture note 001](../architecture/001-plain-math-differs-between-targets.md)).

## Decision

The same program with the same parameters writes the same bytes on every target.

- Everything is computed in f64 and rounded once to f32 when it is written.
- `sin`, `cos`, `exp` and the like come from ganita's correctly rounded functions, the ones ending in `_cr`, never from the plain ones.
- The order of vertices and faces follows from the calls made, never from a hash or an address.
- Files carry no date, path or host name.

## Consequences

- **Positive** — One checksum per sample model, equal on three targets. A cup of 672 triangles already does it.
- **Positive** — A changed checksum means a changed model, so nothing changes unseen.
- **Negative** — A repair to a formula changes the checksums of the models that use it. The CHANGELOG has to say so.
- **Negative** — A dependency that uses the plain functions would break the promise. Each one is checked before it is used.

## Alternatives considered

- **Close enough.** Cheaper to promise, but then every test needs a tolerance, and small errors hide inside it.
- **The plain `sin` and `cos`.** They matched in 1,000,000 angles on all three targets. That is luck to rely on: their documentation
  says they may differ.
