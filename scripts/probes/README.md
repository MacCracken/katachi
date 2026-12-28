# Probes

Throwaway programs that answered the questions of M0. They are no part of the library. `scripts/gates.sh` now does what `bytes.sh` did, with
real models. The answers are in the [plan](../../docs/development/plan.md#probes).

| Run from the repository | Answers | Needs |
|---|---|---|
| `sh scripts/probes/bytes.sh` | P1: the same bytes on three targets | qemu-aarch64, wine |
| `cyrius build [--aarch64 or --win] scripts/probes/sincos.cyr build/probes/sincos` | P1: how plain and exact functions differ | the same |
| `sh scripts/probes/loop.sh hisab` | P2: the time from a change to a picture | `katachi-view`, and a checkout of hisab beside this one |

P4's program has become `katachi-view` ([looking at a model](../../docs/guides/looking-at-a-model.md)).
