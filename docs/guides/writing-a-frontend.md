# Writing a program around katachi

A model is a program ([writing a model](writing-a-model.md)). This is about the other side: a window, or another tool, that shows models and changes them. katachi has no window and doesn't draw, but
it has what such a program asks for.

## What is under the mouse

A picker is made once for each state of the mesh. Then it answers what a line of sight meets.

```cyrius
var p: KatachiPicker;
katachi_picker(&m, &p);

var s: KatachiSight;
var hit: KatachiHit;
katachi_sight(&s, &eye, &way, 0.0, 0.004);                    # eye and way: 3 f64 each
if (katachi_pick(&p, &s, KATACHI_FACE, &hit) == 1) {
    # hit.part and hit.face are under the mouse, hit.far metres away
}
katachi_picker_drop(&p);
```

| | |
|---|---|
| `KATACHI_FACE` | the first face that the line goes through. `hit.behind` is 1 when it is seen from its back |
| `KATACHI_EDGE` | the edge nearest to the line, by the face and the corner where it starts |
| `KATACHI_VERTEX` | the vertex nearest to the line: `hit.vertex` in `hit.part` |

An edge has no width, so the last two numbers of a sight say what is near enough: how many metres beside the line at the eye, and how many more for each metre from there. In a view with perspective
the first is 0, and the second is the size of a pixel at 1 metre times as many pixels as you want. For a picture `high` pixels high, seen at an angle of view `a` from top to bottom, one pixel is
`2 · tan(a / 2) / high`. In a parallel view the second is 0. Both leave out what is hidden behind a face
([ADR 0027](../adr/0027-an-edge-is-picked-as-it-is-seen.md)).

A click marks something. What is marked is a choice, and every edit takes one:

```cyrius
var marked: KatachiChoice;
katachi_choose_none(&m, hit.part, 0, &marked);                # 0: faces, 1: edges
katachi_choice_add(&m, &marked, hit.face, hit.corner);
katachi_extrude_chosen(&m, &marked, KATACHI_COAT, 0.02, 0);
```

`katachi_choice_take` takes one out again.
