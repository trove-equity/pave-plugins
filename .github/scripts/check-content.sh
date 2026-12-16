#!/usr/bin/env bash
# Content rules for a public repo: no plain-HTTP links, no real email
# addresses, nothing shaped like a presigned URL or bearer token.
# Excludes itself, since it has to spell out the patterns it rejects, and
# evals/, whose mock data imitates presigned links and is never published.
#
# --staged checks only the staged versions of staged files, for a pre-commit
# hook. Without it, every tracked file in the working tree is checked.
#
# Keep it working on bash 3.2, which macOS still ships: no mapfile, and no
# expanding an empty array under set -u.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

self=".github/scripts/check-content.sh"

staged=false
if [[ "${1:-}" == "--staged" ]]; then
  staged=true
fi

list_files() {
  if $staged; then
    git diff --cached --name-only --diff-filter=ACMR -z
  else
    git ls-files -z
  fi
}

files=()
while IFS= read -r -d '' file; do
  if [[ "$file" == "$self" || "$file" == evals/* ]]; then
    continue
  fi
  files+=("$file")
done < <(list_files)

if [[ "${#files[@]}" -eq 0 ]]; then
  exit 0
fi

if $staged; then
  # A file can be only partly staged, so check the staged versions rather
  # than the working tree.
  staged_dir="$(mktemp -d)"
  trap 'rm -rf "$staged_dir"' EXIT
  git checkout-index --prefix="$staged_dir/" -- "${files[@]}"
  cd "$staged_dir"
fi

status=0

report() {
  local rule="$1" pattern="$2" allowed="${3:-}"
  local hits
  # -o reports each match on its own, so an allowed match can't hide a
  # disallowed one on the same line.
  hits="$(grep -HnoIE "$pattern" -- "${files[@]}" || true)"
  if [[ -n "$allowed" && -n "$hits" ]]; then
    hits="$(grep -vE "$allowed" <<<"$hits" || true)"
  fi
  if [[ -n "$hits" ]]; then
    echo "::error::$rule"
    echo "$hits"
    status=1
  fi
}

# The Apache License text has to stay verbatim, and it links to apache.org over http.
report "Use https:// links, not http://" 'http://' '^([^:]*/)?LICENSE:[0-9]+:http://$'
report "Use @example.com addresses in examples" \
  '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}' \
  '@example\.(com|org|net)$'
report "Remove presigned URLs" \
  'X-Amz-Signature=|X-Goog-Signature=|[?&](sig|Signature)='
report "Remove bearer tokens" 'Bearer [A-Za-z0-9._~+/=-]{20,}'

exit "$status"
