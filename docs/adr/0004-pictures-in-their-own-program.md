# 0004 — Pictures come from a program of their own

**Status**: Accepted
**Date**: 2026-12-27

## Context

One has to see a model to judge it. soorat can draw it, but a program that uses the GPU needs more to build than cyrius: gcc, objcopy,
mabda's launcher and a static wgpu-native. soorat draws to a Wayland surface, and dhancha, the AGNOS widget toolkit, refuses Wayland.

## Decision

`katachi-view` reads a `.glb` and writes a PNG, without a window. A model never links to the GPU. A window is decided at M7.

## Consequences

- **Positive** — A model is built and checked with cyrius alone, on every target.
- **Positive** — The picture shows the exported file, as other programs will read it, not the mesh in memory.
- **Positive** — It works without a GPU. On Mesa's software driver the probe's picture differs from the GPU's by one brightness level at most,
  in 5.5 % of the pixels, and is the same on every run.
- **Negative** — Two programs and a file in between. In the probe, writing the file and drawing it took 0.2 s.
- **Negative** — mabda reports that its wgpu route on AMD cards is deprecated. `katachi-view` follows soorat when that changes.

## Alternatives considered

- **Drawing in every model.** Every model would need the GPU tools to build, and could not be built on machines without them.
- **A drawing routine of our own on the CPU.** It would show our idea of the materials, not soorat's, and soorat owns rendering.
- **A window first.** It would have to settle the Wayland question before there is anything to show.
