#!/usr/bin/env bash
# Content rules for a public repo: no plain-HTTP links, no real email
# addresses, nothing shaped like a presigned URL or bearer token.
# Excludes itself, since it has to spell out the patterns it rejects, and
# evals/, whose mock data imitates presigned links and is never published.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

self=".github/scripts/check-content.sh"
mapfile -t files < <(git ls-files | grep -vxF "$self" | grep -v '^evals/')

if [[ "${#files[@]}" -eq 0 ]]; then
  exit 0
fi

status=0

report() {
  local rule="$1" pattern="$2" allowed="${3:-}"
  local hits
  # -o reports each match on its own, so an allowed match can't hide a
  # disallowed one on the same line.
  hits="$(grep -noIE "$pattern" -- "${files[@]}" || true)"
  if [[ -n "$allowed" && -n "$hits" ]]; then
    hits="$(grep -vE "$allowed" <<<"$hits" || true)"
  fi
  if [[ -n "$hits" ]]; then
    echo "::error::$rule"
    echo "$hits"
    status=1
  fi
}

report "Use https:// links, not http://" 'http://'
report "Use @example.com addresses in examples" \
  '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}' \
  '@example\.(com|org|net)$'
report "Remove presigned URLs" \
  'X-Amz-Signature=|X-Goog-Signature=|[?&](sig|Signature)='
report "Remove bearer tokens" 'Bearer [A-Za-z0-9._~+/=-]{20,}'

exit "$status"
