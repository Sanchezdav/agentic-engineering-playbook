#!/usr/bin/env bash
# Sync the generic method docs out of the private project repo, then refuse to finish if any
# domain term leaked into the public tree.
#
# Templates and worked examples in this repo are hand-authored, NOT mirrored: they were
# written domain-free on purpose, and re-copying them from upstream would undo that.
# Only genuinely generic files are mirrored.
set -euo pipefail

SOURCE="${1:-$(cd "$(dirname "$0")/../../bug-master" && pwd)}"
DEST="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_SRC="${SKILLS_SRC:-$HOME/.claude/skills}"

FILES=(
  docs/agents/issue-tracker.md
  docs/agents/triage-labels.md
  docs/agents/domain.md
)
SKILLS=(post fragment)

for f in "${FILES[@]}"; do
  if [[ -f "$SOURCE/$f" ]]; then
    mkdir -p "$DEST/$(dirname "$f")"
    cp "$SOURCE/$f" "$DEST/$f"
    echo "  ok   $f"
  else
    echo "  MISS $f (renamed or removed upstream — fix FILES)" >&2
  fi
done

for s in "${SKILLS[@]}"; do
  if [[ -f "$SKILLS_SRC/$s/SKILL.md" ]]; then
    mkdir -p "$DEST/skills/$s"
    sed -E 's|/Users/[^/]+/Documents/obsidian/[^ `]*MasterBug|<VAULT>|g' \
      "$SKILLS_SRC/$s/SKILL.md" > "$DEST/skills/$s/SKILL.md"
    echo "  ok   skills/$s/SKILL.md (home paths stripped)"
  else
    echo "  MISS skills/$s/SKILL.md" >&2
  fi
done

# ---- the gate -------------------------------------------------------------------------
# Anything matching these must never appear in the public tree. This script excludes itself,
# since it necessarily contains the patterns.
DEST="$DEST" python3 -I - <<'PY'
import os, re, pathlib, sys

DENY = [
    r"bug[-_ ]?master",                      # project name
    r"\bSanchezdav\b",
    r"\b111343314580727\b",                  # place id
    r"GAME_DESIGN|BLUEPRINT",                # private spec filenames
    r"\bInsect\w*|\bSpecimen\b|\bSpecies\b", # domain vocabulary
    r"\bBiome\w*|\bForest\b|\bRarit(y|ies)\b",
    r"\bShakeable\b|\bFlippable\b|\bBreakable\b|\bHoneySpot\b|\bTrackTrail\b",
    r"\bGolden Beetle\b|\bStag Beetle\b|\bStick Insect\b",
    r"\bInsectodex\b|\bPlayerData_v\d+\b",
    r"/Users/[^/]+/",                        # absolute home paths
]
SKIP = {"mirror.sh"}
dest = pathlib.Path(os.environ["DEST"])
hits = []
for p in sorted(dest.rglob("*")):
    if not p.is_file() or ".git" in p.parts or p.name in SKIP:
        continue
    if p.suffix not in {".md", ".sh", ".txt", ".yml", ".yaml", ".json", ""}:
        continue
    try:
        lines = p.read_text(encoding="utf-8").splitlines()
    except (UnicodeDecodeError, OSError):
        continue
    for n, line in enumerate(lines, 1):
        for pat in DENY:
            if re.search(pat, line, re.IGNORECASE):
                hits.append(f"  {p.relative_to(dest)}:{n}: {line.strip()[:110]}")
                break

if hits:
    print("\nREFUSING: domain terms reached the public tree:", file=sys.stderr)
    print("\n".join(hits), file=sys.stderr)
    print(f"\n{len(hits)} line(s). Remove or rewrite them, then run again.", file=sys.stderr)
    raise SystemExit(1)
print("  gate ok — no domain terms, no home paths")
PY

echo
echo "Mirrored from $SOURCE. Review the diff before committing:  git -C \"$DEST\" diff"
