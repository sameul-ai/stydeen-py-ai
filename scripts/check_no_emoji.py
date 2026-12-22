#!/usr/bin/env python3
"""Automated check enforcing Rule 3: zero emojis anywhere in the repository."""
import re
import sys
from pathlib import Path

RANGES = [
    (0x1F300, 0x1FAFF),
    (0x1F1E6, 0x1F1FF),
    (0x02600, 0x026FF),
    (0x02700, 0x027BF),
    (0x0FE0F, 0x0FE0F),
    (0x0200D, 0x0200D),
]
EMOJI_PATTERN = re.compile(
    "[" + "".join(f"{chr(a)}-{chr(b)}" for a, b in RANGES) + "]+",
    flags=re.UNICODE,
)

EXCLUDED_DIRS = {".git", "node_modules", "dist", "build", ".dart_tool", "__pycache__"}
ALLOWED_EXTENSIONS = {
    ".dart", ".ts", ".js", ".json", ".arb", ".yaml", ".yml",
    ".md", ".prisma", ".py", ".sh", ".svg", ".env", ".example",
}

def main() -> int:
    root = Path(__file__).resolve().parent.parent
    violations = []

    for path in root.rglob("*"):
        if any(part in EXCLUDED_DIRS for part in path.parts):
            continue
        if not path.is_file():
            continue
        if EMOJI_PATTERN.search(path.name):
            violations.append(f"Nom de fichier interdit (emoji): {path.relative_to(root)}")
        if path.suffix not in ALLOWED_EXTENSIONS and path.name != ".env.example":
            continue
        try:
            text = path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        for lineno, line in enumerate(text.splitlines(), start=1):
            match = EMOJI_PATTERN.search(line)
            if match:
                violations.append(
                    f"{path.relative_to(root)}:{lineno}: emoji detecte ({match.group(0)!r})"
                )

    if violations:
        print("ECHEC: caracteres emoji detectes :")
        for v in violations:
            print(f"  - {v}")
        return 1

    print("OK: aucun emoji detecte dans le depot.")
    return 0

if __name__ == "__main__":
    sys.exit(main())
