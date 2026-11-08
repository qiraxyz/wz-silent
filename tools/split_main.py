# One-time migration tool (2026-11-08): splits the original monolithic
# src/main.luau into per-concern modules at exact line boundaries, such that
# concatenating the modules in order reproduces the original file byte-for-byte.
# The cut list must never change afterwards; build.py reads the resulting files.
#
# Layout decision (ranges are 1-based, [start, next_start)):
#   01-bootstrap.luau       1..47      GameId killswitch, anti double-run, SetGlobal, MakeGuiElement
#   02-error-gui.luau       48..325    EF + MakeErrorGui system
#   03-executor-env.luau    326..412   executor functions, ReturnService, RS paths, shared scripts
#   04-game-context.luau    413..639   game variables, SV/ISV setup, autoexecute, locations
#   05-messaging.luau       640..708   RequestMessage webhook, SaveErrorToFile, ignore dates
#   06-storage.luau         709..935   SaveScriptToFiles, script tables, format utils, ping checks
#   07-hooks.luau           936..1472  CreateHookOnFunction, MobScanner
#   08-dungeon-flow.luau    1473..2026 pings, difficulty/lives/party, replay/rejoin/restart, chests, quests
#   09-items.luau           2027..3034 rarity, equip, coins, guild, shops, mass sell
#   10-ui-window.luau       3035..5248 toggles, Obsidian library, window + all tabs
#   11-ui-functions.luau    5249..6926 tab functions (general/event/class/dungeon/guild/shop/misc)
#   12-dungeon-runtime.luau 6927..7721 attack data, mission hooks, teleport parts, spawn
#   13-finalization.luau    7722..end  cleanup, save manager, configs, toggle menu, leaderboard
import os

BOUNDARIES = [47, 325, 412, 639, 708, 935, 1472, 2026, 3034, 5248, 6926, 7721]
NAMES = [
    "01-bootstrap",
    "02-error-gui",
    "03-executor-env",
    "04-game-context",
    "05-messaging",
    "06-storage",
    "07-hooks",
    "08-dungeon-flow",
    "09-items",
    "10-ui-window",
    "11-ui-functions",
    "12-dungeon-runtime",
    "13-finalization",
]

SRC = os.path.join("src", "main.luau")
OUTDIR = os.path.join("src", "main")

with open(SRC, "rb") as f:
    raw = f.read()

lines = raw.split(b"\n")  # identity: b"\n".join(lines) == raw
assert b"\n".join(lines) == raw

# 1-based -> 0-based cut indices
cuts = [0] + BOUNDARIES + [len(lines)]
segments = []
for i in range(len(cuts) - 1):
    start, end = cuts[i], cuts[i + 1]
    segments.append(lines[start:end])

os.makedirs(OUTDIR, exist_ok=True)
for i, (name, seg) in enumerate(zip(NAMES, segments)):
    body = b"\n".join(seg)
    if i < len(segments) - 1:
        # restore the newline that split() removed at the seam
        body += b"\n"
    path = os.path.join(OUTDIR, name + ".luau")
    with open(path, "wb") as f:
        f.write(body)
    print(f"wrote {path} ({len(body)} bytes, lines {cuts[i] + 1}..{cuts[i + 1]})")

# Identity proof: re-join all modules, must equal the original file bytes
joined = b"".join(open(os.path.join(OUTDIR, n + ".luau"), "rb").read() for n in NAMES)
assert joined == raw, "REASSEMBLY MISMATCH - aborting"
print("identity check: reassembled bytes == src/main.luau  OK")
print("sha256 src:", __import__("hashlib").sha256(raw).hexdigest())
