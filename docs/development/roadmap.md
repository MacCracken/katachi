# katachi — Roadmap

> The order of work. The [plan](plan.md) has the reasons, the design and the measurements; [`state.md`](state.md) says where it stands.

## Milestones

- [x] **M0 Preparation** — repository, decisions, probes (2026-12-27)
- [x] **M1 First model** — the mesh, basic shapes, transforms, materials, normals, parameters, glTF writer, `build` and `params`
      (2026-12-27). soorat loads the files, and Khronos's glTF validator accepts them.
- [x] **M2 Seeing it** — `katachi-view`: framing, floor, three lights, six angles on one sheet, wireframe, normals (2026-12-27).
      One command turns any `.glb` into a picture, and mistakes in it are magenta and red.
- [ ] **M3 Real shapes** — outlines with holes; extrude, lathe, sweep, loft; mirror and repeat; simple UVs; checks; integer tables.
      *Done when* mine-cart runs with its cart from a model of at most 45 triangles. **Release 0.1.0.**
- [ ] **M4 Editing** — inset, bevel, extrude a face, cut, bridge, subdivision with sharp edges.
- [ ] **M5 For games** — UV unwrapping and packing, baked vertex shading, levels of detail, the last two checks.
- [ ] **M6 Solids** — more distance shapes, a mesher that keeps sharp edges, reduction to a triangle budget.
- [ ] **M7 Window** — turn the model, sliders for its parameters, reload on save. Decided then.

## v1.0 criteria

- [ ] Every public function documented and tested, 80 % coverage or more
- [ ] The same bytes for every sample model on three targets, in CI
- [ ] Every check of the plan's §6.3 has a model that fails it and one that just passes
- [ ] `katachi check` fuzzed with hostile files
- [ ] Benchmarks recorded
- [ ] Two consumers in use
- [ ] A security audit in `docs/audit/`

## Out of scope for v1.0

- Animation, simulation, sculpting with a brush, painting textures, rendering films
- CAD exchange and exact curved surfaces
- Reading other formats for editing
