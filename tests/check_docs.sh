#!/usr/bin/env bash
# Checks that the docs match library.lua: same version everywhere, and every public method is in docs/API.md.
set -euo pipefail
cd "$(dirname "$0")/.."
version="$(sed -nE 's/^local VERSION = "(v[0-9.]+)".*/\1/p' library.lua)"
[ -n "$version" ] || { echo "library.lua has no VERSION"; exit 1; }
problems=""

# Every version in the docs is the current one (v1.0 is used as an example version for scripts)
stale="$(grep -noE '\bv[0-9]+\.[0-9]+(\.[0-9]+)?\b' README.md docs/*.md example.lua library.lua | awk -F: -v v="$version" '$3 != v && $3 != "v1.0" && !($1 == "library.lua" && $2 > 20)' || true)"
[ -z "$stale" ] || problems+="Not $version:"$'\n'"$stale"$'\n'
[ "$(grep -m1 -oE '^## v[0-9.]+' CHANGELOG.md)" = "## $version" ] || problems+="CHANGELOG.md doesn't start with $version"$'\n'

for name in $(grep -oE 'function (UI|pageApi|groupApi):[A-Za-z]+' library.lua | sed 's/.*://' | sort -u); do
    grep -qE "\b$name\b" docs/API.md || problems+="docs/API.md doesn't mention $name"$'\n'
done

if [ -n "$problems" ]; then printf '%s' "$problems"; exit 1; fi
echo "Docs match $version."
