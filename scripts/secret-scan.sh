#!/usr/bin/env bash
# Deterministic secret scan over tracked files (BJ3-012).
#
# Scans every tracked file for credential-shaped material and fails on any
# hit that is not on the reviewed baseline below. The baseline lists known
# synthetic markers whose entire purpose is to exercise exclusion and
# redaction rules; each entry is `path|marker`. New hits must be removed or
# added to the baseline with a review note, never silently ignored.
set -eu
cd "$(dirname "$0")/.."

PATTERNS="-----BEGIN [A-Z ]*PRIVATE KEY|Bearer [A-Za-z0-9_-]{16,}|sk-[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{20,}|xox[baprs]-[A-Za-z0-9-]{10,}|(api[_-]?key|secret[_-]?key|access[_-]?token|password)[[:space:]]*[:=][[:space:]]*['\"]?[A-Za-z0-9/+_.-]{16,}"

# Reviewed baseline of synthetic-only content: `path|marker`.
BASELINE='tests/fixtures/demos/bloodaudit/sample-problem/secrets.env|this-must-be-excluded
src/transport/https_tests.blood|matrix-canary-secret'

allowed_hit() {
  local hit="$1"
  local entry path marker
  while IFS= read -r entry; do
    [ -z "$entry" ] && continue
    path="${entry%%|*}"
    marker="${entry#*|}"
    case "$hit" in
      "$path":*)
        case "$hit" in
          *"$marker"*) return 0 ;;
        esac
        ;;
    esac
  done <<EOF
$BASELINE
EOF
  return 1
}

hits=$(git ls-files -z | xargs -0 grep -niE -e "$PATTERNS" 2>/dev/null || true)
unexpected=""
count=0
if [ -n "$hits" ]; then
  while IFS= read -r hit; do
    [ -z "$hit" ] && continue
    count=$((count + 1))
    if ! allowed_hit "$hit"; then
      unexpected="${unexpected}${hit}
"
    fi
  done <<EOF
$hits
EOF
fi

baseline_count=$(printf '%s\n' "$BASELINE" | grep -c '|' || true)
echo "secret-scan: ${count} pattern hit(s) across tracked files; baseline entries: ${baseline_count}"
if [ -n "$unexpected" ]; then
  echo "secret-scan: FAIL - unexpected credential-shaped content:"
  printf '%s' "$unexpected"
  exit 1
fi
echo "secret-scan: ok"
