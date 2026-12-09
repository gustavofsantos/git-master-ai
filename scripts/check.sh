#!/usr/bin/env bash
# Consistency check, run by CI: every JSON file parses, both manifests of the plugin carry the
# same x.y.z version, both marketplaces point at it, and every skill has front matter whose
# name is its folder's and a description.
set -euo pipefail
cd "$(dirname "$0")/.."

fail=0
err() { echo "error: $*" >&2; fail=1; }

while IFS= read -r file; do
  jq empty "$file" 2>/dev/null || err "$file is not valid JSON"
done < <(find . -name '*.json' -not -path './.git/*')

claude=$(jq -r '.version // empty' gitmaster/.claude-plugin/plugin.json)
cursor=$(jq -r '.version // empty' gitmaster/.cursor-plugin/plugin.json)
[[ $claude =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || err "version '$claude' in the Claude Code manifest is not x.y.z"
[ "$claude" = "$cursor" ] || err "the Claude Code manifest says $claude, the Cursor one $cursor"

for market in .claude-plugin .cursor-plugin; do
  for source in $(jq -r '.plugins[].source' "$market/marketplace.json"); do
    [ -d "${source#./}" ] || err "$market/marketplace.json: source $source is missing"
  done
done

for skill in gitmaster/skills/*/; do
  name=$(basename "$skill")
  file="$skill/SKILL.md"
  [ -f "$file" ] || { err "$file is missing"; continue; }
  [ "$(head -1 "$file")" = "---" ] || err "$file has no front matter"
  grep -qx "name: $name" "$file" || err "$file: name is not '$name'"
  grep -q '^description: .' "$file" || err "$file has no description"
done

exit $fail
