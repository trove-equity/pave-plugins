#!/usr/bin/env bash
# Validates the marketplace manifest and every plugin against the plugin
# directory's submission rules. --strict turns directory warnings (e.g. a
# missing icon) into failures.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

status=0
checked=0

if [[ -f .claude-plugin/marketplace.json ]]; then
  checked=$((checked + 1))
  claude plugin validate --strict . || status=1
fi

while IFS= read -r manifest; do
  plugin_dir="$(dirname "$(dirname "$manifest")")"
  [[ "$plugin_dir" == "." ]] && continue
  checked=$((checked + 1))
  claude plugin validate --strict --profile directory "$plugin_dir" || status=1
done < <(git ls-files '*/.claude-plugin/plugin.json')

if [[ "$checked" -eq 0 ]]; then
  echo "No marketplace or plugin manifests to validate."
fi

exit "$status"
