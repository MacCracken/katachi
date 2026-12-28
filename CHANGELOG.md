# Changelog

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [0.1.0] - Unreleased

### Added
- **mesh** — named parts of vertices and faces with any number of corners, made by hand or from shapes. The first error stays in the mesh, and
  an operation that fails changes nothing ([ADR 0009](docs/adr/0009-errors-stay-in-the-mesh.md)).
- **shapes** — box, plane, cylinder, cone, ball and torus. Rings are symmetrical to the last bit.
- **move** — move, turn and scale a part or all of them. Quarter turns are exact, and a mirrored part still faces outward.
- **normals** — smooth across a surface, broken at sharp edges, weighted by angle. `katachi_sharpen` finds sharp edges by angle.
- **material** — color, metal and roughness, with colors given as 0xRRGGBB.
- **glb** — glTF 2.0 binary files, the same bytes on x86_64, aarch64 and Windows.
- **params**, **run** — named parameters with ranges, and the commands `params` and `build` for every model.
- **katachi-view** — a picture from any `.glb`: a sheet of six views with floor, shadow and the file's materials, or one view. The inside of a
  surface is magenta and open edges are red. `--wire` shows the triangles, `--normals` the normals.
- Two examples: a stool with parameters, and every basic shape.
- `scripts/gates.sh`: suites and sample models on three targets, Khronos's validator, pictures of broken and whole models, and
  two fuzzers.
- The repository, from `cyrius init`, on cyrius 6.7.24.
- The [plan](docs/development/plan.md), eight [decisions](docs/adr/README.md) and two [notes](docs/architecture/README.md) on what the
  code has to respect.
- `scripts/probes`: the programs that answered the four questions of M0. They are no part of the library.
