# Checks which Luau-only constructs appear in each src file, to decide which
# ones can be syntax-checked with a plain Lua 5.4 parser (lupa).
import os
import re

os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

FILES = [
    ("main", os.path.join("src", "main.luau")),
    ("ClassData", os.path.join("src", "data", "ClassData.luau")),
    ("PetData", os.path.join("src", "data", "PetData.luau")),
    ("ObsidianOld", os.path.join("src", "library", "ObsidianOld.luau")),
]

PATTERNS = {
    "compound assignment": r"\b\w+\s*(\+=|-= |\*=|/=)\s",
    "param type annotation": r"\(\w+\s*:\s*[A-Za-z]",
    "local type annotation": r"local\s+\w+\s*:\s*[A-Za-z]",
    "return annotation": r"\)\s*:\s*[A-Za-z][\w\.]*\s*(\n|$|\s)",
    "continue": r"\bcontinue\b",
    "if-expression": r"\bif\b[^=\n]*\bthen\b[^=\n]*\belse\b.*\bend\b",
    "generic/typeof": r"\btypeof\(",
}

for name, path in FILES:
    src = open(path, encoding="utf-8", errors="replace").read()
    found = {}
    for label, pat in PATTERNS.items():
        n = len(re.findall(pat, src))
        if n:
            found[label] = n
    print(f"{name}:")
    for label, n in sorted(found.items()):
        print(f"    {label}: {n}")
    if not found:
        print("    clean Lua 5.1-compatible")
