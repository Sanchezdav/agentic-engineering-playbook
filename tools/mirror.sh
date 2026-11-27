#!/usr/bin/env bash
# Mirror the method files out of the private game repo into this public one.
#
# Whitelist only: never a wholesale copy, or product design and game code leak out.
# Two post-passes keep the public tree honest:
#   1. authored skills are stripped of absolute home paths
#   2. links pointing at files that stayed private are de-linked rather than left dead
set -euo pipefail

SOURCE="${1:-$(cd "$(dirname "$0")/../../bug-master" && pwd)}"
DEST="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_SRC="${SKILLS_SRC:-$HOME/.claude/skills}"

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

DEST="$DEST" python3 -I - <<'PY'
import os, re, pathlib
dest = pathlib.Path(os.environ["DEST"])
link = re.compile(r"\[([^\]]+)\]\((?!https?:|#)([^)]+?\.(?:md|luau))\)")
changed = []
for p in dest.rglob("*.md"):
    if ".git" in p.parts:
        continue
    text = original = p.read_text(encoding="utf-8")
    def fix(m):
        target = m.group(2).split("#", 1)[0]
        if (p.parent / target).exists():
            return m.group(0)
        return f"`{os.path.basename(target)}` (stays private)"
    text = link.sub(fix, text)
    if text != original:
        p.write_text(text, encoding="utf-8")
        changed.append(str(p.relative_to(dest)))
for c in changed:
    print(f"  fix  {c} (de-linked private targets)")

leaks = []
for p in list(dest.rglob("*.md")) + list(dest.rglob("*.sh")):
    if ".git" in p.parts or p.name == "mirror.sh":
        continue
    for i, line in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
        if re.search(r"/Users/[^/]+/", line):
            leaks.append(f"{p.relative_to(dest)}:{i}: {line.strip()}")
if leaks:
    raise SystemExit("\nREFUSING: an absolute home path survived into the public tree:\n"
                     + "\n".join(leaks))
PY

echo
echo "Mirrored from $SOURCE. Review the diff before committing:  git -C \"$DEST\" diff"
