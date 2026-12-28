# katachi

**katachi** (形, Japanese: shape, form) is a [Cyrius](https://github.com/MacCracken/cyrius) library for writing 3D models as programs. A
model has named parameters, can check itself, and exports glTF for games and other programs.

> **Status: not released.** Basic shapes, materials, parameters and glTF export work (M1), and so do pictures (M2). Real shapes, checks and the
> first release, 0.1.0, follow with M3. Names may still change.

## A model

```cyrius
include "src/lib.cyr"

fn declare(p: *KatachiParams) {
    katachi_number(p, "height", 1.2, 0.5, 3.0, "how high the lamp post is, in metres");
    return 0;
}

fn build(m: *KatachiMesh, p: *KatachiParams) {
    var height: f64 = katachi_param(p, "height");
    var iron = katachi_material(m, "iron", 0x3A3D40, 1.0, 0.6);
    var glass = katachi_material(m, "milk glass", 0xF4F1E8, 0.0, 0.2);

    var post = katachi_cylinder(m, "post", 0.03, height, 24);
    katachi_move(m, post, 0.0, height / 2.0, 0.0);
    katachi_paint(m, post, iron);

    var lamp = katachi_sphere(m, "lamp", 0.12, 32, 16);
    katachi_move(m, lamp, 0.0, height + 0.1, 0.0);
    katachi_paint(m, lamp, glass);
    return 0;
}

var r = katachi_main("lamp", &declare, &build);
sys_exit_group(r);
```

```sh
cyrius build lamp.cyr build/lamp
build/lamp params                              # the parameters, or as JSON with --json
build/lamp build lamp.glb --set height=2       # write the model
```

[Writing a model](docs/guides/writing-a-model.md) explains the rest. `examples/` has a stool with parameters, and every basic shape.

## A picture of it

```sh
build/katachi-view stool.glb stool.png
```

![A stool from six sides](docs/images/stool.png)

Mistakes stand out: the inside of a surface is magenta, and open edges are red. [Looking at a model](docs/guides/looking-at-a-model.md) has the
options, and how to build `katachi-view`.

## Why

- **Models are text.** They can be compared, reviewed, repeated, and changed by one number, by people and by coding agents.
- **The same bytes everywhere.** A model gives the same file on x86_64 Linux, aarch64 Linux and Windows, so a checksum tests it.
- **Made for games.** Few triangles, sharp edges, and room for the limits of the program that draws them.

katachi makes shapes. Drawing them in real time is [soorat](https://github.com/MacCracken/soorat)'s work, physics is
[impetus](https://github.com/MacCracken/impetus)'s, and games are built with [kiran](https://github.com/MacCracken/kiran).

## Documents

- [Plan](docs/development/plan.md): scope, design, milestones and measurements
- [Decisions](docs/adr/README.md) and [notes on the code](docs/architecture/README.md)
- [Writing a model](docs/guides/writing-a-model.md) and [looking at a model](docs/guides/looking-at-a-model.md)
- [Getting started](docs/guides/getting-started.md) for work on katachi itself

## Build

```sh
cyrius deps
cyrius build examples/stool.cyr build/stool
cyrius test                 # the suites
bash scripts/gates.sh       # everything CI runs, on three targets
```

## License

GPL-3.0-only, see [LICENSE](LICENSE).
