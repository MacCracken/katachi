# Texture library: plan

> **PROPOSED, 2026-12-27.** The maintainer decided that it gets a repository of its own. Open are the name (D1) and D2 to D9. Nothing is scaffolded.
> This file moves to the new repository with M0. Below, the library is called by its proposed name, **hada**.

**In one sentence:** a Cyrius library and a command that turn painted or computed images into the textures a game loads, with mipmaps, compressed for
the graphics card and checked.

---

## 1. What it is

### 1.1 How it is used

```sh
hada convert oak.png oak.ktx2 --kind color        # mipmaps, BC7, one file
hada convert bumps.png bumps.ktx2 --kind normal --from height
hada check textures/                              # wrong sizes, wrong kinds, seams
```

A texture can also be computed. It is then a small program with parameters, as a katachi model is:

```sh
./oak params
./oak build out/ --set rings=14 --set size=1024   # color, normal and roughness together
```

The kind decides the rest. Colors are averaged in linear light, normals are made unit length again on each mipmap, and roughness is never treated as
a color. Doing this by hand is where textures go wrong.

### 1.2 What is there and what is missing

Checked in the sources of all repositories on 2026-12-27.

| Step | There today | Missing |
|---|---|---|
| Read PNG, JPEG, BMP, GIF | chitra 1.4.2 | — |
| Write PNG, JPEG | selah 1.1.0 (`selah_encode_rgba`) | — |
| Colors, resizing, filters | ranga 2.5.0 | averaging for mipmaps, if its resizing doesn't do (P2) |
| Mipmaps | soorat, for the square faces of an environment only | any image, by kind |
| Compress for the graphics card | mabda 4.5.4: BC1, BC3, BC4, BC5, BC7, on the CPU | speed for BC7 (§1.3) |
| Load KTX2 and DDS | mabda | — |
| Write KTX2 | mabda's tests build some by hand | the writer |
| Normal maps from heights, several maps in one image, atlases | — | all |
| Noise | hisab | patterns: rings, grain, bricks |
| Something that runs the steps by kind | — | all. kiran's `PreprocessPipeline` only writes a log line, and its port keeps it so |

### 1.3 What the compressors cost

Tried with a throwaway program on 2026-12-27: mabda's bundle builds into a plain Cyrius program in 2.2 s, and its compressors run without a graphics
card. One 512 × 512 image with noise, one core of a Ryzen 7 5800H that had other work:

| Format | Time | For |
|---|---|---|
| BC1 | 0.02 s | drafts, colors without alpha |
| BC5 | 0.6 s | normals |
| BC7 | **11.5 s** | colors in the finished game |

BC7 at that speed takes minutes for a texture of 2048 × 2048. So drafts use BC1, blocks are shared out over the cores, and a file that has not
changed is not compressed again. A faster mode is a request to mabda (§5).

---

## 2. Decisions

