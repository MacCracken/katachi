# 0007 — cyrius-mine-cart is the first user

**Status**: Accepted
**Date**: 2026-12-27

## Context

AGNOS doesn't start a library for an idea without a user. cyrius-mine-cart is a 3D game that runs today and draws its cart, crate and rider as flat
pieces placed by hand. kiran, the game engine, can't name a model in its scenes yet.

## Decision

M3 is done when mine-cart runs with its cart from a katachi model. The model has to fit how the game draws
([architecture note 002](../architecture/002-what-mine-cart-can-draw.md)): **at most 45 triangles on screen**, sorted from back to front, one
place in a 128 × 128 texture, no lighting.

## Consequences

- **Positive** — The first release ends in a running game, and its own check (`mine-cart --check`) judges the result.
- **Positive** — A tight budget keeps the first shapes honest.
- **Negative** — It proves little about lighting, normals or large models. The glTF path has only soorat and `katachi-view` as users until
  kiran can load models.
- **Neutral** — Changing mine-cart is work in that repository, on its maintainer's word.

## Alternatives considered

- **kiran.** The natural user, but its port to Cyrius has to come first, and then a field for models in its scenes.
- **cyrius-block-game.** Not started.
