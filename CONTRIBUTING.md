# Contributing to katachi

## Setup

```sh
git clone https://github.com/MacCracken/katachi.git
cd katachi
# The toolchain, at the version that cyrius.cyml pins
curl -sSf https://raw.githubusercontent.com/MacCracken/cyrius/main/scripts/install.sh | CYRIUS_VERSION=6.7.24 sh
cyrius deps
cyrius test
```

## Pull requests

1. Fork, and branch from `main`.
2. One logical change per commit.
3. New functions come with tests, and repairs with a test that failed before.
4. Run `cyrius test`, `cyrius fmt --check` and `cyrius lint` on what you changed.
5. Say in the CHANGELOG what changed for users. A change to a model's bytes is one.

## Rules of the code

- Public names start with `katachi_`, `Katachi` or `KATACHI_`, internal ones with `_`.
- The same model gives the same bytes on every target: [ADR 0005](docs/adr/0005-same-bytes-on-every-target.md).
- An expected value in a test comes from a formula or a cited source, never from a run of katachi.
- An operation that can't be done returns an error and leaves the mesh as it was.
- What is in [docs/frozen.txt](docs/frozen.txt) stays as it is until 2.0.0 ([ADR 0042](docs/adr/0042-what-is-frozen.md)). Until 1.0.0 there are only repairs; something new after that gets its line with `bash scripts/frozen.sh > docs/frozen.txt`.

## License

By contributing, you agree that your contributions are licensed under GPL-3.0-only (see [LICENSE](LICENSE)).
