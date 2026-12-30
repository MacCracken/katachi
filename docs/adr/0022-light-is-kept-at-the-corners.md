# 0022 — Baked light is one brightness at each corner, and everything is in its way

**Status**: Accepted
**Date**: 2026-12-29

## Context

Phase 5.5 is shading that is baked into the model, for games without light. cyrius-mine-cart draws its triangles itself and has no lamps. Others have lamps, but none for the dark under a table. It has to be
decided what is baked, where it is kept, and how it gets into a file.

## Decision

**There are two lights, and each is a call.** `katachi_light_sky` gives a corner as much light as it sees of the sky, `katachi_light_sun` that of a sun with hard shadows. Each adds to what is there. So a model
has one of them, both, or two suns.

**The sky is all around.** It isn't above, but wherever a face looks. A part may lie on its side in the game, and then what is above is something else. What this finds is how much of a place is hidden by
others, up to a distance that the model sets.

**All parts are in the way of light**, also when only one is lit. Triangles hide from both sides.

**A corner has one number.** Light has no color here. Corners that share a normal share their light, so it breaks at sharp edges and flows over round ones, as the light of a lamp would.

**The file has it as `COLOR_0`**, a grey that glTF multiplies the color of the material by. Only parts that were lit have it. A file without light has the bytes it had.

**Light is worked out from half a hundredth of the shortest edge beside the corner**, inside of its faces. Exactly on the corner nobody can say on which side of a wall it lies.

## Consequences

- **Positive** — soorat and every other reader show it without a word, and with lamps on top.
- **Positive** — It is as exact as the number of rays: under a disc and beside a wall it agrees with the formulas to half a hundredth with 1,024 of them.
- **Positive** — The same bytes on every target: the directions are fixed, and chance has no part in it.
- **Negative** — A shadow is only as fine as the faces it falls on. A large face in the sun, whose corners are all in the sun, shows no shadow in its middle. `katachi_cut` divides it.
- **Negative** — It is worked out once. An edit afterwards makes corners that know nothing of it and are as bright as can be. Light comes last, but for copies and `katachi_reduce`, which keep it.
- **Neutral** — A table of integers doesn't carry it yet. Nobody has asked for it.

## Alternatives considered

- **A picture of light**, in the places that 5.2 packs. Finer, and it needs a program that paints and a second texture in the renderer. The picture of the urn shows that the places are good for it.
- **A color for each corner**, from colored lamps. Three numbers for what one does nearly as well.
- **A sky above and dark ground below**, as outdoors. Wrong for whatever is turned later. A sun from above does much of it.
