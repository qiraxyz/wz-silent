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
└── src/
    ├── main.luau                     ← Entry point (dijalankan via executor)
    ├── data/
    │   ├── ClassData.luau            ← Data class (Swordmaster, Defender, dst.)
    │   └── PetData.luau              ← Data pet (Bite, Fireball, dst.)
    ├── library/
    │   └── ObsidianOld.luau          ← Salinan cadangan UI lib "Obsidian" (versi lama)
    └── util/
        └── UtilObfuscated.luau       ← Modul obfuscated (jangan diedit manual)
```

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
