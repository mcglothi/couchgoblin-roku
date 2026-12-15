#!/bin/sh
# Builds with bsc, then runs the pure-logic unit tests in the brs-engine simulator. Fails on any FAIL line,
# or when the RESULT line is missing (a crashed run must not read as a pass).
set -e
cd "$(dirname "$0")/.."
npx bsc --create-package=false >/dev/null
# Fixtures are synthetic and public: refuse real paths or anything token-shaped.
if grep -lE '/mnt/|X-Plex-Token|accessToken|authToken"? *: *"[A-Za-z0-9_-]{12,}|": *"[A-Za-z0-9_-]{20,}"' src/fixtures/*.json; then
  echo "fixture contains a path or token-like string"; exit 1
fi
# The CLI can't map pkg:/ for loose files, so the fixtures are embedded as string functions.
python3 scripts/embed_fixtures.py src/fixtures build/fixtures_gen.brs
out=$(npx brs-cli build/staging/source/plex/Plex.brs build/fixtures_gen.brs tests/*.brs 2>&1) || true
echo "$out" | grep -E 'FAIL|RESULT|rror' || true
echo "$out" | grep -q '^RESULT .* 0 failed' || { echo "tests failed"; exit 1; }
