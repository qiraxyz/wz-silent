# wz-hub

Script hub Roblox untuk game **World Zero** (GameId: `985731078`), di-*maintain*
oleh **arveliohub** (source original dibuat oleh `justdoingrandomstuff`).
Ditulis dalam **Luau** dan dirancang untuk dijalankan melalui executor
(menggunakan `getgenv`, `cloneref`, `protectgui`, dll.).

> Catatan restrukturisasi: file asli tidak punya ekstensi dan sekarang ditata
> di bawah `src/` dengan nama `.luau`. Rebranding (nov 2026): prefix cache/log
> `JDRS` → `AVH`, fetch runtime pindah ke repos `arveliohub`, footer + invite
> discord diperbarui.

## Struktur Proyek

```
wz-hub/
├── README.md
├── AUDIT.md                              ← hasil audit keamanan
├── build.py                              ← assembler bundle -> dist/wz-hub.luau
├── dist/
│   └── wz-hub.luau                       ← ARTIFACT yang di-load via loadstring
├── tools/
│   └── split_main.py                     ← one-time splitter (invariant dokumen)
└── src/
    ├── data/
    │   ├── ClassData.luau                ← data skill class (module, return ClassData)
    │   └── PetData.luau                  ← data skill pet (module, return PetData)
    ├── library/
    │   └── ObsidianOld.luau              ← fallback UI lib Obsidian versi lama (module)
    ├── util/
    │   └── UtilObfuscated.luau           ← artefak compiled lama; DO NOT edit
    └── main/                             ← 13 modul koncern + 14-debug-tools + 15-trading (stitch-order = load order)
        ├── 01-bootstrap.luau             ← killswitch GameId, anti double-run, SetGlobal, MakeGuiElement
        ├── 02-error-gui.luau             ← EF + MakeErrorGui system
        ├── 03-executor-env.luau          ← executor functions, ReturnService, RS paths, shared scripts
        ├── 04-game-context.luau          ← game variables, SV/ISV setup, autoexecute, locations
        ├── 05-messaging.luau             ← RequestMessage webhook, SaveErrorToFile, ignore dates
        ├── 06-storage.luau               ← SaveScriptToFiles, script tables, format utils, ping checks
        ├── 07-hooks.luau                 ← CreateHookOnFunction, MobScanner
        ├── 08-dungeon-flow.luau          ← pings, difficulty/lives/party, replay/rejoin/restart, chests, quests
        ├── 09-items.luau                 ← rarity, equip, coins, guild, shops, mass sell
        ├── 10-ui-window.luau             ← toggles, Obsidian library, window + semua tabs
        ├── 11-ui-functions.luau          ← tab functions (general/event/class/dungeon/guild/shop/misc)
        ├── 12-dungeon-runtime.luau       ← attack data, mission hooks, teleport parts, spawn
        ├── 13-finalization.luau          ← cleanup, save manager, configs, toggle menu, leaderboard
        ├── 14-debug-tools.luau           ← [bundle-only] AVH debug tools: tab "Debug" (remote/HTTP/property spy,
                                            endpoint picker + scan stages, filter include/exclude, copy/export log,
                                            call stack dump) — opt-in via toggle master, default OFF
        └── 15-trading.luau               ← [bundle-only] AVH trading: detektor purchase `Remotes.Shop_PurchasedFromShop`
                                            → embed Discord ke 2 webhook user (filter Own Booth / Capture All),
                                            info gold live + icon coin opsional, settings `AVH/trading.json`
```

### Invariant `src/main/` (penting untuk maintenance)

Monolith `main.luau` asli sudah **dipecah menjadi 13 modul koncern** — dan pembagiannya
**lossless**: menyambung 13 file itu dengan urutan angka (`01` → `13`) menghasilkan byte
IDENTIK dengan monolith aslinya, sehingga perilaku runtime tidak berubah. Modul
`14-debug-tools.luau` (debug tools) dan `15-trading.luau` (purchase detection, port dari
liomarket.luau) ditambahkan belakangan (tidak ada di monolith asli; bundle-only). Konsekuensinya:

- **Jangan ubah batas antar modul** (`tools/split_main.py` yang definisikan cut lines —
  lihat `BOUNDARIES`). Botak kasus "hidden dependency": variabel lokal yang dibuat di satu
  modul dan dipakai di modul lain hanya aman karena *stitch order* tetap terjaga.
