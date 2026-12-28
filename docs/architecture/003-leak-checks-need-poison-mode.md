# 003 — Leak checks need the freelist's poison mode

**Affects**: every test that asks whether memory was given back.

`fl_live_count()` in the standard library counts only blocks that were allocated in poison mode. Without that mode it is **always 0**, so
`assert_eq(fl_live_count(), 0, …)` passes whatever the code does. The first version of katachi's suites did just that. It was found by removing
a call to `fl_free` on purpose and seeing every test pass.

`begin()` in `tests/measure.cyr` therefore turns the mode on with `fl_poison_enable()`, and checks that one block in use is counted as one.
`done()` also checks `fl_poison_violations()`, which finds writes past the end of a block. A new suite begins and ends with these two.