| # | Question | Proposed | Not chosen |
|---|---|---|---|
| — | Home | **A repository of its own.** Decided 2026-12-27 | kiran: a game should load finished files. katachi: it makes shapes. ranga: it knows no GPU formats |
| **D1** | Name | **hada** (肌, Japanese: skin, the surface of a thing; smiths call the grain of a blade's steel so). Beside katachi, form. No repository of ours, nothing in the AUR or on PyPI; a small npm package has it | kime (肌理, texture, the closest in meaning): the name of a Korean input method. tvacha (त्वचा, Sanskrit: skin): free as well. mokume (木目, wood grain): used on PyPI |
| **D2** | First user | **katachi 0.3.0**, phase 5.3: the stool in oak, shown by `katachi-view` | kiran: its port comes first. The frontend: not begun |
| **D3** | Form | A library and a command, both plain Cyrius: no graphics card, no gcc | Only a library: a game's build wants a command |
| **D4** | Computed textures | Programs with parameters, as katachi's models | A graph of nodes: needs a window, and can come from the frontend later |
| **D5** | Files | KTX2 for the graphics card, PNG for glTF | DDS: mabda loads both, one is enough to write |
| **D6** | Compression | BC7 for colors, BC5 for normals, BC4 for one channel, BC1 for drafts | ASTC and ETC2, for phones: nothing in AGNOS writes them |
| **D7** | Accuracy | The same input gives the same bytes on every target, as in katachi | Best effort: no test could compare files |
| **D8** | New pixel code | Starts here, and moves to ranga when a second project needs it (katachi's [ADR 0006](../adr/0006-new-geometry-starts-here.md), for pixels) | ranga from the start |
| **D9** | License, toolchain | GPL-3.0-only; cyrius 6.7.24 and mabda 4.5.4, as soorat | — |

---

## 3. Start gate

| # | Condition | Today |
|---|---|---|
| G1 | The maintainer accepts §2 | open |
| G2 | One user agrees to use one real texture (D2) | open, with G1 |
| G3 | chitra, ranga, selah and mabda are released in Cyrius | done |

The kiran port keeps priority. Phase 5.3 of katachi needs no unwrapping: the stool can take a texture with `katachi_uv_box` today, so hada doesn't have
to wait for katachi 0.2.0.

---

## 4. Milestones

Each ends with its tests on x86_64, aarch64 and Windows, `cyrius audit`, benchmarks and the CHANGELOG. **M1 to M3 are the first release, 0.1.0.**

| | Work | Done when |
|---|---|---|
| **M0** | Repository from `cyrius init`, the decisions as ADRs, the probes below | the probes are answered |
| **M1 One image** | read, mipmaps in linear light, BC1 and BC7, write KTX2; `convert` | Khronos's `ktx validate` accepts the file, mabda loads it, and its picture is the PNG's within a set limit |
| **M2 Kinds** | color, normal, packed roughness and metalness, height; normal maps from heights; BC4 and BC5; `check` | each kind has an image that is treated wrongly without its kind, and right with it |
| **M3 Computed textures** | patterns that repeat without a seam, parameters, all maps of a material at once | katachi's stool is made of oak, and `katachi-view` shows it. **Release 0.1.0** |
| **M4 A whole folder** | rules by name or folder, only what has changed, several cores, a report as JSON; atlases; pixels as a Cyrius source file for games without a loader | a game builds its textures with one command. **Release 0.2.0** |
| **M5 In the engine** | kiran's `PreprocessPipeline` calls it, after the port | a scene in kiran loads a KTX2 file made here |
| **1.0.0** | hardening pass, security audit, names settled, two users | |

### Probes

| # | Question |
|---|---|
| P1 | How much faster is BC7 on eight cores, and with fewer of its modes? How much worse does that look, in dB? |
| P2 | Does ranga's resizing average well enough for mipmaps, in linear light and to the same bytes on every target, or is the average written here? |
| P3 | Which fields of KTX2 does `ktx validate` (KTX-Software 4.4.2) insist on for a mipmapped BC7 file in sRGB? |
| P4 | How large does a tool become that uses chitra, ranga, selah and mabda's whole bundle, and how long does it compile? |

---

## 5. Requests to other projects

Nothing has been filed. Each is checked against the target's issues first.

| # | Where | Request | Needed by |
|---|---|---|---|
| T1 | mabda | **A faster BC7**: fewer modes tried, or blocks compressed by the caller's threads | M1, worked around with drafts in BC1 |
| T2 | mabda | **The compressors as a bundle of their own.** They need no graphics card, and the whole bundle has 2.7 MB | M1, worked around |
| T3 | soorat | **More maps on a static mesh.** It takes a color map only; skinned meshes a normal map as well (katachi's [L5](plan.md#5-requests-to-other-projects)) | normals and roughness of the oak in a picture |
| T4 | soorat | **KTX2 as a material's texture.** Its glTF loader takes PNG and JPEG, as glTF 2.0 itself does | M5 |

---

## 6. Testing

- **Exact answers.** Mipmaps of images whose averages are known; a slope's normal from its formula.
- **Independent readers.** Khronos's `ktx validate` and mabda's loader read every file.
- **Same bytes.** One digest for each sample, equal on three targets.
- **Quality.** Each compressed image is unpacked again and compared, with a limit for each format in dB.
- **Hostile input.** Images come from strangers: a limit on size and memory, and a fuzzer.

---

## 7. Not planned

- Painting textures: that is rasa's work, or the frontend's.
- ASTC, ETC2 and Basis Universal; HDR textures in BC6H, which mabda doesn't write.
- Loading only the parts in view (streaming, virtual textures): that is on soorat's roadmap.
- Video.

---

## 8. Risks

| Risk | Handling |
|---|---|
| BC7 is too slow for daily work | drafts in BC1, several cores, nothing done twice; T1 |
| It grows into an image editor | §7; it changes images only on the way to the graphics card |
| Its first user can show only colors until soorat takes more maps | M3 is done with the color; T3 is asked for early |
| It takes time from the kiran port | the port has priority; nothing here blocks it |
