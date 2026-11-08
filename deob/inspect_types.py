# Enumerate Luau type-annotation patterns in ObsidianOld.luau to know what the
# syntax-check normalizer must handle.
import os
import re

os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
p = os.path.join("src", "library", "ObsidianOld.luau")
src = open(p, encoding="utf-8", errors="replace").read()

pats = [
    r"local\s+\w+\s*:\s*\w+[\w\.\s]*=",  # local x: T =
    r"\(\w+\s*:\s*[A-Za-z][\w\.\s,\:<>]*\)",  # (arg: T)
    r"function\s*\([^)]*:\s*",  # any function with annotation
]
for pat in pats:
    ms = list(re.finditer(pat, src))
    print("PATTERN", pat, "->", len(ms))
    for m in ms[:30]:
        print("   ", src[max(0, m.start() - 30) : m.end() + 40].replace("\n", " "))
