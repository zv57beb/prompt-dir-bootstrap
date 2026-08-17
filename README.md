# prompt-dir-bootstrap

Small bootstrap tool for a prompts directory. It writes a manifest, installs an SSH config prompt, and checks the layout with a shell linter.

Source: https://github.com/zv57beb/prompt-dir-bootstrap

## Quick start

Run the initializer from a checkout:

```sh
./bin/prompts-init --dir /tmp/prompts-demo --preset ssh-configs
```

Typical output:

```text
wrote /tmp/prompts-demo/manifest.json
wrote /tmp/prompts-demo/ssh-config.md
scaffold: /tmp/prompts-demo
```

Check the generated directory:

```sh
./bin/prompts-lint --dir /tmp/prompts-demo
```

```text
lint ok: /tmp/prompts-demo (1 prompt)
```

The command is idempotent. Existing files are kept unless `--force` is passed.

## What it creates

- `manifest.json` with prompt ids, relative paths, tags, and short descriptions.
- `ssh-config.md` with a focused prompt for drafting host blocks.
- A directory that can be committed to a dotfiles repository or kept local.

The default directory is `$HOME/.prompts`. Override it with `--dir` or `PROMPTS_DIR`.

## Manifest rules

Each manifest entry needs an `id`, a `path`, a `tags` array, and a `description`.
Paths are relative to the manifest directory. Ids must be unique, and every path
must resolve to a regular file inside that directory.

The linter checks JSON syntax, required fields, duplicate ids, missing files, and
empty prompt bodies. It exits non-zero on the first failed run so it can be used
in a pre-commit hook.

## Options

`--dir PATH` selects the target directory. The default is `$HOME/.prompts`.
`--preset NAME` selects the starter prompt. The current preset is `ssh-configs`.
`--force` rewrites generated files. Without it, the initializer leaves them alone.
`--help` prints usage for either command.

`prompts-lint` accepts the same `--dir` option and defaults to `./prompts`.

## Project layout

```text
bin/prompts-init      scaffold entry point
bin/prompts-lint      manifest and prompt checker
lib/prompts.sh        shared writer functions
prompts/manifest.json starter manifest
prompts/ssh-config.md starter prompt
tests/prompts_test.sh shell test runner
```

## Development and tests

Run syntax checks and the test script:

```sh
bash -n bin/prompts-init bin/prompts-lint lib/prompts.sh tests/prompts_test.sh
./tests/prompts_test.sh
```

The tests use a temporary directory, call the initializer twice, validate the
manifest with Python's standard library, and check that the linter rejects a
broken manifest.

## Limitations and license

The linter validates structure, not prompt quality. It expects `python3` on the
path for JSON parsing. The project is released under the MIT license; see
`LICENSE` for the full text.
