#!/usr/bin/env bash
# Run inside WSL. Usage: ./build.sh [exe|linux|test|fetch]
set -euo pipefail
cd "$(dirname "$0")"

# HIDES gopurs PROGRESS/TIMING LINES (ALL ON STDERR) BUT KEEPS ITS ERRORS.
quiet() { "$@" 2> >(grep -vP '^\[gopurs\] (?!error:)' >&2); }

case "${1:-exe}" in
  exe)
    # quiet gopurs --spago --main Main
    gopurs --spago --main Main
    (cd output && GOOS=windows GOARCH=amd64 go build -trimpath -o ../aoc2026.exe ./main)
    ;;
  # linux) quiet gopurs --spago --main Main -o aoc2026 ;;
  linux) gopurs --spago --main Main -o aoc2026 ;;
  test)
    # quiet gopurs --spago-test --main Test.Main -o test-runner
    gopurs --spago-test --main Test.Main -o test-runner
    ./test-runner
    ;;
  fetch)
    # spago INSISTS ON A purs; fix-purs-shim.ps1 HIDES THE sh SHIM, SO HAND IT THE WINDOWS purs.exe VIA WSL INTEROP.
    shim=$(mktemp -d)
    printf '#!/bin/sh\nexec "%s/node_modules/.bin/purs.exe" "$@"\n' "$PWD" > "$shim/purs"
    chmod +x "$shim/purs"
    PATH="$shim:$PATH" npx --no-install spago fetch
    ;;
  *) echo "usage: ./build.sh [exe|linux|test|fetch]" >&2; exit 1 ;;
esac
