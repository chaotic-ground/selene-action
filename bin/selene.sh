#!/usr/bin/env bash
# Version lookup and annotation for the action; each subcommand is tested on its own.
set -euo pipefail

repo=https://github.com/Kampfkarren/selene

# The selene line of .tool-versions in $1, or nothing when there is none.
detect() {
  local file="$1/.tool-versions"
  [ -f "$file" ] || return 0
  awk '$1 == "selene" { print $2; exit }' "$file" | tr -d '\r'
}

# Turns "latest" into the newest release tag; git lists tags without spending REST quota.
resolve() {
  local spec=${1#v}
  if [ -n "$spec" ] && [ "$spec" != latest ]; then
    echo "$spec"
    return
  fi
  git ls-remote --tags --refs "$repo" |
    sed -n 's|.*refs/tags/v\{0,1\}\([0-9]*\.[0-9]*\.[0-9]*\)$|\1|p' |
    sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1
}

# Reads selene's Json2 output on stdin and writes one workflow command per diagnostic. $1 is
# prepended to each file name, so annotations point at the file from the repository root.
annotate() {
  jq -r --arg prefix "$1" '
    def data: tostring | gsub("%"; "%25") | gsub("\r"; "%0D") | gsub("\n"; "%0A");
    def prop: data | gsub(":"; "%3A") | gsub(","; "%2C");
    select(.type == "Diagnostic")
    | .primary_label.span as $s
    | (if .severity == "Error" then "error" elif .severity == "Warning" then "warning"
       else "notice" end) as $level
    | "::\($level) file=\(($prefix + .primary_label.filename) | prop),"
      + "line=\($s.start_line + 1),col=\($s.start_column + 1),"
      + "endLine=\($s.end_line + 1),endColumn=\($s.end_column + 1),"
      + "title=\(("selene(" + .code + ")") | prop)::\(.message | data)"
  '
}

case "${1:-}" in
  detect) detect "$2" ;;
  resolve) resolve "${2:-}" ;;
  annotate) annotate "${2:-}" ;;
  *) echo "usage: $0 detect DIR | resolve SPEC | annotate PREFIX" >&2; exit 2 ;;
esac
