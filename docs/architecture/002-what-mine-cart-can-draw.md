# 002 — What mine-cart can draw

**Affects**: the integer tables ([ADR 0003](../adr/0003-glb-and-integer-tables.md), [ADR 0011](../adr/0011-rows-for-a-range-of-viewers.md)) and
[examples/cart.cyr](../../examples/cart.cyr).

cyrius-mine-cart hands triangles to operation `0x0F` of the AGNOS kernel's GPU call. Read from its sources at 0.3.3, and measured over 2.4 million
frames of 450 tracks on 2026-12-27:

| Rule | Value |
|---|---|
| Triangles | **256 for the whole frame.** Tunnel, hazards and treasure take 215 at most, the display 18 |
| Hidden surfaces | No depth buffer. A later triangle covers an earlier one, so the order is from back to front |
| Where the camera is | 124 units behind the cart, **up to 100 to either side of it**, and 50 to 80 above the rails. When the cart tilts, up to 17 more |
| Units | Whole render units of 8 cm; x to the right, **y down**, z away from the camera |
| Screen positions | Whole pixels. The game projects and rounds them itself |
| Texture | One image of 128 × 128, positions in 16.16 fixed point |
| Light and color | None. What the texture says is what one sees |

What follows for the tables:

- **One order has to do for many views.** The camera swings, so a side of the cart comes into view and goes again. The rows are in an order that is
  right from everywhere the camera can be, and the game skips those that face away.
- **Positions need a finer step.** One unit is 2.6 pixels at the cart. Tables use 1/256 unit (0.3 mm).
- **What counts is what faces the camera at the same time.** The cart has 68 rows and shows 38 at most.
- **The cart is about 93 × 57 pixels.** Details under 2 units (16 cm) are not worth a triangle.

An earlier version of this note said that the cart is always seen from straight behind, and that a model has room for 43 triangles. The first was
wrong. The second came from 2,520 checked frames, and longer rides have fuller ones. The game now builds a frame that doesn't fit again, without its
farthest details.
