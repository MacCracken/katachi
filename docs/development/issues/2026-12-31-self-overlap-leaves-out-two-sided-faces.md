# The guide doesn't say that `self_overlap` leaves out two-sided faces

**From**: tawami, for its 0.7.0 (a cloth as a part of a model)
**Version**: 0.9.0, `dist/katachi.cyr`, cyrius 6.7.24, x86_64
**Kind**: documents. The check does what its code says

## What happens

A part of two squares that cross each other, with a two-sided material (`katachi_two_sided`), has 0 problems in `katachi_check`, also of the kind `KATACHI_SELF_OVERLAP`. `_katachi_keep_out` leaves such a face out within its own part.

The table of mistakes in `docs/guides/writing-a-model.md` says of `self_overlap`: "a face passes through another one of its part, lies on it, or is inside of the body". Read by itself, a 0 then means that a sheet doesn't go through itself. tawami took it so for 1,530 cloths, until a count of its own found that 61 of them did.

## What would help

Half a sentence in that table, such as: "not looked for among faces with a two-sided material". No call has to change.
