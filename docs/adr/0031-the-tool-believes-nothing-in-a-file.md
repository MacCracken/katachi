# 0031 — The tool checks any .glb, believes nothing that is in it, and says what it is

**Status**: Accepted
**Date**: 2026-12-30

## Context

`check` was only there for models that are katachi programs. The same mistakes are in files of other programs, and there nobody looks for them. Such a file comes from a stranger, and a model made in a window has no
program either that could have commands. Phase 7.4 makes a tool for both.

## Decision

**`katachi check` takes any `.glb`.** soorat's strict loader reads it first, so a file that isn't valid glTF is refused with a reason. Its meshes become parts of a mesh like any other, and
`katachi_check` looks at that. There is one check, and the same mistake has the same name wherever it is.

**Corners at the same place are one.** A file needs a vertex again for each normal and each place in the texture, so every sharp edge looks open in it. Exactly the same place is meant: a small gap is a hole, and
the tool is there to find it.

**Nothing in a file is believed.** Its size, the memory it takes and its triangles have limits, every number goes through the loader's checks, and a fuzzer feeds it damaged files.

**A list of steps has the commands of a model.** They are the same code: the list is what makes the mesh. So a list and a program can stand in for each other in any script.

**`katachi new` writes a project, or a list.** The files it writes are files in the repository that the gate builds and checks at the ends of their parameters. A new project names the versions that this one is
built with, and the version of the tool.

**A release has the tool for three platforms**, next to the sources.

## Consequences

- **Positive** — Whoever gets a model from somewhere knows in a second whether it is whole.
- **Positive** — A model can be made, checked and exported without a compiler.
- **Negative** — Many models of other programs have open edges and pieces that stand in each other, on purpose. The tool names all of it; what is meant is for people to say.
- **Negative** — Faces are counted by triangles there, as a file has nothing else.

## Alternatives considered

- **Corners that are nearly at the same place are one**, too. It would hide small gaps, and how small is a question that a check can't answer.
- **A reader of our own.** soorat has one that is strict and tested, and `katachi-view` has used it since M2.
