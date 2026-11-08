# Deobfuscator harness: runs the obfuscated Luau prelude in a sandboxed
# Lua 5.4 runtime and captures the payload that is handed to loadstring(),
# instead of executing it. All logging happens inside Lua; Python only reads
# the resulting tables afterwards.
import os

from lupa import lua54

TARGET = os.path.join("src", "util", "UtilObfuscated.luau")

BootLua = r"""
-- Mimic the Luau environment the obfuscated file expects.
bit32 = {
    band = function(a, b) return a & b end,
    bxor = function(a, b) return a ~ b end,
    bor = function(a, b) return a | b end,
    bnot = function(a) return ~ a & 0xFFFFFFFF end,
    lshift = function(a, n) return a << n & 0xFFFFFFFF end,
    rshift = function(a, n) return a >> n & 0xFFFFFFFF end,
    arshift = function(a, n) return a >> n & 0xFFFFFFFF end,
    extract = function(n, f, w) w = w or 1
        local mask = (1 << w) - 1
        return n >> f & mask end,
}

__CAPTURES = {}
__ERRLOG = {}
do
    local nE = 0
    local function E(kind, msg)
        nE = nE + 1
        __ERRLOG[nE] = tostring(kind) .. " || " .. tostring(msg)
    end

    loadstring = function(src, chunkname, env)
        __CAPTURES[#__CAPTURES + 1] = tostring(chunkname or "?") .. "\0" .. src
        return function() end  -- never executed; payload goes back to Python
    end

    __realerror = error
    __realassert = assert
    __realpcall = pcall

    error = function(msg, lvl)
        E("error()", tostring(msg))
        return __realerror(msg, lvl or 2)
    end
    assert = function(v, msg, ...)
        if not v then
            E("assert()", tostring(msg or "assertion failed!"))
        end
        return __realassert(v, msg, ...)
    end
    pcall = function(f, ...)
        local ok, err = __realpcall(f, ...)
        if not ok then
            E("pcall fail", tostring(err))
        end
        return ok, err
    end

    getgenv = getgenv or function() return _G end
    cloneref = cloneref or function(x) return x end
    protectgui = protectgui or function() end
    gethui = gethui or function() return _G end
    setclipboard = setclipboard or function() end
    writefile = writefile or function() end
    readfile = readfile or function() return "" end
    isfile = isfile or function() return false end
    queue_on_teleport = queue_on_teleport or function() end
    game = game or { GetService = function() return {} end, IsLoaded = function() return true end }
end
"""

with open(TARGET, "rb") as f:
    src = f.read()

L = lua54.LuaRuntime(unpack_returned_tuples=True, encoding=None)
L.execute(BootLua)

# Compile-check the target file (raises on syntax error)
L.eval("load")(src, b"=UtilObfuscated")

# Execute the loaded chunk using the ORIGINAL pcall (stored in __realpcall by
# BootLua *before* the file could overwrite the hooked pcall via its alias).
ok, err = L.eval(
    "function(src) "
    "  local f = load(src, '=util') "
    "  local ok, res = __realpcall(f) "
    "  return ok, tostring(res) "
    "end"
)(src)

print("exec ok:", bool(ok))
print("err:", repr(err))

# Dump errlog
n_err = L.eval("#__ERRLOG")
for i in range(1, n_err + 1):
    entry = L.eval(f"__ERRLOG[{i}]")
    try:
        print("LOG:", entry.decode("utf-8", "replace")[:400])
    except Exception:
        print("LOG: <bytes>", entry[:200])

# Dump captures
n_cap = L.eval("#__CAPTURES")
print("captured:", n_cap)
for i in range(1, n_cap + 1):
    entry = L.eval(f"__CAPTURES[{i}]")
    chunkname, payload = entry.split(b"\0", 1)
    name = chunkname.decode("utf-8", "replace")
    safe = "".join(c if c.isalnum() else "_" for c in name)[:40]
    out = os.path.join("deob", f"payload_{i}_{safe}.luau")
    with open(out, "wb") as f:
        f.write(payload)
    print(f"payload {i}: chunkname={name!r} len={len(payload)} -> {out}")
    print("  head:", payload[:120])
