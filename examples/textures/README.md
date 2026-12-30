# The pictures of the examples

## The stool's oak and cloth

Computed by [hada](https://github.com/MacCracken/hada), the oak with commit `50120e6` (2026-12-28), and the cloth of the cushion with what comes after 0.3.0 (2026-12-29):

```sh
build/oak build examples/textures --png --set size=512 --set rings=22
build/cloth build examples/textures --png --set size=256 --set ribs=6
```

The same command gives the same bytes on any machine. The board in the picture is 0.4 metres wide, and the piece of cloth 0.08.

## The urn's painting

`urn-color.png` is painted by [`examples/urn_paint.cyr`](../urn_paint.cyr), which asks for each texel where on the urn it lies. When unwrapping or packing change, it has to be painted anew, and the gate says so:

```sh
cyrius build examples/urn_paint.cyr build/urn_paint
build/urn_paint examples/textures/urn-color.png
```
