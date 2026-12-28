# 002 — What mine-cart can draw

**Affects**: the integer tables ([ADR 0003](../adr/0003-glb-and-integer-tables.md)) and the first real model (M3).

cyrius-mine-cart 0.3.3 hands triangles to operation `0x0F` of the AGNOS kernel's GPU call. Read from its `src/emit.cyr` and `src/config.cyr`, and
tried in a copy of the game on 2026-12-27:

| Rule | Value |
|---|---|
| Triangles | **256 for the whole frame**, tunnel and display included. The fullest of 2,520 checked frames has 215 |
| Room for a model | **41 more triangles pass the game's check, 42 fail.** The flat cart uses 2 of the 215, cart, crate and rider together 6. So a model has 43, or 47 if it replaces all three |
| Hidden surfaces | No depth buffer. A later triangle covers an earlier one, so the order is from back to front |
| Units | Whole render units of 8 cm; x to the right, **y down**, z away from the camera |
| Screen positions | Whole pixels. The game projects and rounds them itself |
| Texture | One image of 128 × 128, positions in 16.16 fixed point. The cart's part is 16 × 10 texels |
| Light and color | None. What the texture says is what one sees |

What follows for the tables:

- **Positions need a finer step.** The cart is 124 units away with a focal length of 320, so one unit is 2.6 pixels. Tables use 1/256 unit
  (0.3 mm), and the game divides by 256 when it projects.
- **They are written for one view.** The cart is always seen from behind, so triangles that face away are left out and the rest are sorted once.
- **The game picks the texture place.** The tables take the rectangle as a parameter and place the UVs in it.
- **The cart is about 93 × 57 pixels.** Details under 2 units (16 cm) are not worth a triangle.

The room was measured by adding small triangles to the cart until `mine-cart --check` reported dropped ones. It changes with the game: measure
again before M3.
