# Moving to 0.7.0

For programs and lists of steps that were written for katachi 0.6.0. From an older one, read [moving to 0.6.0](moving-to-0.6.md) as well; the script does both at once.

```sh
bash scripts/rename.sh ../my-project             # says what it would change
bash scripts/rename.sh ../my-project --write     # changes it
```

## Textures on faces

`katachi_uv_fit` and `katachi_uv_flat` have lost the number of the face ([ADR 0037](../adr/0037-textures-go-on-chosen-faces.md)).

| Until 0.6.0 | Now | |
|---|---|---|
| `katachi_uv_fit(m, part, KATACHI_ALL, 0.0, 0.0, 1.0, 1.0)` | `katachi_uv_fit(m, part, 0.0, 0.0, 1.0, 1.0)` | the script does it |
| `katachi_uv_flat(m, part, KATACHI_ALL, KATACHI_Y)` | `katachi_uv_flat(m, part, KATACHI_Y)` | the script does it |
| `katachi_uv_scale(m, part, face, &out)` | `katachi_uv_size(m, part, face, &out)` | the script does it |
| `katachi_uv_fit(m, part, 3, …)` | choose the face, then `katachi_uv_fit_chosen(m, &c, KATACHI_EACH, …)` | the script names the place |
| `katachi_uv_flat(m, part, 3, KATACHI_Y)` | choose the face, then `katachi_uv_flat_chosen(m, &c, KATACHI_EACH, KATACHI_Y)` | the script names the place |

A face whose number is known for sure can be chosen by it:

```cyrius
var c: KatachiChoice;
katachi_choose_none(m, part, KATACHI_FACE, &c);
katachi_choice_add(m, &c, 3, 0);
katachi_uv_fit_chosen(m, &c, KATACHI_EACH, 0.0, 0.0, 0.5, 0.5);
katachi_choice_drop(&c);
```

In a list, a step `uv_fit` or `uv_flat` with `face = 3` becomes two: `choose_these`, or better one that says what the face is like, and `uv_fit_chosen`.

## Choices that are too old

A choice that was made before an edit which gives faces, edges or vertices other numbers is refused now, with `KATACHI_ERR_CHOICE`. It meant others before, without a word
([which edits do that](../adr/0036-a-choice-knows-when-it-is-too-old.md)). Choose again after the edit, or use the choice that the edit gives back.

A program that puts a `KatachiChoice` together by itself, field by field, has to begin with `katachi_choose_none`.
