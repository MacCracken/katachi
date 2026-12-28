# Getting started with katachi

For work on katachi itself. There is no library to use yet.

## Build and test

```sh
cyrius deps                                            # fill lib/ and cyrius.lock
cyrius build programs/smoke.cyr build/katachi-smoke    # does it compile and link?
cyrius test                                            # tests/*.tcyr
sh scripts/probes/bytes.sh                             # the sample model on three targets (qemu-aarch64, wine)
```

## Where things are

- `src/main.cyr` — the library. New modules go beside it and into `[lib] modules` in `cyrius.cyml`.
- `programs/smoke.cyr` — the smallest program that includes the library
- `scripts/probes/` — the experiments of M0
- `dist/katachi.cyr` — the bundle that other projects include, written by `cyrius distlib`

## Adding a function that computes

1. Compute in f64. Use only ganita's `_cr` functions for `sin`, `exp` and the like
   ([why](../architecture/001-plain-math-differs-between-targets.md)).
2. Test it against a known formula, such as a volume or an area, not against its own earlier output.
3. Name the source of the method in a comment, and add it to [sources](../sources.md).
4. Run the suite on three targets.
