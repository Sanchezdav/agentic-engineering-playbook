#!/usr/bin/env bash
# Mirror the method files out of the private game repo into this public one.
# Whitelist only: never a wholesale copy, or product design and game code leak out.
set -euo pipefail

SOURCE="${1:-$(cd "$(dirname "$0")/../../bug-master" && pwd)}"
DEST="$(cd "$(dirname "$0")/.." && pwd)"

FILES=(
  AGENTS.md
  GLOSSARY.md
  docs/agents/issue-tracker.md
  docs/agents/triage-labels.md
  docs/agents/domain.md
  docs/adr/0001-partial-rojo.md
  docs/adr/0002-profilestore.md
  docs/adr/0003-render-budget.md
  docs/STUDIO_CONVENTIONS.md
  docs/art/performance.md
)

for f in "${FILES[@]}"; do
  if [[ -f "$SOURCE/$f" ]]; then
    mkdir -p "$DEST/$(dirname "$f")"
    cp "$SOURCE/$f" "$DEST/$f"
    echo "  ok   $f"
  else
    echo "  MISS $f (renamed or removed upstream — fix this list)" >&2
  fi
done

echo
echo "Mirrored from $SOURCE. Review the diff before committing:  git -C \"$DEST\" diff"
