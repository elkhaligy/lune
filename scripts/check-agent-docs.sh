#!/usr/bin/env bash
# Checks that AGENTS.md, its symlinks, the files it points to and the skills agree.
set -euo pipefail
cd "$(dirname "$0")/.."

python3 - <<'PY'
import os, re, sys

errors = []

def check(condition, message):
    if not condition:
        errors.append(message)

check(os.path.islink("CLAUDE.md") and os.readlink("CLAUDE.md") == "AGENTS.md",
      "CLAUDE.md must be a symlink to AGENTS.md")
check(os.path.islink(".claude/skills") and os.readlink(".claude/skills") == "../.agents/skills",
      ".claude/skills must be a symlink to ../.agents/skills")

text = open("AGENTS.md", encoding="utf-8").read()
check(len(text.splitlines()) <= 120, "AGENTS.md is too long: move detail into docs/rules/")
for path in re.findall(r"`(docs/[^`\s*]+?\.md)`", text):
    check(os.path.isfile(path), f"AGENTS.md points to a missing file: {path}")

table = text.split("### Procedural skills", 1)[-1].split("\n## ", 1)[0]
listed = set(re.findall(r"\|\s*`([a-z0-9-]+)`\s*\|\s*$", table, re.M))
present = set(os.listdir(".agents/skills"))
check(listed == present, f"Skills listed {sorted(listed)} differ from those present {sorted(present)}")
for skill in sorted(present):
    file = f".agents/skills/{skill}/SKILL.md"
    check(os.path.isfile(file) and re.match(rf"^---\nname: {skill}\ndescription: .{{10,}}\n---\n",
          open(file, encoding="utf-8").read()), f"{file}: missing or wrong front matter")

for error in errors:
    print(f"  - {error}")
sys.exit(1 if errors else 0)
PY
