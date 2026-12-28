# 0008 — Name, license and toolchain

**Status**: Accepted
**Date**: 2026-12-27

## Context

A new repository needs a name, a license and a pinned compiler. The first-party standards leave the name open, ask for GPL-3.0-only for
libraries and tools, and AGPL-3.0-only for desktop programs with a window.

## Decision

- **katachi** (形, Japanese: shape, form). Functions are `katachi_*`, constants `KATACHI_*`, internal names `_katachi_*`.
- **GPL-3.0-only** for the library and its tools. A windowed editor (M7) would be a repository of its own, under AGPL-3.0-only.
- **cyrius 6.7.24**, as hisab 3.6.0 and soorat 2.1.0.

## Consequences

- **Positive** — One compiler for katachi and everything it builds on.
- **Negative** — Others use the name too: a font browser in the Arch User Repository, a Python package and an npm package. A package for Arch
  would need another name for the package or the command if both should be installed together.
- **Neutral** — mabda's newest versions need cyrius 6.8.0. `katachi-view` uses the version that soorat pins.

## Alternatives considered

- **akriti** (Sanskrit: shape) is also an active Python library on the shape of data. **zokei** (Japanese: shaped form) and **shilpa**
  (Sanskrit: craft) were free. **murti** is reserved for an ML project.
