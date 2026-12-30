# 0032 — A call says what it is about, and one thing has one name

**Status**: Accepted
**Date**: 2026-12-30

## Context

After 1.0.0 no call changes its name or its meaning. Until 0.5.0 the calls had been named one phase at a time, and all of them were read together for the first time now: 236 functions, and 93 steps whose arguments are
keys in files. Some said the wrong thing: `katachi_error_image` also named a step, `KATACHI_ERR_KNOWN` meant that something is not known, and a `KatachiSolid` held many. Some things had two names: a slider went from
`least` to `most` and a parameter from `low` to `high`, and the tube of a ring was `tube` or `thick`. One word had three meanings: `far`. And `katachi_smooth` looked like something that is done to a mesh.

Three shapes stood in the way of what comes next. A choice was one of edges or not, with no room for vertices. The links of a part could be used on another part, without anybody noticing. And two functions returned 1
for success where all others that do something return an error code, which is 0 then.

## Decision

- **A call without a word for its subject is about the mesh.** Every other one names it: `katachi_path_circle`, `katachi_solid_box`, `katachi_steps_run`, `katachi_show_part`.
- **What does something returns an error code, or the number of what it made. What looks something up returns that**, or 1 and 0 when it writes it where the caller says.
- **Numbers begin at 1 for what has 0 as "none"**: parts, materials, pictures, solids. They begin at 0 for what is counted inside of something: vertices, faces, corners, steps, sliders.
- **An argument has the same name in the function, in the step and in the file.** `low` and `high` are the ends of a range, `distance` is one, `error` is how far a surface may be off, `tube` is the radius of a tube.
- **`what` is one of `KATACHI_FACE`, `KATACHI_EDGE` and `KATACHI_VERTEX`**, for picking and choosing alike.
- **What begins with `_` is the library's own**: functions, constants and now records as well.
- **Old names are gone.** `scripts/rename.sh` renames in a project and [a guide](../guides/moving-to-0.6.md) tells the rest.

The maintainer decided on the names, on `path_`, and against keeping the old ones (2026-12-30).

## Consequences

- **Positive** — the prefix tells what a record is needed for. Short words such as `smooth` stay free for the mesh.
- **Positive** — links and what they are used on can't disagree any more.
- **Negative** — ayatsuri and tawami have to run the script when their pins move. It names 9 files in the one and 4 in the other.
- **Neutral** — lists that were saved with 0.5.0 have to be converted. A list that isn't says what is wrong with it: the line, the step and the key.

## Alternatives considered

- **Old names as functions of one line until 1.0.0** — nobody would have to do anything now, and everybody later. The bundle would have two names for 20 calls.
- **Reading both keys in files** — the same, and a file would mean two things for one word: `far`.
- **Short names for outlines** — they are drawn in many lines, and `katachi_to` reads well there. But the name says nothing to somebody who hasn't read about outlines yet.
