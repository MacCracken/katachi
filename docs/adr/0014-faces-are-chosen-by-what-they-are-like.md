# 0014 — Faces and edges are chosen by what they are like

**Status**: Accepted
**Date**: 2026-12-29

## Context

The edits of 0.2.0 work on some faces or edges of a part: this one is pushed out, those are rounded. Until now a model could only name a face by its number, which is right for one set of
parameters: with one more side on a cylinder, face 17 is another one. Other programs also read the mesh through private functions, because there were no public ones.

## Decision

A `KatachiChoice` holds faces or edges of one part. It begins with all of them, or with the edges around some faces, and each condition takes some away: where a face looks, how an edge
runs, how far the surface bends at it, whether it is open, what lies in a box, and what lies farthest in a direction. Two choices can be put together or taken from each other. What is left
goes to `katachi_paint_chosen`, `katachi_sharpen_chosen`, and to the edits from phase 4.2 on.

Reading has functions of its own, with numbers that start at 0 in each part, as `katachi_vertex` and `katachi_face` return them. An edge is named by the face and the corner where it starts.
What lies across it is worked out by `katachi_links` when somebody asks, and is not kept in the mesh.

`katachi_vertex_to` puts one vertex somewhere else. A program can't get the same by reading a mesh and making it again: the tip of a cone is marked inside the mesh, and nothing outside can set
that mark.

## Consequences

- **Positive** — A model says "what looks up" and stays right when its parameters change. The cart finds the bed of its tub that way, with the bytes it had.
- **Positive** — An edit needs only one kind of argument, and a frontend can keep a choice as what the user has marked.
- **Positive** — ayatsuri and other programs need no private function to read a mesh.
- **Negative** — A choice holds numbers, so it can be older than its part. Every use looks at each of them first, and one that doesn't fit is refused with `KATACHI_ERR_CHOICE`. One that fits by chance is
  not noticed. Since [ADR 0036](0036-a-choice-knows-when-it-is-too-old.md) it is.
- **Negative** — The links are worked out again for each condition that needs them. For 1,024 faces that is under a millisecond.
- **Neutral** — Angles and places have a tolerance: a thousand-millionth of a degree, or of the size. A part that was turned nine times by 40 degrees still has its upper side.

## Alternatives considered

- **A half-edge structure in the mesh**, always up to date. Every function that adds or moves faces would have to keep it right, and most models never ask for a neighbour.
- **A function of the caller that decides for each face.** It can do more, but it can't be written down, repeated or taken back, which the frontend needs (phase 7.2).
- **Names for faces**, given by the shapes: "top", "side 3". They say nothing about faces that an edit has made.
