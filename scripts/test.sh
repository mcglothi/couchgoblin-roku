#!/bin/sh
# Builds with bsc, then runs the pure-logic unit tests in the brs-engine simulator. Fails on any FAIL line,
# or when the RESULT line is missing (a crashed run must not read as a pass).
set -e
cd "$(dirname "$0")/.."
npx bsc --create-package=false >/dev/null
out=$(npx brs-cli build/staging/source/plex/Plex.brs tests/plex_test.brs 2>&1) || true
echo "$out" | grep -E 'FAIL|RESULT|rror' || true
echo "$out" | grep -q '^RESULT .* 0 failed' || { echo "tests failed"; exit 1; }
