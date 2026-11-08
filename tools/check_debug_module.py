# Ad-hoc Luau syntax check for the debug tools module: Lua 5.4 load() with a
# mechanical for-in -> pairs() rewrite (parse-only, generalised iteration).
import re
import sys

from lupa import lua54

path = sys.argv[1] if len(sys.argv) > 1 else r"src\main\14-debug-tools.luau"
src = open(path, encoding="utf-8").read()

lines = src.split("\n")
out = []
for ln in lines:
    m = re.match(r"^(\s*)for\s+([^=]+?)\s+in\s+(.*?)\s+do\s*$", ln)
    if m and "=" not in m.group(2):
        indent, keys, expr = m.groups()
        out.append("%sfor %s in _pairs(%s) do" % (indent, keys, expr))
    else:
        out.append(ln)

prelude = 'local _pairs = function(t) if type(t) == "table" then return next, t else return function() return nil end, nil, nil end end\n'
transformed = prelude + "\n".join(out)

L = lua54.LuaRuntime(encoding=None)
loader = L.eval('function(src) local f, e = load(src, "=debug14"); return f ~= nil, tostring(e) end')
ok, err = loader(transformed.encode("utf-8"), b"")
print("parse ok:", ok, err)
print("lines:", len(lines))

# sanity greps that must never appear
for bad in ["Placeholder2", "Mt_check", "AVH_Spy.Categories = nil", "Title ="]:
    print("leftover %r:" % bad, bad in src)
# balanced end sanity (rough): count block openers vs end
openers = len(re.findall(r"\b(if|for|while|function|repeat)\b", src.replace("--", "\n--")))
# crude, informational only
print("keyword openers (rough):", re.findall(r"\b(if|for|while)\b", src)[:60].count)
