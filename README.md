# katachi

**katachi** (形, Japanese: shape, form) is a [Cyrius](https://github.com/MacCracken/cyrius) library for writing 3D models as programs. A
model has named parameters, can check itself, and exports glTF for games and other programs.

> **Status: 0.9.0.** Shapes, solids, editing, materials and textures, places in a texture, levels of detail, baked light, parameters, checks, pictures, glTF export and integer tables work.
> With 0.9.0 the calls are frozen: names, arguments, constants and lists of steps stay until 2.0.0 ([what that means](docs/adr/0042-what-is-frozen.md)). Older projects move with a script ([moving to 0.9.0](docs/guides/moving-to-0.9.md)). Until 1.0.0 there are only repairs.
> [cyrius-mine-cart](https://github.com/MacCracken/cyrius-mine-cart) runs with a cart made here, and [kiran](https://github.com/MacCracken/kiran) 2.0.0 shows models from `.glb` files in its levels.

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
build/lamp check                               # holes, flipped faces and other mistakes, by name
build/lamp build lamp.glb --set height=2       # write the model
```

[Writing a model](docs/guides/writing-a-model.md) explains the rest. `examples/` has a stool with parameters, every basic shape, what outlines become, what
pushing and insetting faces makes, a radio, six shapes laid flat, an urn in three levels of detail, a bracket for a shaft, a hand cart with a lantern, and the mine cart.

![A plate with holes, a vase, a pipe, a hull, steps and a disc with bolts](docs/images/solids.png)

## Without a compiler

A model can also be a list of the same calls, in CYML or TOML, with sliders and formulas. The tool `katachi` runs it, and writes it as a Cyrius program when you want to go on in code. It also looks for mistakes in
any `.glb`, whoever made it.

```sh
katachi build examples/mug.cyml mug.glb --set width=0.1
katachi check somebodys-car.glb --for kiran
katachi new lamp
```

![A blue mug with a handle](docs/images/mug.png)

This anvil was one box. Its 47 steps are what a hand would do in a window: cut, scaled, pushed, moved, cut open, mirrored and joined, with five sliders at the end of it ([examples/anvil.cyml](examples/anvil.cyml)).

![An anvil with a horn, a narrow waist and a square hole](docs/images/anvil.png)

This hand cart is a list of 107 steps, and most of its things are put on, under or beside each other, so that they stay there when a slider moves. The wheels hang on the cart and turn about their axles in a game, the lantern has glass, and its flame glows
([examples/handcart.cyml](examples/handcart.cyml)).

![A hand cart with two spoked wheels, and a burning lantern on a post](docs/images/handcart.png)

[The tool](docs/guides/using-the-tool.md) has all of its commands. This is what a window will save: [writing a program around katachi](docs/guides/writing-a-frontend.md) is about sliders, clicks and taking things back.

## Hard surfaces

This radio begins as boxes and cylinders. The rest is a few calls: its front is cut off leaning, panels are inset and pushed in, the hole in the handle is a bridge from one side to the other, and all
edges are taken off round ([examples/radio.cyr](examples/radio.cyr)).

![A red portable radio with a handle, a speaker with slats, two knobs and an antenna](docs/images/radio.png)

## Solids

This bracket was never drawn face by face. A plate, a foot and a boss are joined and flow into each other, then a bore and four holes for screws are cut, and only then there is a mesh. Its edges are exact, and
of 34,000 triangles 3,000 are left ([examples/bracket.cyr](examples/bracket.cyr)).

![A blue bracket for a shaft, with a bore of bare metal and four holes for screws](docs/images/bracket.png)

## For games

The urn is cut along seams and laid flat, all its pieces are packed into one texture, and its painting is computed texel by texel from where each lies on the urn. Two more levels of detail have a third and
a tenth of the triangles and use the same picture ([examples/urn.cyr](examples/urn.cyr)).

![An urn with two handles and painted bands, with 2,542, 846 and 254 triangles](docs/images/urn.png)

## A picture of it

```sh
build/katachi-view stool.glb stool.png
```

![A stool of oak with a cushion, from six sides](docs/images/stool.png)

The oak and the cloth are computed too, by [hada](https://github.com/MacCracken/hada).
[Pictures on a material](docs/guides/writing-a-model.md#pictures-on-a-material) says how they get onto the stool.

Mistakes stand out: the inside of a surface is magenta, and open edges are red. [Looking at a model](docs/guides/looking-at-a-model.md) has the
options, and how to build `katachi-view`.

## Why

- **Models are text.** They can be compared, reviewed, repeated, and changed by one number, by people and by coding agents.
- **The same bytes everywhere.** A model gives the same file on x86_64 Linux, aarch64 Linux and Windows, so a checksum tests it.
- **Made for games.** Few triangles, sharp edges, and room for the limits of the program that draws them.

katachi makes shapes, and is meant to be the library under a frontend for modeling and rendering
([plan](docs/development/plan.md#14-where-it-leads-a-frontend)). Drawing them in real time is [soorat](https://github.com/MacCracken/soorat)'s work, physics is
[impetus](https://github.com/MacCracken/impetus)'s, and games are built with [kiran](https://github.com/MacCracken/kiran).

## Documents

- [Roadmap](docs/development/roadmap.md): the work up to 1.0.0
- [Plan](docs/development/plan.md): scope, design and measurements
- [Decisions](docs/adr/README.md) and [notes on the code](docs/architecture/README.md)
- [Writing a model](docs/guides/writing-a-model.md) and [looking at a model](docs/guides/looking-at-a-model.md)
- [The tool `katachi`](docs/guides/using-the-tool.md): new models, checking any file, and lists of steps
- [Moving to 0.9.0](docs/guides/moving-to-0.9.md), [to 0.7.0](docs/guides/moving-to-0.7.md) and [to 0.6.0](docs/guides/moving-to-0.6.md): new names, and a script that brings older projects along
- [Writing a program around katachi](docs/guides/writing-a-frontend.md): a window that shows models and changes them
- [All calls](docs/reference.md): every function, record and constant, with its step in a list. [Each of them stays](docs/frozen.txt) until 2.0.0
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
