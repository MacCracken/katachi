# katachi

**katachi** (形, Japanese: shape, form) is a [Cyrius](https://github.com/MacCracken/cyrius) library for writing 3D models as programs. A
model has named parameters, can check itself, and exports glTF for games and other programs.

> **Status: there is no library code yet.** The repository, the decisions and the first measurements are done (M0). The first release, 0.1.0,
> comes after M3.

## What it will look like

```sh
./cup params --json                  # the parameters, with ranges and defaults
./cup check --set wall=0.4           # holes, flipped faces, thin parts, triangle count
./cup build cup.glb --set wall=0.4   # write the model
katachi-view cup.glb cup.png         # a picture of it
```

## Why

- **Models are text.** They can be compared, reviewed, repeated, and changed by one number, by people and by coding agents.
- **The same bytes everywhere.** A model gives the same file on x86_64 Linux, aarch64 Linux and Windows, so a checksum tests it.
- **Made for games.** Few triangles, sharp edges, and room for the limits of the program that draws them.

katachi makes shapes. Drawing them in real time is [soorat](https://github.com/MacCracken/soorat)'s work, physics is
[impetus](https://github.com/MacCracken/impetus)'s, and games are built with [kiran](https://github.com/MacCracken/kiran).

## Documents

- [Plan](docs/development/plan.md): scope, design, milestones and measurements
- [Decisions](docs/adr/README.md) and [notes on the code](docs/architecture/README.md)
- [Getting started](docs/guides/getting-started.md) for work on katachi itself

## Build

```sh
cyrius deps
cyrius build programs/smoke.cyr build/katachi-smoke
cyrius test
```

## License

GPL-3.0-only, see [LICENSE](LICENSE).
