# 001 — The plain math functions differ between targets

**Affects**: every function that computes a coordinate, a normal, a UV or a color.

The standard library has two families of the same functions. The plain ones (`f64_sin`, `f64_exp`, …) are within 1 ulp and are documented as
"NOT promised bit-identical across targets". ganita's functions ending in `_cr` are correctly rounded, so there is only one possible result.

Measured with cyrius 6.7.24 on x86_64 Linux, aarch64 (qemu) and Windows (wine), 2026-12-27:

| Function | Plain, x86_64 against aarch64 | Plain, x86_64 against Windows | `_cr`, all three |
|---|---|---|---|
| `exp`, `ln`, `atan` (200,000 inputs each) | **differ** | equal | equal |
| `tan` (200,000 inputs) | equal | equal | equal |
| `sin`, `cos` (1,000,000 inputs) | equal | equal | equal |

Two traps:

- **`sin` and `cos` look safe.** They matched here, but 62,843 of the 2,000,000 plain results are not the correctly rounded ones, and a later
  toolchain may round them another way.
- **f32 hides it.** After rounding to f32 no plain `sin` or `cos` differed from the exact one. A test on finished files can pass for a long time
  before one coordinate falls on the wrong side.

[ADR 0005](../adr/0005-same-bytes-on-every-target.md) therefore allows only the `_cr` functions. `+`, `-`, `*`, `/` and `f64_sqrt` are
correctly rounded by the processor and need no care.

To measure again: `scripts/probes/sincos.cyr` and `scripts/probes/transcendental.cyr`, built for each target.
