# Architecture notes

Non-obvious constraints, quirks, and invariants that a reader cannot derive from the code alone. Numbered chronologically — never renumber.

Not decisions (those live in [`../adr/`](../adr/)) and not guides (those live in [`../guides/`](../guides/)). An item here describes *how the world is*, not *what we chose* or *how to do something*.

## Items

| # | Note | What it affects |
|---|---|---|
| [001](001-plain-math-differs-between-targets.md) | The plain math functions differ between targets | every function that computes a coordinate |
| [002](002-what-mine-cart-can-draw.md) | What mine-cart can draw | the integer tables, the first real model |
| [003](003-leak-checks-need-poison-mode.md) | Leak checks need the freelist's poison mode | every test that checks memory |
