# Runs the captured layer-2 payload in sandboxed Lua 5.4, injecting a __SNAP
# hook right before the VM entry `return f(W,X,Y,{},0,3,true,g)` so we can dump
# the decrypted VM constants (strings), instructions and protos.
import os

from lupa import lua54

PAYLOAD = os.path.join("deob", "payload_1_jkalkhashlaslhasd.luau")

BootLua = r"""
bit32 = {
    band = function(a, b) return a & b end,
    bxor = function(a, b) return a ~ b end,
    bor = function(a, b) return a | b end,
    bnot = function(a) return ~ a & 0xFFFFFFFF end,
    lshift = function(a, n) return a << n & 0xFFFFFFFF end,
    rshift = function(a, n) return a >> n & 0xFFFFFFFF end,
}
__CAPTURES = {}
__ERRLOG = {}
__TOTALS = { strings = 0 }
do
    local nE = 0
    local function E(kind, msg)
        nE = nE + 1
        __ERRLOG[nE] = tostring(kind) .. " || " .. tostring(msg)
    end
    loadstring = function(src, chunkname)
        __CAPTURES[#__CAPTURES + 1] = tostring(chunkname or "?") .. "\0" .. src
        return function() end
    end
    __realerror = error
    __realassert = assert
    __realpcall = pcall
    error = function(msg, lvl) E("error()", tostring(msg)); return __realerror(msg, lvl or 2) end
    assert = function(v, msg, ...)
        if not v then E("assert()", tostring(msg or "assertion failed!")) end
        return __realassert(v, msg, ...)
    end
    pcall = function(f, ...)
        local ok, err = __realpcall(f, ...)
        if not ok then E("pcall fail", tostring(err)) end
        return ok, err
    end
    __SNAP = function(W, X, Y, g)
        __SNAPPED = { W = W, X = X, Y = Y, g = g }
    end
    getgenv = getgenv or function() return _G end
    cloneref = cloneref or function(x) return x end
    game = game or { GetService = function() return {} end, IsLoaded = function() return true end }
end
"""

with open(PAYLOAD, "rb") as f:
    src = f.read()

TAIL = b"return f(W,X,Y,{},0,3,true,g)"
assert src.count(TAIL) == 1, f"tail found {src.count(TAIL)} times"
injected = src.replace(TAIL, b"__SNAP(W,X,Y,g) return f(W,X,Y,{},0,3,true,g)")

L = lua54.LuaRuntime(unpack_returned_tuples=True, encoding=None)
L.execute(BootLua)
ok, err = L.eval(
    "function(src) "
    "  local f = load(src, '=payload') "
    "  local ok, res = __realpcall(f) "
    "  return ok, tostring(res) "
    "end"
)(injected)
print("exec ok:", bool(ok), "err:", err)
for i in range(1, L.eval("#__ERRLOG") + 1):
    e = L.eval(f"__ERRLOG[{i}]")
    print("LOG:", e.decode("utf-8", "replace")[:300])

# Inspect snapshot dimensions
print("Y rows:", L.eval("#__SNAPPED.Y"))
print("W rows:", L.eval("#__SNAPPED.Y"))


def _dump(base, key, depth=0, maxdepth=4):
    pass


# Collect all strings reachable in Y into consts.txt
strings_out = []
funcs = L.eval("__SExists")
# Do the traversal in Lua to avoid Python<->Lua overhead
LUF = L.eval(
    "function()"
    "  local out = {} "
    "  local seen = {} "
    "  local n = 0 "
    "  local function walk(v, path) "
    "    if type(v) ~= 'table' then return end "
    "    if seen[v] then return end seen[v] = true "
    "    for i, e in ipairs(v) do "
    "      if type(e) == 'string' and #e > 0 then "
    "        n = n + 1 out[n] = path .. '.' .. i .. ' | ' .. e "
    "      elseif type(e) == 'table' then "
    "        walk(e, path .. '.' .. i) "
    "      end "
    "    end "
    "  end "
    "  walk(__SNAPPED.Y, 'Y') "
    "  return table.concat(out, '\\n') "
    "end"
)
blob = LUF()
os.makedirs("deob", exist_ok=True)
with open(os.path.join("deob", "consts.txt"), "wb") as f:
    f.write(blob)
print("const strings first 40 lines:")
for line in blob.decode("utf-8", "replace").split("\n")[:40]:
    print("   ", line[:160])
print("total const lines:", blob.count(b"\n") + 1)
