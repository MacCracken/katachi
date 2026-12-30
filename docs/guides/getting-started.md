# Getting started with katachi

For work on katachi itself. To make models with it, see [writing a model](writing-a-model.md).

## Build and test

```sh
cyrius deps                                            # fill lib/ and cyrius.lock
cyrius test                                            # the suites on this machine
bash scripts/gates.sh                                  # everything: a few minutes
bash scripts/gates.sh models                           # one part of it
```

The gate runs the suites on x86_64, aarch64 (qemu-aarch64) and Windows (wine), compares the bytes of the sample models on all three with
`tests/golden/models.sha256`, checks them with Khronos's `gltf_validator`, fuzzes, and draws broken and whole models with `katachi-view`. What is not
installed is skipped by name. In CI (where `CI` is set) that is a failure, because nobody reads the log of a gate that passed.

On GitHub each part has a machine of its own ([ci.yml](../../.github/workflows/ci.yml)), and the platforms are real there: aarch64 runs on an aarch64 Linux, and the programs for Windows are built on Linux and
run on Windows. A tag makes a release ([release.yml](../../.github/workflows/release.yml)). It looks first whether CI has passed that commit on `main`, and runs it only when it hasn't; so push `main`,
wait until it is green, and then push the tag.

## Where things are

- `src/` — the library. A new module goes into `src/lib.cyr` and, in the same order, into `[lib] modules` in `cyrius.cyml`.
- `view/` — `katachi-view`. All but `draw.cyr` and `main.cyr` works without a GPU and is tested in `tests/view.tcyr`.
- `programs/katachi.cyr` — the tool, with `foreign.cyr`, which reads any `.glb`, and `starter/`, what `katachi new` writes
- `tests/lists/` — lists of steps that have every call of `src/calls.cyr`. A new function of the library gets a line there, and a step in one of them.
- `examples/` — models. Their bytes are checked, so a change in the library that moves a vertex shows.
- `tests/measure.cyr` — what the suites share. Begin a suite with `begin()` and end it with `done()`
  ([why](../architecture/003-leak-checks-need-poison-mode.md)).
- `programs/smoke.cyr` — the smallest program that includes the library
- `scripts/probes/` — the experiments of M0
- `dist/` — the three bundles that other projects include, written by `bash scripts/gates.sh bundles`

## Adding a function that computes

1. Compute in f64. Use only ganita's `_cr` functions for `sin`, `exp` and the like
   ([why](../architecture/001-plain-math-differs-between-targets.md)).
2. Test it against a known formula, such as a volume or an area, not against its own earlier output.
3. Name the source of the method in a comment, and add it to [sources](../sources.md).
4. Run `bash scripts/gates.sh`. When the bytes of a sample model were meant to change, run `bash scripts/gates.sh golden` and say so in the
   CHANGELOG.
5. When a picture was meant to look different, run `bash scripts/gates.sh pictures` and look at `tests/golden/*.png` before you commit them.
6. Run `bash scripts/gates.sh bundles`, so that `dist/` is current.
