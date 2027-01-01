# 0038 — What is seen through and what glows is said in glTF's own terms

**Status**: Accepted
**Date**: 2026-12-30

## Context

A material had a color, metal and roughness. Windows, leaves, fences, lamps and screens need more, and kiran draws glass and holes from a `.glb` since its phase 8.1. Glow it doesn't read yet (it does since its 2.0.0). glTF 2.0 has two ways in which one sees through a surface, and one in which
it glows. Extensions add more, such as light that is bent by thick glass.

## Decision

- **`katachi_see_through` is glTF's `BLEND`, and `katachi_holes` its `MASK`.** A surface is one or the other, and what was said last holds. Without either it is solid, and the alpha of its color map means nothing.
- **`katachi_glow` gives a color and a strength.** Up to 1 they are glTF's emissive factor. More takes the extension `KHR_materials_emissive_strength`, which the file announces but doesn't require: who doesn't know it shows the plain
  color. A glow map glows by itself, without another call.
- **Files of models without any of this have the same bytes as before.**
- **`katachi-view` shows glass and holes**, and doesn't paint the inside of such a surface magenta: one sees it there without anything being wrong. A glow is drawn as an even brightness, and one that comes from a picture not at all, until
  soorat's newer pipeline is used.

## Consequences

- **Positive** — a lantern is one model: iron, glass, and a flame that shines through it.
- **Negative** — transparent surfaces are drawn over each other in some order, which is the program's trouble and can be seen where two of them cross. Leaves and fences are better with holes.
- **Neutral** — a glowing material lights nothing around it. A level puts a lamp there; baked light ([ADR 0022](0022-light-is-kept-at-the-corners.md)) doesn't take it into account.

## Alternatives considered

- **`KHR_materials_transmission`** for glass that bends light. No program of ours draws it, and a file that relies on it looks wrong everywhere else. It can be added beside this.
- **One call with a number for each of these.** `katachi_material` would have ten arguments, nine of which are nearly always the same.
