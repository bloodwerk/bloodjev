#!/usr/bin/env bash
# Release artifact content inspection (BJ3-012).
#
# Builds the distributable source archive and asserts that credential,
# configuration, recording and build-output paths are excluded, and reports
# the exact contents. The fixture tree is reported separately: it is
# test/demo-only and required by the test suite, while no runtime asset is
# required by the library or the binaries.
set -eu
cd "$(dirname "$0")/.."

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
git archive --format=tar HEAD > "$tmp"
listing=$(tar -tf "$tmp")
count=$(printf '%s\n' "$listing" | wc -l | tr -d ' ')

forbidden=$(printf '%s\n' "$listing" | grep -E '(^|/)(\.env[^/]*|credentials\.toml|config\.local\.toml|\.bloodjev|recordings|artifacts|target|coverage)(/|$)' || true)
if [ -n "$forbidden" ]; then
  echo "inspect-dist: FAIL - excluded paths present in the archive:"
  printf '%s\n' "$forbidden"
  exit 1
fi

keys=$(printf '%s\n' "$listing" | grep -E '\.(key|pem|p12|pfx)$' || true)
if [ -n "$keys" ]; then
  echo "inspect-dist: FAIL - key material present in the archive:"
  printf '%s\n' "$keys"
  exit 1
fi

fixtures=$(printf '%s\n' "$listing" | grep -c '^tests/fixtures/' || true)
echo "inspect-dist: ${count} archive entries; ${fixtures} under tests/fixtures/ (test and demo assets)"
echo "inspect-dist: no credentials, .env files, local config, recordings, artifacts, target or key material"
echo "inspect-dist: ok"
