# 0009 — The first error stays in the mesh, and nothing happens after it

**Status**: Accepted
**Date**: 2026-12-27

## Context

Almost every call can fail: a radius of zero, a part that isn't there, no memory. Cyrius has no exceptions. A model is a long list of such
calls, and most people would not check each one. An unchecked failure that goes on would give a wrong model without a word.

## Decision

A mesh keeps the first error that happened to it, with the part and the face. From then on every operation on it does nothing.
`katachi_main` reports the error and writes no file. Functions that make something also return 0 or -1. An operation that fails leaves the
mesh as it was before the call. A list of parameters works the same way.

## Consequences

- **Positive** — A model reads as a list of what it makes, and still can't fail silently.
- **Positive** — The message names the first cause, not what followed from it.
- **Negative** — After an error the rest of the model isn't tried, so a model with two mistakes shows them one at a time.
- **Negative** — A program that wants to go on after a failure has to check `katachi_error` and start with a new mesh.

## Alternatives considered

- **A result from every call, to be checked.** Safe only when it is checked, and it would double the length of a model.
- **Ending the program.** Simple, but a library must not decide that for an editor or a server that uses it.
