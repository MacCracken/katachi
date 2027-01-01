# katachi: 3D modeler plan

> **ACCEPTED, 2026-12-27**: the maintainer chose the name (D1) and took D2 to D11 as proposed. **M0 is done**: the repository exists, the
> decisions are [ADRs](../adr/README.md), and the four [probes](#probes) are answered. **M1 is
> done** too: a model of basic shapes is written as a glTF file that soorat loads and Khronos's validator accepts. **M2 is done**
> as well: `katachi-view` turns any `.glb` into a sheet of pictures that shows its mistakes. **M3 is done**: outlines become solids, `check` names what is wrong, and cyrius-mine-cart
> runs with its cart from [examples/cart.cyr](../../examples/cart.cyr). It is released as
> 0.1.0. **M4 is done**, too: models are edited, and that is 0.2.0. So is **M5**, for games: places in a texture, levels of detail and baked light, and that is 0.3.0. And so is **M6**, solids, and that is 0.4.0. The [roadmap](roadmap.md) has the order of work from here to 1.0.0.

**In one sentence:** a Cyrius library for writing 3D models as programs, with tools that check them, show them and export them as glTF.

It fills the "3D Modeler / CAD" entry of the AGNOS application roadmap (priority 4). The idea of models as code, with named
parameters and automatic checks, comes from [bloodshot](https://github.com/anomalyco/bloodshot). None of its code is used.

---

## 1. What it is

### 1.1 How a model is made

A model is a small Cyrius program. The finished program is the model's own command-line tool:

```sh
./cup params --json                  # the parameters, with ranges and defaults
./cup check --set wall=0.4           # holes, flipped faces, thin parts, triangle count
./cup build cup.glb --set wall=0.4   # write the model
katachi-view cup.glb cup.png         # a picture of it
```

A sketch of the source; [examples/](../../examples/) has models to run:

```cyrius
fn cup(m, p) {
    var o: KatachiPath;                                  # half the wall's cross-section, inside and outside
    katachi_path_init(&o);
    katachi_path_to(&o, 0.0, 0.0);
    katachi_path_to(&o, 0.030, 0.0);
    katachi_path_to(&o, 0.034, katachi_param(p, "height"));
    katachi_path_to(&o, 0.031, katachi_param(p, "height"));
    katachi_path_to(&o, 0.027, 0.004);
    katachi_path_to(&o, 0.0, 0.004);
    katachi_lathe(m, "cup", &o, 48);
    return katachi_path_drop(&o);
}
```

This suits people who like code, and coding agents: text can be compared, reviewed, repeated and changed by one number.

### 1.2 The loop is fast enough

Measured on 2026-12-27 with a throwaway program on hisab 3.6.0 and cyrius 6.7.24 (Ryzen 7 5800H, one core). The model was a box
with a round hole, blended with a sphere:

| Step | Time |
|---|---|
| Compile after an edit, hisab's whole 4.4 MB bundle included | 0.9 s |
| Evaluate the shape at 64³ points | 0.09 s |
| Evaluate the shape at 128³ points | 0.65 s |

Only 2.4 % of the 128³ points were near the surface, so a mesher that skips empty space has far less to do. Changing a parameter
with `--set` needs no compile at all.

### 1.3 Who owns what

Bloodshot does everything in one repository. AGNOS already has owners for most of it, so the modeler takes only the first row:

| Area | Owner |
|---|---|
| **Shapes, mesh editing, UVs, model checks, glTF export** | **the modeler** |
| Vectors, curves, distance functions, triangulation | hisab |
| Real-time rendering, materials, glTF loading. Path tracing, if it is ever wanted | soorat |
| Physics, cloth, fluids | impetus, pravash |
| Images and textures | ranga, rasa. Getting textures ready for a game: hada (§1.5) |
| Video editing | tazama |
| Sound | dhvani, naad |
| Placing models in a game | salai, kiran |
| Bones and movements | [ayatsuri](https://github.com/MacCracken/ayatsuri) |
| Painting textures, also on a model | rasa, the image editor, has the brush; katachi says where on the picture the mouse points; the frontend joins the two |
| Sculpting with a brush | nobody yet. A library of its own (the maintainer, 2026-12-30), which takes a mesh from katachi and gives one back. It most likely begins with the port of salai, its first user, and gets its name then |
| CAD: exact curved surfaces, exchange by STEP | the second module of that same library (the maintainer, 2026-12-30), with a bundle of its own, so that a program with brushes doesn't carry it |

### 1.4 Where it leads: a frontend

The maintainer's goal, set on 2026-12-27: katachi is the library under an eventual frontend for 3D modeling and rendering, in the manner of Blender or
bloodshot.

What follows from it:

- **The frontend is a program and a repository of its own** ([ADR 0008](../adr/0008-name-license-toolchain.md)). katachi stays a library without a
  window, and a model still needs no GPU to be built and checked.
- **Rendering is part of the goal, and not of this library.** soorat draws; stills and films of high quality belong to the frontend and to soorat.
- **M7 becomes the first step of that frontend**, no longer a question of whether.

What it asks of katachi, to be kept in mind from M4 on:

- a public way to read a mesh: its vertices, faces, corners and edges. Today only the library's own functions can;
- edits that are single calls with numbers, so that a frontend can record them, repeat them and take them back (with muharrir).

Open, and decided before the frontend begins:

| Question | Why it matters |
|---|---|
| ~~What is a model that was made in the window: a program, a list of edits, or both?~~ Both ([ADR 0028](../adr/0028-a-model-can-be-a-list-of-steps.md)) | [ADR 0001](../adr/0001-models-are-programs.md) says a program. Edits by mouse have to become one, or stand beside it |
| How far does rendering go: single pictures, or animation and films too? | Animation is in none of the milestones (§9) |
| How does soorat's picture reach a window? | §7, M7 |
| Its name, and when it starts | The kiran port keeps priority |

### 1.5 Textures: a library of their own

AGNOS has most parts of a texture pipeline and nothing that joins them. Since 2026-12-27 it has a repository of its own:
[hada](https://github.com/MacCracken/hada) (肌, skin), whose first user katachi is.

katachi's part is small: a material that names its images, and the images in the `.glb`. Today it writes neither. That is phase 5.3 of the
[roadmap](roadmap.md), and the library's first use.

---

## 2. Decisions

| # | Question | Proposed | Not chosen |
|---|---|---|---|
| **D1** | Name | **katachi** (形, Japanese: shape, form). No repository of ours has it. Small projects elsewhere do: a font browser in the AUR, a Python package, an npm package | akriti (Sanskrit: shape), also an active Python library on the shape of data; zokei (造形, Japanese: shaped form); shilpa (शिल्प, Sanskrit: craft). murti is reserved for the ML idea |
| **D2** | **First consumer** | **cyrius-mine-cart**: a real game, whose cart and props are drawn by hand-written code today (§3) | kiran: its scenes can't name a model yet (§5, K1). cyrius-block-game: not started |
| **D3** | Form of a model | A Cyrius program that includes the library and gets its commands from it | A model language of our own: a second language to learn, document and debug |
| **D4** | Main representation | **Polygons with exact vertices.** Solids from distance functions come later, as a second way in (M6) | Solids first: easier to combine, but their meshes are dense and have no UVs, which is wrong for games |
| **D5** | Interchange format | **glTF 2.0 binary (`.glb`)** only | OBJ, STL, FBX: no AGNOS program needs them. They can be added when one does |
| **D6** | Pictures | A separate program, `katachi-view`, on soorat | In every model: a GPU program needs gcc, mabda's launcher and wgpu-native to build, and a model should need none of them |
| **D7** | Window | None in this library. `katachi-view` writes a PNG; the frontend of §1.4 has the window, from M7 on | A window first: soorat draws to a Wayland surface, dhancha refuses Wayland (§7, M7) |
| **D8** | Accuracy | f64 inside, rounded once to f32 on export. The same program and parameters give **the same bytes on every target** | Best effort: then no test could compare whole files |
| **D9** | Where new geometry code lives | In the modeler. It moves to hisab when a second project needs it | hisab from the start: its bundle is 4.4 MB, and every program that uses it compiles all of it |
| **D10** | License | GPL-3.0-only for the library and the tools. A windowed editor would be AGPL-3.0-only, as the first-party standards say | — |
| **D11** | Toolchain | cyrius 6.7.24, as hisab, soorat and muharrir | 6.8.0, which so far only mabda needs |

---

## 3. Start gate

The planning ledger does not allow a repository for an idea without a consumer. So this must hold first:

| # | Condition | Today |
|---|---|---|
| G1 | The maintainer accepts §2 | done, 2026-12-27 |
| G2 | **One consumer agrees to use one real model** (D2) | done, 2026-12-27: cyrius-mine-cart |
| G3 | hisab and soorat are released in Cyrius | done: 3.6.0 and 2.1.0 |

**Why mine-cart needs something extra.** It draws through the AGNOS kernel's triangle operation, with integer vertices, one
texture and no lighting. It can't read a `.glb`. So M3 added a second output: a Cyrius source file with the vertices as integer
tables. Any game without a glTF loader could use that.

The gate is open. The kiran port keeps priority.

---

## 4. What exists and what is missing

Checked in the sources on 2026-12-27.

| Need | There | Missing |
|---|---|---|
| Curves | hisab: Bezier, Catmull-Rom, B-spline, NURBS | — |
| Filling a flat outline | hisab `triangulate_polygon`: exact decisions, one simple outline. katachi fills outlines with holes since M3 | — |
| Mesh structure | hisab `halfedge_from_triangles`, neighbours, boundary test | triangles only, and it can't be edited |
| Basic shapes | soorat: cube, sphere, plane, cylinder. katachi has these, cone and torus since M1, and rounds a box since M4 | — |
| Solids | hisab: sphere, box and capsule distances; union, intersection, subtraction, smooth union. katachi has more shapes, and makes a mesh of a solid, since M6 | — |
| Repeatable math | the standard library's `ganita_f64_sin_cr` and the rest of that tier: correctly rounded, so equal on every target | — |
| Undo, redo, save points | muharrir 0.24.1 | — |
| glTF | soorat 2.1.0 reads it strictly; katachi writes it since M1 | — |
| Pictures | soorat: PBR, shadows, environment light, PNG from a render target | a program that sets up a scene around one model |

---

## 5. Requests to other projects

| # | Where | Request | Needed by |
|---|---|---|---|
| L1 | soorat | **Material values of a glTF.** `SrModel` gives each mesh its material's index, not its color, metalness and roughness. Until then `katachi-view` reads them from the file itself. **Answered by soorat 2.1.2**: `sr_load_gltf_model` | M2, worked around until its pin moves |
| L2 | soorat | **Node transforms.** The mesh loader ignores them; only skeletons use them. Until then the exporter applies every transform to the vertices. **Answered by soorat 2.1.2** with the same call. Since 0.7.0 a file has nodes with places ([ADR 0039](../adr/0039-what-hangs-goes-along.md)), and `katachi-view` follows them itself | M1, worked around until its pin moves |
| L3 | soorat, mabda | **The GPU route on AMD.** mabda reports that its wgpu route on AMD cards is deprecated, and soorat 2.1.0 uses it. Software Vulkan needs wgpu too. **Answered in M2** from their roadmaps: nothing yet. soorat moves when mabda compiles shaders for its own backends, planned for mabda 5; the old route works until then ([ADR 0010](../adr/0010-a-picture-shows-mistakes-first.md)) | M2, when soorat moves |
| L4 | soorat | **The mirror table together with glTF.** `sr_create_brdf_lut_texture` is only in the `gpu-optics` bundle, which can't be combined with `gpu-gltf`. Until then `katachi-view` makes its own by an approximation | M2, worked around |
| L5 | soorat | **More maps on a material.** Static meshes take a color map only. Normal, roughness, metalness, occlusion and glow maps are missing | bumps and changing roughness in `katachi-view`. Worked around since phase 5.3: it draws the average roughness, and no bumps. **Answered by soorat 2.1.2**: `SrModelPipeline` |
| K1 | kiran | **Models in scenes.** The scene format has no field for a model, and `MeshDesc` takes only a number. **Answered by kiran 2.0.0**: an entity or a prefab says `model = { source = "x.glb" }`, and its glass, holes and nodes are drawn. All 30 sample models were tried there on 2026-12-31 ([list](before-the-freeze.md#what-was-tried)) | kiran as a consumer |
| K2 | kiran | **Glow.** It reads neither the emissive factor nor `KHR_materials_emissive_strength` of a glTF, so a lamp is dark. **Answered by kiran 2.0.0**, which draws with soorat's `SrModelPipeline`: glow, also from a picture, bumps and shade | lamps and screens made here (0.7.0) |
| K3 | kiran, soorat | **The names of a model's parts.** A game can't ask for the piece "wheel" to turn it: soorat's `SrGltfPiece` and kiran's `KiranPiece` have a place and no name. Nor does either say what hangs on a part. Until then whatever turns by itself is a model of its own, on an entity that hangs on another one. **Planned in kiran 2.4.0**, and filed in soorat on 2026-12-31 (`the-names-of-a-models-parts`) | pivots and parts that hang (0.7.0) |
| K4 | kiran | **`kiran check` doesn't look at models.** A level whose `.glb` isn't there, or is broken, is "valid": only scripts are looked for. **Planned in kiran 2.0.2** | whoever puts models into levels |

Only K3 has been filed from here. Each is checked against the target's issues and CHANGELOG first.

---

## 6. Design

### 6.1 Parts

| Part | Contents | Needs |
|---|---|---|
| `dist/katachi.cyr` | meshes, shapes, editing, UVs, checks, parameters, glTF writer, the commands of a model | hisab, standard library |
| `dist/katachi-solid.cyr` | the same, and solids with their mesher (M6) | the same |
| `dist/katachi-steps.cyr` | the same, and models as lists of steps (M7) | the same, and abaco |
| `katachi` | the tool: `new` (a starter model), `check` for any `.glb`. With 0.5.0; a model checks itself since M3 | the above, soorat's glTF bundle |
| `katachi-view` | `.glb` to PNG | soorat's GPU bundles, mabda |

### 6.2 The mesh

- Faces with any number of corners, because bevels and subdivision work badly on triangles. Triangles are made on export.
- Vertices and faces live in arrays and are named by index. The order depends only on the calls made, never on a hash.
- Each corner has its own UV, and its own normal in the end, so a hard edge or a UV seam needs no doubled vertices while editing. Colors at
  the corners come with the baked shading of M5.
- Edges can be marked sharp. Normals are computed at the end, weighted by angle.
- An operation that would leave a broken mesh returns an error and changes nothing.

### 6.3 Checks

`check` prints text, or JSON with `--json`, and exits with an error if there are problems. Each has a fixed name, the part, and a position:

| Name | Meaning |
|---|---|
| `open_edge` | a hole, in a part declared closed |
| `flipped_face` | neighbours that disagree about which side is out |
| `shared_edge` | more than two faces on one edge |
| `flat_face` | a face without area |
| `self_overlap` | parts of the surface pass through each other |
| `thin_part` | thinner than the limit the model sets |
| `no_uv` / `uv_overlap` | texture coordinates missing, or used twice |
| `too_many_triangles` | over the budget the model sets |
| `bad_number` | infinite or not a number |
| `too_large` | more than kiran reads, and only when one asks for that (`katachi check FILE --for kiran`, since 0.9.0) |

---

## 7. Milestones

Each ends with the tests of §8, `cyrius audit`, benchmarks and the CHANGELOG. **M1 to M3 are the first useful release (0.1.0).**

| | Work | Done when |
|---|---|---|
| **M0** ✅ | Repository from `cyrius init`, the decisions as ADRs, the probes below | done, 2026-12-27 |
| **M1 First model** ✅ | the mesh, basic shapes, transforms, materials (color, metalness, roughness), normals, parameters, glTF writer, `build` and `params` | done, 2026-12-27: soorat loads the file, and it passes Khronos's glTF validator without a warning |
| **M2 Seeing it** ✅ | `katachi-view`: automatic framing, floor, three lights, several angles on one sheet, wireframe, normals | done, 2026-12-27: one command turns a `.glb` into a picture that shows a mistake |
| **M3 Real shapes** ✅ | outlines with holes; extrude, lathe, sweep and loft; mirror and repeat; simple UVs; all checks except `self_overlap` and `thin_part`; integer tables, in one order for a range of views ([ADR 0011](../adr/0011-rows-for-a-range-of-viewers.md)) | done, 2026-12-27: mine-cart runs with its cart from a model that shows at most 38 triangles at once, and `mine-cart --check` passes |
| **M4 Editing** ✅ | inset, bevel, extrude a face, cut, bridge, Catmull-Clark subdivision with sharp edges | done, 2026-12-29: [a radio](../../examples/radio.cyr) with rounded edges, in which `check` finds nothing |
| **M5 For games** ✅ | UV unwrapping and packing, baked vertex shading, levels of detail, the last two checks | one model with three levels of detail, its UVs without overlap |
| **M6 Solids** ✅ | more distance shapes, a mesher that skips empty space and keeps sharp edges, reduction to a triangle budget | the bracket of §1.2 as a closed mesh within its budget |
| **M7 Window** | katachi's half ✅ 2026-12-30: picking, lists of steps, speed, the tool. The frontend's first step (§1.4), in its own repository: turn the model with the mouse, sliders for its parameters, reload on save | katachi's half: `katachi-view` turns a list, moves a slider and marks a face. The window: decided then, see below |

**The window (M7).** Since 2.0 soorat has windows of its own on Wayland (`SrWindow`), without mouse or keyboard: the frontend would read those itself. The thoughts of 2026-12-27 were these: soorat needs a Wayland surface and dhancha speaks AGNOS's own protocol. The likely way out is to render without a
window, read the pixels back and draw them into a dhancha `CANVAS`. Whether that is fast enough is a probe for then. It should be
solved once, together with salai's viewport.

**Text to 3D** needs no milestone. A language model writes the program, `check` finds the mistakes, and `katachi-view` shows the
result. A tool for agents (through bote) can wrap these commands after M3.

### Probes

Run on 2026-12-27 with cyrius 6.7.24. The programs are in `scripts/probes/`. The sample is a cup turned from a profile in 48 segments: 672
triangles, closed, no face the wrong way, its volume right to 4 parts in 100 million.

| # | Question | Answer |
|---|---|---|
| P1 | Does a lathe with 48 segments give the same bytes on x86_64, aarch64 (qemu) and Windows (wine)? | **Yes.** One SHA-256 for all three files. It holds only with the correctly rounded functions: plain `exp`, `ln` and `atan` differ on aarch64 ([note 001](../architecture/001-plain-math-differs-between-targets.md)) |
| P2 | How long is the loop from saving a file to seeing the picture? Target: under 3 s | **1.3 to 1.5 s** with hisab's whole bundle compiled in, 1.1 to 1.3 s of it compiling. 0.4 to 0.5 s without hisab |
| P3 | Which vertex limits and number formats do mine-cart's integer tables need? | 43 to 47 triangles, positions in 1/256 of a render unit, UVs in 16.16, sorted from back to front. **M3 corrected the first and the last** ([note 002](../architecture/002-what-mine-cart-can-draw.md)) |
| P4 | Can `katachi-view` run without a GPU, on a software Vulkan driver, so that CI can use it? | **Yes**, on Mesa's llvmpipe 26.3.3, 0.4 s for a 960 × 720 picture. It differs from the GPU's in 5.5 % of the pixels, by one level of 255 at most. Each device gives the same file every time. Tried here with the Arch package, not yet in CI |

---

## 8. Testing

- **Exact answers.** The volume, area, and vertex and face counts of shapes with known formulas. For a closed mesh without holes through it, vertices − edges + faces = 2.
- **Independent reader.** Every exported file is loaded by soorat's strict loader and compared with the mesh it came from.
- **Same bytes.** One digest per sample model, equal on three targets.
- **Checks that fail.** For each name in §6.3 a model with that mistake, and one just inside the limit.
- **Hostile input.** `katachi check` reads files from strangers: a memory cap, a size limit and a fuzz target.
- **Pictures.** Broken models must show magenta and red, and a whole one neither. A few pictures are compared with approved ones: at most 25 in
  10,000 pixels may differ visibly, which leaves room for drivers.

---

## 9. Not planned

- Animation, simulation, sculpting with a brush, painting textures, rendering films: not in this library (§1.3). Bones and movements are
  [ayatsuri](https://github.com/MacCracken/ayatsuri)'s; the writer carries its numbers without knowing them ([ADR 0013](../adr/0013-vertices-carry-numbers.md)).
- CAD exchange (STEP) and exact curved surfaces: not in this library, but in the one for sculpting (§1.3).
- Topology optimization, which the roadmap entry mentions. It needs a stress solver on top of the modeler.
- Reading other formats for editing. A `.glb` can be checked and viewed, not turned back into a program.

---

## 10. Risks

| Risk | Handling |
|---|---|
| No consumer, and the project becomes a hobby of its own | the gate in §3; M3 ends in a running game, not in a demo |
| It takes time from the kiran port | the port has priority; nothing here blocks it |
| Bevel and `self_overlap` are known to be hard, with many special cases | M4 starts with edges where two or three faces meet and refuses the rest with an error |
| Writing coordinates blind is tedious for people | M2 comes second, before the shapes grow; M7 adds sliders |
| The preview needs more tooling than the models | D6 keeps it apart: a model can be built and checked without it |

---

## 11. Methods

The sources to cite in the code are in [sources](../sources.md).
