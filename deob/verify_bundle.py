# Verifies the generated bundle:
#   1. patched sites / embedded modules / exclusions present as expected
#   2. main.luau section in bundle == patched main byte-exact
#   3. Lua-syntax check of the Lua-5.1-clean data modules (ClassData, PetData)
#     (main & ObsidianOld use Luau-only syntax; concatenation was surgical so a
#      dedicated luau parser is the future step if strict checks are desired)
import hashlib
import os
import re
import sys

os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from lupa import lua54  # noqa: E402

BUNDLE = os.path.join("dist", "wz-hub.luau")

with open(BUNDLE, "rb") as f:
    data = f.read()
d = data.decode("utf-8", "replace")

fails = []


def check(label, ok):
    print(("PASS " if ok else "FAIL "), label)
    if not ok:
        fails.append(label)


checks = {
    "ClassData embedded": '__require("ClassData")' in d,
    "PetData embedded": '__require("PetData")' in d,
    "ObsidianOld embedded": '__require("ObsidianOld")' in d,
    "legacy library fetch fully removed": "old_obsidian_library" not in d,
    "Veltrinix c fetch removed": "Veltrinix/oldobsidianlibrary/main/c" not in d,
    "Veltrinix p fetch removed": "Veltrinix/oldobsidianlibrary/main/p" not in d,
    "new Obsidian fetch kept (runtime)": "deividcomsono/Obsidian/main/Library.lua" in d,
    "SaveManager fetch kept (runtime)": "SaveManager.lua" in d,
    "main.luau included": "_G.ScriptRunning" in d,
    "__define shim present": "__define(" in d,
    "old util excluded": "UtilObfuscated" not in d,
    "rebrand: no JDRS prefix": "JDRS" not in d,
    "rebrand: owner = arveliohub": "arveliohub" in d,
    "rebrand: new discord invite": "discord.gg/782gpXHVvd" in d,
    "rebrand: dual credit footer": 'Footer = "Script made by: arveliohub (original by justdoingrandomstuff)"' in d,
    "rebrand: no stray old owner refs": d.count("justdoingrandomstuff") == 1,
    "debug: window exposed": "_G.AVH_DebugWindow = Window" in d,
    "debug: module applied": "AVH debug tools" in d and "AVHSpyMasterToggle" in d,
    "no double define": list(re.findall(r'__define\("(\w+)"', d)).count("ClassData") == 1,
}
for label, ok in checks.items():
    check(label, ok)

# Byte-exact module containment: each module source must appear verbatim
for name, rel in [("ClassData", "data/ClassData.luau"), ("PetData", "data/PetData.luau"), ("ObsidianOld", "library/ObsidianOld.luau")]:
    src_text = open(os.path.join("src", *rel.split("/")), encoding="utf-8", newline="").read()
    s_idx = d.find("-- ================ begin module: {}".format(name))
    e_idx = d.find("-- ================ end module: {}".format(name))
    ok = s_idx != -1 and e_idx != -1 and (src_text in d[s_idx:e_idx])
    segment_has_code = e_idx > s_idx
    check(f"{name} embedded verbatim", ok and segment_has_code)
    occurrences = d.count('__define("{}"'.format(name))
    check(f"{name} defined exactly once", occurrences == 1)
# Byte-exact main section check: reassemble main from module files, patch,
# and compare with what the bundle contains.
patched = ""
for p in [os.path.join("src", "main", n + ".luau") for n in [
    "01-bootstrap", "02-error-gui", "03-executor-env", "04-game-context",
    "05-messaging", "06-storage", "07-hooks", "08-dungeon-flow", "09-items",
    "10-ui-window", "11-ui-functions", "12-dungeon-runtime", "13-finalization",
    "14-debug-tools", "15-trading",
]]:
    patched += open(p, encoding="utf-8", newline="").read()
patched = patched.replace(
    '    Library = SaveScriptToFiles("https://raw.githubusercontent.com/arveliohub/old_obsidian_library/main/old_library", "L", 1)',
    '    Library = __require("ObsidianOld") -- [bundle] embedded (was: legacy UI lib fetch)',
).replace(
    '        ClassSkills = SaveScriptToFiles("https://raw.githubusercontent.com/arveliohub/oldobsidianlibrary/main/c", "C", 5.4)\n'
    '        PetSkills = SaveScriptToFiles("https://raw.githubusercontent.com/arveliohub/oldobsidianlibrary/main/p", "P", 4.5)',
    '        ClassSkills = __require("ClassData") -- [bundle] embedded (was: Veltrinix c fetch)\n'
    '        PetSkills = __require("PetData") -- [bundle] embedded (was: Veltrinix p fetch)',
).replace(
    "Window:SetCornerRadius(20)",
    "Window:SetCornerRadius(20)\n_G.AVH_DebugWindow = Window -- [bundle] expose main window to debug tools",
)
token = "-- ================ main.luau"
idx = d.find(token)
check("main section header found", idx != -1)
in_bundle_main = d[d.find("\n", idx) + 1 :]
expected_main = ("\n" + patched) if not patched.startswith("\n") else patched
check("main section byte-exact", in_bundle_main == expected_main)

# Lua-5.1-clean modules parse-check via Lua 5.4
L = lua54.LuaRuntime(encoding=None)
loader = L.eval("function(src) local f, e = load(src, '=mod'); return f ~= nil, tostring(e) end")
for name, rel in [("ClassData", "data/ClassData.luau"), ("PetData", "data/PetData.luau")]:
    src_bytes = open(os.path.join("src", *rel.split("/")), encoding="utf-8").read()
    ok, err = loader(src_bytes.encode("utf-8"), b"")
    check(f"{name} parses (Lua 5.4)", ok)
    if not ok:
        print("   err:", err)

print("size  :", len(data))
print("sha256:", hashlib.sha256(data).hexdigest())
if fails:
    print("VERIFICATION FAILED:", fails)
    raise SystemExit(1)
print("ALL CHECKS PASSED")
