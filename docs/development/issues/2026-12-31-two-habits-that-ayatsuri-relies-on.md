# Two habits that ayatsuri relies on, and that the freeze doesn't name

**Status:** open
**Placement:** [ADR 0042](../../adr/0042-what-is-frozen.md), and the comments of `katachi_glb_with` (`src/glb.cyr`) and `katachi_vertex_number` (`src/read.cyr`).
**Discovered:** 2026-12-31, when katachi asked before its freeze what ayatsuri works around. The answer came after 0.9.0 was tagged.
**Severity:** Low: nothing is wrong. By the sources both hold in 0.9.0.
**Affects:** nobody today. ayatsuri 0.6.0 would be, if either changed.

## Summary

ayatsuri calls nothing of katachi that begins with `_`, and wants no call to be different. But it takes two things for granted that `docs/frozen.txt` and the comments don't say.

## 1. The form of what `katachi_glb_with` writes

ayatsuri adds bones and movements to the finished file, as its JSON has it (`_ayatsuri_join_files` in its `src/glb.cyr`). It counts on this:

- there is exactly one scene, and exactly one buffer, which has a `byteLength`;
- a node that shows a mesh has the member `mesh`, and none has a `skin`;
- the file has no `skins` and no `animations` of its own.

With more than one scene or buffer it refuses to write (`AYATSURI_ERR_FILE`). The other two it doesn't check. More nodes, accessors, views, materials and pictures do no harm, nor does another order.

## 2. The vertices of a part follow each other

`katachi_vertex_number(m, part, v)` is `katachi_vertex_number(m, part, 0) + v`. ayatsuri reads the places of a whole part that way when it works out weights (`_ayatsuri_surface` in its `src/warm.cyr`).

## What would do

A sentence for each in the comment of its call, and a line in ADR 0042. No code has to change. If a later version wants several scenes, or animations, in a file, a call or an option of its own for that would leave ayatsuri as it is.

## What ayatsuri does

Nothing, as long as both stay. It has katachi 0.1.2 in its manifest and wasn't run with 0.9.0.
