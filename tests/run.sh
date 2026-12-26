#!/usr/bin/env bash
# Runs the smoke test: bash tests/run.sh [path/to/luau]   (https://github.com/luau-lang/luau/releases)
# The Luau command line can't open files, so everything is joined into one script first.
set -euo pipefail
cd "$(dirname "$0")/.."
luau="${1:-luau}"
dir="$(mktemp -d)"
trap 'rm -rf "$dir"' EXIT
{
    cat tests/roblox_mock.lua
    echo "local CoolGUI = (function()"; cat library.lua; echo; echo "end)()"
    echo "loadstring = function() return function() return CoolGUI end end -- the example loads the library above"
    echo "local function loadServerHop()"; cat addons/serverhop.lua; echo; echo "end"
    echo "local function runExample()"; cat example.lua; echo; echo "end"
    cat tests/smoke.lua
} > "$dir/smoke.lua"
"$luau" "$dir/smoke.lua"
