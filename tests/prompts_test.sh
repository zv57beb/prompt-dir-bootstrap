#!/usr/bin/env bash
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

fail() {
  printf 'test failed: %s\n' "$*" >&2
  exit 1
}

assert_file() {
  [ -f "$1" ] || fail "missing file: $1"
}

"$ROOT/bin/prompts-init" --dir "$TMPDIR/prompts" --preset ssh-configs >/dev/null
assert_file "$TMPDIR/prompts/manifest.json"
assert_file "$TMPDIR/prompts/ssh-config.md"

python3 - "$TMPDIR/prompts/manifest.json" <<'PY'
import json
import pathlib
import sys

path = pathlib.Path(sys.argv[1])
data = json.loads(path.read_text(encoding="utf-8"))
assert data["version"] == 1
assert data["prompts"][0]["id"] == "ssh-config"
assert data["prompts"][0]["path"] == "ssh-config.md"
PY

"$ROOT/bin/prompts-lint" --dir "$TMPDIR/prompts" >/dev/null

before=$(cat "$TMPDIR/prompts/manifest.json")
"$ROOT/bin/prompts-init" --dir "$TMPDIR/prompts" >/dev/null
after=$(cat "$TMPDIR/prompts/manifest.json")
[ "$before" = "$after" ] || fail "initializer is not idempotent"

python3 - "$TMPDIR/prompts/manifest.json" <<'PY'
import json
import pathlib
import sys

path = pathlib.Path(sys.argv[1])
data = json.loads(path.read_text(encoding="utf-8"))
data["prompts"].append(dict(data["prompts"][0]))
path.write_text(json.dumps(data), encoding="utf-8")
PY

if "$ROOT/bin/prompts-lint" --dir "$TMPDIR/prompts" >/dev/null 2>&1; then
  fail "linter accepted duplicate ids"
fi

printf '{broken json' > "$TMPDIR/prompts/manifest.json"
if "$ROOT/bin/prompts-lint" --dir "$TMPDIR/prompts" >/dev/null 2>&1; then
  fail "linter accepted broken JSON"
fi

printf 'all tests passed\n'
