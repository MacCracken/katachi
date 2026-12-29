# 0013 — Vertices carry numbers that katachi doesn't understand

**Status**: Accepted
**Date**: 2026-12-28

## Context

[ayatsuri](https://github.com/MacCracken/ayatsuri) gives models bones. In a glTF file each vertex then needs the numbers of its bones and their weights. The writer joins corners
into the vertices of the file, and only it knows which vertex of the mesh each one comes from. Animation is not in this library ([plan](../development/plan.md), §9).

## Decision

`katachi_glb_with` takes numbers for every vertex of the mesh, one to four of a kind, with a name. The writer copies them to the vertices of the file, after its own attributes, and writes the name as it is. It
doesn't know what they mean. The maintainer decided so on 2026-12-28, when ayatsuri had tried this way and another.

What a file can't hold is refused: no data, a kind that glTF has for no vertex, numbers that end between two words, a name that katachi writes itself or that comes twice.

## Consequences

- **Positive** — Bones, colors at the corners (phase 5.5) and whatever else a program knows about a vertex go the same way.
- **Positive** — A file without such numbers has the bytes it had.
- **Positive** — Animation stays out: skins, bones and movements are added to the finished file by ayatsuri.
- **Negative** — A caller can write numbers that make no sense, such as weights that don't sum to 1. Khronos's validator tells.
- **Negative** — The order of the vertices in the mesh is a promise now: part after part, each in the order it was made.
- **Neutral** — Numbers of 1 or 2 bytes get a `byteStride`. The published edition of glTF 2.0 doesn't ask for it, the newer text does, and soorat refuses files without.

## Alternatives considered

- **Leaving it to ayatsuri**, which can find the vertices again by their faces. It works, and was tried for 11,602 vertices without a mistake, but it relies on the order of the faces in the
  file, which is nobody's promise.
- **Writing bones and movements here.** katachi would have to know what they are.
