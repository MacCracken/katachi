# Moving to 0.6.0

For programs and lists of steps that were written for katachi 0.5.0 or before. In 0.6.0 many things got the names that they keep
([ADR 0032](../adr/0032-a-call-says-what-it-is-about.md)). Models come out with the same bytes.

```sh
bash scripts/rename.sh ../my-project             # says what it would change
bash scripts/rename.sh ../my-project --write     # changes it
```

The script renames in programs, in documents and in lists of steps, and leaves `lib/`, `dist/` and `build/` alone. A project with bundles of its own writes them again afterwards, with `cyrius distlib`. At the end it names the places that somebody has to look at; they are
[below](#what-the-script-cant-do). It can be run twice.

## New names

| Until 0.5.0 | Now |
|---|---|
| `katachi_to`, `katachi_to3` | `katachi_path_to`, `katachi_path_to3` |
| `katachi_curve`, `katachi_curve3` | `katachi_path_curve`, `katachi_path_curve3` |
| `katachi_smooth`, `katachi_hole` | `katachi_path_smooth`, `katachi_path_hole` |
| `katachi_rectangle`, `katachi_circle` | `katachi_path_rectangle`, `katachi_path_circle` |
| `katachi_error_image` | `katachi_error_about` |
| `katachi_worked`, `katachi_worked_whole` | `katachi_formula`, `katachi_formula_whole` |
| `KatachiSolid` | `KatachiSolids` |
| `KATACHI_ERR_KNOWN` | `KATACHI_ERR_UNKNOWN` |
| `KATACHI_MAX_STEPS` | `KATACHI_MAX_BEVEL_STEPS` |
| `KATACHI_MAX_LISTED` | `KATACHI_MAX_LIST_STEPS` |
| `KATACHI_TABLE_MOST` | `KATACHI_MAX_TABLE_TRIANGLES` |
| `KATACHI_KEPT` | `KATACHI_MAX_KEPT` |

Codes and constants keep their values. Records that only the library uses begin with `_` now, such as `_KatachiFace`, as its own functions always did. What begins with `_` can change in any release.

## In lists of steps

| Step | Until 0.5.0 | Now |
|---|---|---|
| those of an outline | `do = "circle"` | `do = "path_circle"`, and so on |
| a slider | `least`, `most` | `low`, `high` |
| `cut` | `far` | `distance` |
| `reduce` | `far` | `error` |
| `solid_torus` | `thick` | `tube` |
| `choose_these` | `edges = true`, or nothing for faces | `what = "edge"` or `what = "face"` |

## What the script can't do

| Call | Now |
|---|---|
| `katachi_pack(m, material, texels, gap, how)` | `katachi_pack(m, material, how, texels, gap)` |
| `katachi_edge_sharp(m, &links, part, face, corner)` | `katachi_edge_sharp(m, &links, face, corner)`: the links know their part |
| `katachi_edge_bend(m, &links, part, face, corner, &out)` | `katachi_edge_bend(m, &links, face, corner, &out)` |
| `katachi_sight(…) == 1` | an error code like all others: `katachi_sight(…) == KATACHI_ERR_NONE` |
| `katachi_steps_explain(…) == 1` | the same |
| `katachi_choose_none(m, part, 1, &c)` | works as before; `KATACHI_EDGE` says what the 1 is |

A program that puts steps together itself, with `katachi_step_set(&a, "far", …)`, needs the new names of the arguments as well.
