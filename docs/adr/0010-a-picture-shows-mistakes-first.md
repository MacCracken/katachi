# 0010 — A picture shows mistakes first

**Status**: Accepted
**Date**: 2026-12-27

## Context

`katachi-view` is there to judge a model by, for people and for coding agents, who see one picture and not a model they can turn. Common
mistakes hide well in an ordinary picture. A missing or turned face just shows what is behind it, and it may be on the side one doesn't see.

## Decision

- **Without options, the picture is a sheet**: a large view from a corner, and small ones from the front, the right, the back, above and below.
- **The inside of a surface is magenta, and open edges are red.** Both can be seen only where a face is missing or turned the wrong way, or
  where a surface is open on purpose. Materials that glTF calls double-sided are left out.
- Their number stands on the sheet and in the program's answer. The exit code doesn't change: judging is `katachi check`'s work (M3).
- `--plain` leaves out the colors, the floor and the letters, for a picture to show around.

`katachi-view` is built on soorat 2.1.0 and its wgpu route.

## Consequences

- **Positive** — One command and one picture are enough to see a mistake. In the tests, three broken models show thousands of such pixels and a whole
  one shows none.
- **Negative** — A model that is open on purpose, such as a single wall, is full of warnings until its material says it is double-sided
  (`katachi_two_sided`, since M3).
- **Negative** — mabda has deprecated wgpu on AMD cards, and it prints a warning on each run. soorat can only leave wgpu when mabda compiles
  shaders for its own backends, which is planned for mabda 5. Until then it works; afterwards the software driver, which CI uses, goes with it.
- **Neutral** — soorat doesn't give a mesh its material or its node's place, so `katachi-view` reads both from the file itself.

## Alternatives considered

- **One view, and options for more.** Shorter to draw, but the mistake is on the other side.
- **The same colors as other viewers, and a list of mistakes in words.** Words don't say where. The list comes with `check`.