- Kode baru ditulis di modul koncern yang relevan, atau buat modul baru bernomor
  di tengah (angka desimannya, mis. `08a-x.luau`) — **urutan menyambung = urutan load**.
- Perilaku antar-modul bersandar pada luasnya state bersama `SV`/`ISV` — pelihara pola itu
  bila menambahan fitur.
- `build.py` selalu mengembun 15 file itu (plus 3 modul data/library) menjadi satu
  `dist/wz-hub.luau`; patch fetch runtime (envelope embedded) + expose-window patch
  untuk debug tools tetap dilakukan di build time.

## Isi Tiap File

| File | Deskripsi |
|------|-----------|
| `src/main.luau` (7.658 baris) | Checker GameId World Zero, proteksi anti double-run, GUI error handler (EF), koneksi ke services & remotes game, pengambilan UI library Obsidian, pembuatan window + tabs, dan logika dungeon farming. **Inilah file yang dijalankan.** |
| `src/data/ClassData.luau` (309 baris) | Tabel skill per class + helper `GetRemote()` yang mencari remote bernama `Skillset_<Class>_<Remote>` di `ReplicatedStorage.Remotes`. Modul referensi (_returns `ClassData`_). |
| `src/data/PetData.luau` (557 baris) | Tabel skill pet (Bite, Scratch, Fireball, HealPulse, dst.) untuk automasi pet (_returns `PetData`_). |
| `src/library/ObsidianOld.luau` (9.303 baris) | Salinan lokal UI library **Obsidian** versi lama, sebagai fallback — saat runtime script tetap mengambil library dari GitHub (`justdoingrandomstuff/old_obsidian_library` atau `deividcomsono/Obsidian`) dan menyimpannya ke file executor. |
| `src/util/UtilObfuscated.luau` | Modul ter-obfuscate (`string.char`, `bit32.bxor`, `loadstring`). Di-obfuscate pada langkah build; jangan diedit manual. Isinya tidak terbaca langsung. |

## Cara Menjalankan

Ditujukan untuk dijalankan sebagai one-time script di executor, bukan bagian
dari build Roblox Studio. Isi `src/main.luau` disalurkan via loadstring/HttpGet
pada build sebenarnya.

## Build Bundle (single-file loader)

`build.py` menggabungkan seluruh `src/` menjadi **satu file** yang bisa di-host
di raw GitHub dan dijalankan via loadstring:

```
python build.py                 # -> dist/wz-hub.luau
python deob/verify_bundle.py    # verifikasi patch & byte-exact modules
```

Yang ter-embed di bundle (tidak perlu download):

- `src/data/ClassData.luau` (`__require("ClassData")`)
- `src/data/PetData.luau` (`__require("PetData")`)
- `src/library/ObsidianOld.luau` (`__require("ObsidianOld")` — dipakai
  untuk cabang executor lama, menggantikan fetch `old_obsidian_library`)

Yang tetap di-fetch runtime (tidak masuk bundle karena tidak ada copy-nya):
Obsidian Library baru (executor modern), SaveManager addon, autofarm
extension, Cobalt/Dex (tombol debug user-triggered).

Contoh distribusi (host `dist/wz-hub.luau` di repo GitHub, lalu):

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/arveliohub/wz-hub/main/dist/wz-hub.luau"))()
```

## Format Data

Setiap entry skill mengikuti format:

```lua
{ NumberOfAttacks, AttackName, Cooldown, Type, Range }
```

Lihat komentar besar di atas `src/data/ClassData.luau` dan
`src/data/PetData.luau` untuk modifier `SkipFirst`, `Rollback`, `IncrementD`,
dan `AddCd`.

## Pemilihan Library (executor support)

`src/main.luau` baris ~3096 memilih UI library saat runtime:

| Kondisi | Library |
|---------|---------|
| `SV.BadExecutor == true` | `old_obsidian_library` (versi lama, lebih kompatibel) |
| Executor modern | Obsidian versi baru (`deividcomsono/Obsidian`) |

Salinan `src/library/ObsidianOld.luau` adalah file fallback untuk eksesor lama
yang gagal `game:HttpGet` — ditempatkan via `SaveScriptToFiles`.
