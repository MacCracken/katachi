# 0028 — A model can also be a list of steps, which a program can take in and can be written from

**Status**: Accepted (the maintainer, 2026-12-30: "both", in CYML and TOML, with abaco's formulas)
**Date**: 2026-12-30

## Context

A model is a Cyrius program ([ADR 0001](0001-models-are-programs.md)). That suits people who write code, and coding agents. In a window every click is a change of the model, and compiling takes two
seconds. So what somebody makes with a mouse needs another form, and it has to be decided how the two live together.

## Decision

**A list of steps stands beside the program.** Each step is one call of the library, by the name of the function and of what it takes, so whoever knows the one knows the other. The guide for models is
the guide for lists. katachi runs a list without a compiler, and the mesh is what the same calls in a program make, to the last byte.

**The way leads from both sides to the other, and only one way is one-way.** `katachi_steps_file` runs a list inside a program, on what the program has made, so that a coded model can be finished with a
mouse. `katachi_steps_program` writes a list as a program, for whoever wants loops and functions. A program never becomes a list.

**The library's calls are a table** (`src/calls.cyr`). Steps are checked, run, saved and written as a program by it, and a frontend can build its panels from it. A new function of the library needs one
line there.

**Things have names.** What a step makes gets a name, and later steps use that. A name can be had once. Of several parts with the same name, as copies are, `leg:2` is the second.

**Numbers can be formulas** with the names of sliders, worked out by abaco: the exact number, rounded once. A program written from a list calls the same abaco (`katachi_formula`), so it keeps its
formulas as well as its bytes. abaco is an optional dependency, and only `dist/katachi-steps.cyr` needs it.

**A file is CYML or TOML**, as kiran's scenes are, and bayan reads both. In CYML a step can have a text below it.

**A list is harmless.** It can only make a model. The pictures that it names lie in the folder the program looks in, or below it, so that a list from somewhere else can't look around. A file with a
mistake is refused as a whole, and the first step that fails ends a run, as [ADR 0009](0009-errors-stay-in-the-mesh.md) has it. Both say where and why.

## Consequences

- **Positive** — A click shows at once, and can be taken back ([ADR 0029](0029-a-change-holds-what-comes-in-its-place.md)).
- **Positive** — Nobody is stuck on one side: a list can go on as code, and code with a mouse.
- **Positive** — The gate runs lists that have every call of the table, writes them as programs, compiles those, and compares the bytes. A wrong line of the table can't stay.
- **Negative** — Two forms to test and to explain.
- **Negative** — A step that was clicked on a face knows its number. When a slider gives the part other faces, `choose_these` refuses, and somebody has to click again or say what the face is like
  ([ADR 0014](0014-faces-are-chosen-by-what-they-are-like.md)). A guess would be wrong without a word.
- **Neutral** — A list has no loops. `repeat` and `around` make rows and rings, and what needs more is better a program.

## Alternatives considered

- **Only programs**, which the window writes. Every click would wait for the compiler, and everybody would need it.
- **Only lists for the window**, with no way to or from a program. Less work, and two worlds that never meet.
- **Arithmetic of our own** instead of abaco's. A formula would then have the last digit that Cyrius' own arithmetic gives, and a written program wouldn't need abaco. But AGNOS has a library for this,
  with functions and good errors, and with `katachi_formula` the bytes are the same anyway.
