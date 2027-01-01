# Moving to 0.9.0

For programs and lists of steps that were written for katachi 0.8.0. From an older one, read [moving to 0.7.0](moving-to-0.7.md) and [to 0.6.0](moving-to-0.6.md) as well; the script does all of them at once. This is the last time: what there is now stays until 2.0.0
([ADR 0042](../adr/0042-what-is-frozen.md)). Models come out with the same bytes.

```sh
bash scripts/rename.sh ../my-project             # says what it would change
bash scripts/rename.sh ../my-project --write     # changes it
```

It can be run twice. A project with bundles of its own writes them again afterwards, with `cyrius distlib`.

## New names

The script does all of these.

| Until 0.8.0 | Now | Why |
|---|---|---|
| `katachi_solid_init`, `katachi_solid_drop`, `katachi_solid_error` | `katachi_solids_init`, `katachi_solids_drop`, `katachi_solids_error` | they are about all solids of a `KatachiSolids` |
| `katachi_set(p, "width=0.1")` | `katachi_param_set(p, "width=0.1")` | it sets a parameter, or a slider |
| `katachi_slider(&s, "width", …)` | `katachi_steps_slider(&s, "width", …)` | it adds one to a list of steps |
| `KATACHI_SOLID` of a material | `KATACHI_OPAQUE` | it has nothing to do with solids |

## The other part comes second

| Until 0.8.0 | Now |
|---|---|
| `katachi_place(m, lamp, KATACHI_TOP, table, 0.0)` | `katachi_place(m, lamp, table, KATACHI_TOP, 0.0)` |

The script turns a call around when it names the side, as here. **One with the side in a variable it can't tell from one that is done already**, so it names the place, and you look. Such a call compiles either way, and with the old order it puts the wrong part
somewhere, or fails with `KATACHI_ERR_PART` or `KATACHI_ERR_SIZE`.

## In lists of steps

The script does these, too.

| Step | Until 0.8.0 | Now |
|---|---|---|
| `keep_bent` | `from`, `to` | `low`, `high` |
| `seen_from` | `side` | `aside`. `from` stays: it is where the viewer stands |
| `place` | the same | the same: a list goes by names |

A list that wasn't converted says what is wrong with it: the line, the step and the key. A program that puts steps together itself, with `katachi_step_set(&a, "from", …)`, needs the new names as well; the script names such places.

## What is new

- `katachi_refuse(m, "three drawers don't fit")` says that a model can't be made, and why ([writing a model](writing-a-model.md#when-something-is-wrong)). In a list it is `do = "refuse"`. Until now another library had to cause some error for that.
- `katachi check model.glb --for kiran` tells what kiran refuses ([the tool](using-the-tool.md#looking-for-mistakes-in-any-file)).
- A `KatachiProblem` has one more field at its end, `about`: a text that says more, or 0.
- A part with a pivot is in the right place when the model has bones.

katachi stands on hisab 3.6.2 now. A project that lists 3.6.0 itself should list that one.
