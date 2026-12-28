# Probes

Throwaway programs that answered the questions of M0. They are no part of the library. `scripts/gates.sh` now does what `bytes.sh` did, with
real models. The answers are in the [plan](../../docs/development/plan.md#probes).

| Run from the repository | Answers | Needs |
|---|---|---|
| `sh scripts/probes/bytes.sh` | P1: the same bytes on three targets | qemu-aarch64, wine |
| `cyrius build [--aarch64 or --win] scripts/probes/sincos.cyr build/probes/sincos` | P1: how plain and exact functions differ | the same |
| `sh scripts/probes/view.sh`, then `build/probes/view IN.glb OUT.png` | P4: a picture | gcc, objcopy, and checkouts of soorat and mabda beside this one |
| `sh scripts/probes/loop.sh hisab` | P2: the time from a change to a picture | the viewer, and a checkout of hisab beside this one |

For P4 without a GPU, set `VK_DRIVER_FILES` to the `lvp_icd.json` of Mesa's software driver (Arch: `vulkan-swrast`).
