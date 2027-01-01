# The tool `katachi`

A model that is a program has its commands in itself ([writing a model](writing-a-model.md)). The tool `katachi` does what no such program can: begin a model, look at files from anywhere, and work with models
that are [lists of steps](writing-a-frontend.md#a-model-as-a-list-of-steps).

Each [release](https://github.com/MacCracken/katachi/releases) has it for x86_64 and aarch64 Linux and for Windows, one file that needs nothing else. Or build it here:

```sh
CYRIUS_DCE=0 cyrius build programs/katachi.cyr build/katachi
```

`CYRIUS_DCE=0` is for cyrius 6.7.20 to 6.7.24, whose dead-code elimination refuses a program that works out formulas.

## A new model

```sh
katachi new lamp                    # a folder lamp/ with a program, for cyrius
katachi new lamp.cyml               # a list of steps, which needs no compiler; or lamp.toml
```

Both are a bowl with four parameters, to be changed into something else. What is there already is never written over.

```sh
cd lamp && cyrius build && build/lamp build lamp.glb
```

## Looking for mistakes in any file

```sh
katachi check car.glb
katachi check car.glb --json --triangles 5000
katachi check car.glb --for kiran
```

It takes a `.glb`, or a `.gltf` with its data inside, whatever program wrote it, and names holes, faces that look inward or have no area, edges of three faces, surfaces that pass through themselves, and
faces without a place in a texture that they have. `--triangles` is how many there may be. The exit code is 0 when it finds nothing, 1 when it does or the file can't be read, and 2 for a wrong command line.

Each node of the file is a part, called what the node or its mesh is called, and faces are counted by triangles. Corners at exactly the same place count as one: a file has them several times, for each normal and
each place in the texture. A gap of a thousandth of a millimetre is a hole.

`--for kiran` also says what [kiran](https://github.com/MacCracken/kiran) 2.0.0 would refuse, as `too_large`: more than 32 MB of JSON, which is some 45,000 parts; more than 256 MB of shapes and pictures together; or more than 8,192 bones. A shape
that stands in many places counts once, with 48 bytes for each of its vertices. Two more limits can't be seen in one file: all models of a level may have 1 GB together, and all its pictures, unpacked, as much; and a picture that is wider than the
graphics card takes isn't shown.

Files can come from strangers. They have to be valid glTF, may be 256 MB large and have 4 million triangles and 12 million vertices, and are refused with a reason otherwise. What a name in them has for a terminal to obey is shown as `?`.
A large file takes its time, about 20 s for a million triangles. A fuzzer feeds it thousands of damaged files in every run
of the gate.

## Lists of steps

```sh
katachi params mug.cyml                              # its sliders, or as JSON with --json
katachi check mug.cyml --set width=0.1
katachi build mug.cyml mug.glb --set width=0.1 --set handle=0
katachi table mug.cyml mug.cyr                       # as integer tables, when it says where it is seen from
```

These are the commands that every model has, with the same options; `--images FOLDER` says from where its pictures are looked for.

```sh
katachi convert mug.cyml mug.toml                    # CYML to TOML, or back
katachi program mug.cyml mug.cyr                     # as a Cyrius program that makes the same file, to the last byte
```
