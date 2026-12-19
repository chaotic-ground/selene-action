#!/usr/bin/env bash
# Checks bin/selene.sh on its own, so each runner family's shell gets exercised.
set -euo pipefail

cd "$(dirname "$0")/.."
script=bin/selene.sh
failed=0

check() {
  if [ "$2" = "$3" ]; then
    echo "ok: $1"
  else
    echo "::error::$1: expected '$3', got '$2'"
    failed=1
  fi
}

check "detect reads .tool-versions" "$(bash "$script" detect test/fixtures/pinned)" 0.32.0
check "detect without .tool-versions" "$(bash "$script" detect test/fixtures/clean)" ""

crlf=$(mktemp -d)
printf 'lua 5.4.7\r\nselene 0.31.0\r\n' > "$crlf/.tool-versions"
check "detect drops a CR" "$(bash "$script" detect "$crlf")" 0.31.0

check "resolve keeps a version" "$(bash "$script" resolve 0.30.0)" 0.30.0
check "resolve drops a leading v" "$(bash "$script" resolve v0.30.0)" 0.30.0
latest=$(bash "$script" resolve latest)
case "$latest" in
  [0-9]*.[0-9]*.[0-9]*) echo "ok: latest resolved to $latest" ;;
  *) echo "::error::latest resolved to '$latest'"; failed=1 ;;
esac
check "empty means latest" "$(bash "$script" resolve "")" "$latest"

got=$(bash "$script" annotate src/ < test/fixtures/annotate/input.jsonl | tr -d '\r')
check "annotate" "$got" "$(tr -d '\r' < test/fixtures/annotate/expected.txt)"

exit "$failed"
