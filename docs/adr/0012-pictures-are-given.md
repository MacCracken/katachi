# 0012 — katachi takes pictures as they are, and reads them when the model is built

**Status**: Accepted
**Date**: 2026-12-28

## Context

A material needs more than one color: a picture of it, of its bumps, and of where it is rough. They come from [hada](https://github.com/MacCracken/hada) or a
painter. The model is a program that runs anywhere, and its parameters are numbers.

## Decision

A material takes the bytes of a PNG or JPEG for its color, for its normals, and for occlusion, roughness and metalness in one. katachi puts them into the `.glb`
unchanged. It looks only at their first bytes, and keeps one that several materials use once.

A model names its files by their path in the project. They are looked for from the folder where the program is started, or from the one that `--images` names.

With a normal map the file gets tangents, made as MikkTSpace does.

## Consequences

- **Positive** — katachi needs neither hada nor a decoder. Any painter's pictures will do.
- **Positive** — A new picture needs no new build of the model.
- **Positive** — Programs that can't work out tangents show the bumps the right way. Khronos's validator warns about files without them.
- **Negative** — A model with pictures is no longer one file. Without them it fails, and says which one is missing.
- **Neutral** — The same model gives the same bytes as long as the pictures are the same.

## Alternatives considered

- **Building the pictures into the program**, with `[embed]` in `cyrius.cyml`. Tried on 2026-12-28 with three pictures of 512 × 512: every program of the
  project carries them and takes one to two seconds longer to build, and all together may not exceed 2 MB.
- **Computing the oak in the model itself.** The model would depend on hada, and every build would compute the same oak again.
- **Leaving out tangents.** glTF allows it, and leaves the work to each program that draws.
