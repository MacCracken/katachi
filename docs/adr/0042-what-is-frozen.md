# 0042 — What is frozen, and what a gate holds to it

**Status**: Accepted
**Date**: 2026-12-31

## Context

Until 0.8.0 a call could get another name with any release, and several did ([ADR 0032](0032-a-call-says-what-it-is-about.md), [0037](0037-textures-go-on-chosen-faces.md)). Each time somebody had to follow. ayatsuri and tawami call the library, lists of steps will be saved by people who never
see its code, and a frontend will have panels that are built from its table of calls. So there has to be a day from which on nothing of that changes. It waited for kiran 2.0.0, so that the use of katachi's models there could still change a call, and
[what came up](../development/before-the-freeze.md) is settled.

A promise that nobody checks is broken by accident: by a new argument in the middle, or a constant that is put in where it belongs by its meaning.

## Decision

The maintainer decided on all of this as it was proposed (2026-12-31).

**Frozen with 0.9.0, until 2.0.0:**

- calls: their names, arguments, the order and the meaning of these, and what comes back
- constants and their numbers. Limits such as `KATACHI_MAX_SEGMENTS` may grow
- records: their names, and the fields that a comment explains, in their order. `KatachiBuf` and `KatachiExtra` stay as they are to the byte, as a program can have copies of them without katachi; a `KatachiMesh` and a `KatachiParams` fit into 4,096 bytes
- lists of steps: the steps, their keys and words, and what is meant when nothing is said. A list that runs today runs then
- the commands of a model and of the tool: words, options, exit codes, JSON, and the names of problems

**Not promised:**

- whatever begins with `_`, and fields that are called the library's own
- **the bytes of a model from one version to the next.** A repair may change them, and the CHANGELOG says so. On all targets they are the same ([ADR 0005](0005-same-bytes-on-every-target.md))
- texts for people: errors, descriptions, help
- how long something takes

**What may come later**, with 1.1 and after: new calls, steps, keys that may be left out, constants with new numbers, and fields at the end of a record. Between 0.9.0 and 1.0.0 there are only repairs.

**`docs/frozen.txt` has a line for each thing that is frozen**, and the gate compares it with the code. It is written by `scripts/frozen.sh` from the same comments and tables as [all calls](../reference.md). Whoever adds something writes the file again, and the
line shows in the commit. A line that goes away or changes is a mistake, or 2.0.0.

## Consequences

- **Positive** — a project can follow any 1.x without looking.
- **Positive** — the commit that would break something says so by itself, in a file that has no other purpose.
- **Negative** — names that turn out badly stay. A better one can only be added beside them.
- **Negative** — the gate sees names, types, numbers and defaults, and not what a call does. That is what the suites are for, and the sample models, whose bytes are compared.
- **Neutral** — a step has the numbers that it is given when nobody says them in the frozen file as well (`n0`), so a changed default is seen.

## Alternatives considered

- **Comparing with the bundle of the last release** instead of a file. It needs the network or git's history in the gate, and says nothing in the commit.
- **Promising the bytes of a model, too.** They have stayed since 0.1.0. But the next mistake in a normal or in a seam couldn't be repaired then.
- **A list by hand.** It would be forgotten.
- **Freezing only the functions.** Lists of steps are files that people keep, and a program can't be asked to convert them.
