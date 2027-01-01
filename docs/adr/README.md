# Architecture Decision Records

Decisions about katachi — what we chose, the context, and the consequences we accept. Use these when a future reader would reasonably ask *"why did we do it this way?"*

## Conventions

- **Filename**: `NNNN-kebab-case-title.md`, zero-padded to four digits. Never renumber.
- **One decision per ADR.** If a decision supersedes a prior one, add a new ADR and set the old one's status to `Superseded by NNNN`.
- **Status lifecycle**: `Proposed` → `Accepted` → (optionally) `Superseded` or `Deprecated`.
- Use [`template.md`](template.md) as the starting point.

## ADR vs. architecture note vs. guide

| Kind | Lives in | Answers |
|---|---|---|
| ADR | `docs/adr/` | *Why did we choose X over Y?* |
| Architecture note | `docs/architecture/` | *What non-obvious constraint is true about the code?* |
| Guide | `docs/guides/` | *How do I do X?* |

## Index

| # | Decision | Plan |
|---|---|---|
| [0001](0001-models-are-programs.md) | A model is a Cyrius program, with named parameters | D3 |
| [0002](0002-polygons-first.md) | Polygons with exact corners first, solids second | D4 |
| [0003](0003-glb-and-integer-tables.md) | glTF binary is the format, with integer tables for games without a loader | D5 |
| [0004](0004-pictures-in-their-own-program.md) | Pictures come from `katachi-view`, and there is no window yet | D6, D7 |
| [0005](0005-same-bytes-on-every-target.md) | The same model gives the same bytes on every target | D8 |
| [0006](0006-new-geometry-starts-here.md) | New geometry code starts here, and moves to hisab when a second project needs it | D9 |
| [0007](0007-mine-cart-first.md) | cyrius-mine-cart is the first user | D2 |
| [0008](0008-name-license-toolchain.md) | Name, license and toolchain | D1, D10, D11 |
| [0009](0009-errors-stay-in-the-mesh.md) | The first error stays in the mesh, and nothing happens after it | — |
| [0010](0010-a-picture-shows-mistakes-first.md) | A picture shows mistakes first: a sheet of views, magenta and red | — |
| [0011](0011-rows-for-a-range-of-viewers.md) | A table's rows are in an order that is right for a range of viewers | — |
| [0012](0012-pictures-are-given.md) | katachi takes pictures as they are, and reads them when the model is built | — |
| [0013](0013-vertices-carry-numbers.md) | Vertices carry numbers that katachi doesn't understand | — |
| [0014](0014-faces-are-chosen-by-what-they-are-like.md) | Faces and edges are chosen by what they are like | — |
| [0015](0015-edits-keep-the-numbers.md) | An edit keeps the numbers there are, and is refused where it can't be done evenly | — |
| [0016](0016-cuts-and-bridges.md) | A cut says what becomes of the other side, and a bridge joins two openings | — |
| [0017](0017-round-edges-leave-flat-faces-flat.md) | A round edge takes the light of the faces beside it and leaves them flat | — |
| [0018](0018-sharp-marks-hold-a-subdivision.md) | The marks for sharp edges also hold them when a part is made finer | — |
| [0019](0019-seams-are-cut-until-it-lies-flat.md) | Seams are chosen, and more are cut until everything lies flat | — |
| [0020](0020-one-picture-for-each-material.md) | All pieces of a material go into one picture, at one scale | — |
| [0021](0021-a-reduction-takes-vertices-away.md) | A reduction takes vertices away and keeps the places of the others | — |
| [0022](0022-light-is-kept-at-the-corners.md) | Baked light is one brightness at each corner, and everything is in its way | — |
| [0023](0023-no-place-is-inside-twice.md) | No place may be inside of a part twice, and between parts the model decides | — |
| [0024](0024-a-solid-knows-which-surface-decides.md) | A solid is made of distances, and knows which surface decides | — |
| [0025](0025-a-solid-becomes-a-closed-mesh.md) | A solid becomes a closed mesh, whatever it is | — |
| [0026](0026-edges-are-where-two-sheets-meet.md) | An edge is where two sheets meet, and is computed | — |
| [0027](0027-an-edge-is-picked-as-it-is-seen.md) | An edge is picked as it is seen: near the line, and not hidden | — |
| [0028](0028-a-model-can-be-a-list-of-steps.md) | A model can also be a list of steps, which a program can take in and can be written from | — |
| [0029](0029-a-change-holds-what-comes-in-its-place.md) | A change holds what comes in the place of something, and taking it back is the same once more | — |
| [0030](0030-a-window-gets-numbers-of-its-own.md) | A window gets numbers of its own, quick and nearly the same, and only for what has changed | — |
| [0031](0031-the-tool-believes-nothing-in-a-file.md) | The tool checks any .glb, believes nothing that is in it, and says what it is | — |
| [0032](0032-a-call-says-what-it-is-about.md) | A call says what it is about, and one thing has one name | — |
| [0033](0033-a-hand-is-believed.md) | What a hand moves goes where it says, and mistakes are found afterwards | — |
| [0034](0034-the-way-around-an-opening-is-found.md) | One edge names an opening, and the way around it is found | — |
| [0035](0035-a-part-that-went-away-leaves-its-number.md) | A part that went away leaves its number, and joined vertices keep a place that there was | — |
| [0036](0036-a-choice-knows-when-it-is-too-old.md) | A choice knows when it is too old, and is refused then | — |
| [0037](0037-textures-go-on-chosen-faces.md) | Textures go on chosen faces, together or each by itself | — |
| [0038](0038-what-is-seen-through-and-what-glows.md) | What is seen through and what glows is said in glTF's own terms | — |
| [0039](0039-what-hangs-goes-along.md) | What hangs on a part goes along with it | — |
| [0040](0040-rings-rows-and-faces-that-leave.md) | Rings, rows, and faces that leave their part | — |
| [0041](0041-a-model-has-an-end.md) | A model has an end | — |
| [0042](0042-what-is-frozen.md) | What is frozen from 0.9.0 on, what is not, and a gate that holds the code to it | — |
