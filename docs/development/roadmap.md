# katachi — Roadmap

> The order of work. The [plan](plan.md) has the reasons, the design and the measurements; [`state.md`](state.md) says where it stands.

## Milestones

- [x] **M0 Preparation** — repository, decisions, probes (2026-12-27)
- [x] **M1 First model** — the mesh, basic shapes, transforms, materials, normals, parameters, glTF writer, `build` and `params`
      (2026-12-27). soorat loads the files, and Khronos's glTF validator accepts them.
- [x] **M2 Seeing it** — `katachi-view`: framing, floor, three lights, six angles on one sheet, wireframe, normals (2026-12-27).
      One command turns any `.glb` into a picture, and mistakes in it are magenta and red.
- [x] **M3 Real shapes** — outlines with holes; extrude, lathe, sweep, loft; mirror and repeat; simple UVs; checks; integer tables (2026-12-27).
      mine-cart runs with its cart from a model that shows at most 38 triangles at once.
- [ ] **Release 0.1.0** — tag it.
- [ ] **M4 Editing** — inset, bevel, extrude a face, cut, bridge, subdivision with sharp edges.
- [ ] **M5 For games** — UV unwrapping and packing, baked vertex shading, levels of detail, the last two checks. Proposed besides: images in
      materials and in the `.glb` ([plan](plan.md#15-textures-most-parts-exist-the-pipeline-doesnt)).
- [ ] **M6 Solids** — more distance shapes, a mesher that keeps sharp edges, reduction to a triangle budget.
- [ ] **M7 Window** — turn the model, sliders for its parameters, reload on save. The first step of the frontend, in a repository of its own.

**The goal beyond these**: a frontend for 3D modeling and rendering in the manner of Blender or bloodshot, with katachi as its library
([plan](plan.md#14-where-it-leads-a-frontend)).

## v1.0 criteria

- [ ] Every public function documented and tested, 80 % coverage or more
- [ ] The same bytes for every sample model on three targets, in CI
- [ ] Every check of the plan's §6.3 has a model that fails it and one that just passes
- [ ] `katachi check` fuzzed with hostile files
- [ ] Benchmarks recorded
- [ ] Two consumers in use
- [ ] A security audit in `docs/audit/`

## Out of scope for v1.0

- Animation, simulation, sculpting with a brush, painting textures, rendering films. The frontend may get some of them; the library doesn't
- CAD exchange and exact curved surfaces
- Reading other formats for editing
