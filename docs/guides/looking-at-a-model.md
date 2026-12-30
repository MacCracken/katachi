# Looking at a model

```sh
sh scripts/build-view.sh                      # once: builds build/katachi-view
build/katachi-view stool.glb stool.png        # a sheet with six views
```

![A stool from six sides](../images/stool.png)

It takes any `.glb`, a `.gltf` whose data is inside it, and a [list of steps](writing-a-frontend.md#a-model-as-a-list-of-steps), a `.cyml` or `.toml`. Pictures for the colors are drawn, texel by texel, and repeat as the
file says. Of a picture for roughness and metalness the average counts. Bumps, other glTF textures, animation and skins are not drawn.

## What to look for

- **Magenta** is the inside of a surface. One sees it where a face is missing, or turned the wrong way.
- **Red lines** are open edges: the surface ends there, or the faces on both sides disagree about the outside.
- The sizes in the corner are the model's own, in metres.

A single sheet of paper or a floor without an underside is open, and shows both. Where that is meant, `katachi_two_sided(m, material)` says so, and
the warnings go.

`check` finds such mistakes without a picture ([writing a model](writing-a-model.md#checking-it)).

## Options

| Option | Does |
|---|---|
| `--view NAME` | one view: `corner`, `front`, `right`, `back`, `left`, `above` or `below` |
| `--view 30,15` | one view: degrees from the front to the right, and degrees above the horizon |
| `--size 1024x768` | the size of that one view, up to 4096 |
| `--wire` | the edges of every triangle, as a game gets them |
| `--normals` | the directions of the normals: x is red, y green, z blue. A smooth surface changes color smoothly |
| `--plain` | no floor, no letters and no warning colors |

For a list of steps there are three more:

| Option | Does |
|---|---|
| `--set NAME=VALUE` | where one of its sliders stands |
| `--images FOLDER` | from where its pictures are looked for |
| `--mark 400,300` | marks the face at this place of the picture, in pixels from its upper left corner, and says which it is; with `--view` |

```sh
build/katachi-view examples/mug.cyml mug.png --view 60,35 --set width=0.12 --mark 420,340
```

![A mug with one face marked](../images/marked.png)

It exits with 0 when the picture was written, 1 when something failed, and 2 when the command line is wrong.

## Building it

It needs gcc, objcopy, git, and a checkout of [mabda](https://github.com/MacCracken/mabda) beside this repository (or in `$MABDA`) with
wgpu-native: run `sh deps/fetch-wgpu.sh` there once. It runs on x86_64 Linux.

It draws with the GPU through Vulkan. Without one, Mesa's software driver does as well (Arch: `vulkan-swrast`, Debian and Ubuntu:
`mesa-vulkan-drivers`); a sheet then takes about 1.5 s. To use that driver on a machine that has a GPU, set `VK_DRIVER_FILES` to its
`lvp_icd` file. On AMD cards mabda prints a warning that this way to the GPU is deprecated
([why it is still used](../adr/0010-a-picture-shows-mistakes-first.md)).
