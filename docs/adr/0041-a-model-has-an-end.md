# 0041 — A model has an end

**Status**: Accepted
**Date**: 2026-12-30

## Context

How large a model could be was up to the machine. A list of steps can come from anybody, and three lines of it ask for 70 billion copies of a box. The program went on until the system ended it, or something else that ran beside it.

There was a second reason. An edge is noted as one word, from two numbers of vertices below 2³¹. Nothing saw to it that there were no more, so a model with more vertices would have had wrong edges.

The same holds for files. A `.glb` can put one mesh into any number of places, so its own size says little about how much it becomes.

## Decision

- **No array of a model takes more than 1 GB.** That is 22 million corners, 11 million triangles in faces of four corners, or 33 million vertices. Making, writing and checking the largest one takes about 5 GB. What would need more is refused with `KATACHI_ERR_MEMORY`, as if the machine had none left, and nothing changes.
- **`katachi check` looks at 4 million triangles and 12 million vertices, and `katachi-view` at 20 and 60 million**, counted when everything is in its place.
- **A list has 65,536 steps and 4,096 sliders at most** (`KATACHI_ERR_COUNT`).

## Consequences

- **Positive** — a file from anywhere ends in seconds or minutes, with a message, on a machine with 8 GB.
- **Negative** — nobody can make a model of 20 million triangles, even with the memory for it. What katachi is for has thousands.
- **Neutral** — it is a constant in one place (`src/buf.cyr`). It can be raised as far as numbers of vertices stay below 2³¹.

## Alternatives considered

- **A limit that the program sets**, such as `katachi_most(m, bytes)`. Each frontend would have to know that it needs one, and forget it. It can be added below this one.
- **A limit on time.** The same list would work on one machine and fail on another.
- **An error of its own for it.** Every caller treats it like memory that is refused: the last thing it did can't be done.
