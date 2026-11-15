# AVH — World Zero Script Hub

Script hub Roblox untuk game **World Zero** (GameId: `985731078`), rebranding
**AVH**. Repository ini sengaja hanya mempublikasikan **hasil build** — semua
source code, tooling, dan dokumentasi internal tidak disimpan di sini.

## Isi repository

```
dist/
├── avh.luau      ← bundle utuh, TER-OBFUSCATE (Prometheus: string encryption,
│                   constant array, number obfuscation, name mangling) - tanpa key
├── avh_key.luau  ← gate Panda PUSL-V4 (serviceId "avhsc", TER-OBFUSCATE juga)
│                   + bundle ter-obfuscate; dialog input key pakai UI library
│                   yang sama dengan menu, key tersimpan otomatis (AVH/panda_key)
│                   dan divalidasi senyap di run berikutnya
└── wz-hub.luau   ← loader kecil (545 bytes), fetch bundle via HttpGet
```

## Cara pakai

**Loader (disarankan)** — error dilaporkan jelas, bukan senyap:

```lua
local ok, err = pcall(loadstring(game:HttpGet("https://raw.githubusercontent.com/qiraxyz/wz-silent/main/dist/wz-hub.luau")))
```

**Langsung ke bundle** (pola pcall wajib — bentuk `loadstring(...)()` polos
gagal senyap di sebagian executor):

```lua
local ok, err = pcall(loadstring(game:HttpGet("https://raw.githubusercontent.com/qiraxyz/wz-silent/main/dist/avh.luau")))
```

**Versi key** (`dist/avh_key.luau`, auth Panda PUSL-V4):

```lua
local ok, err = pcall(loadstring(game:HttpGet("https://raw.githubusercontent.com/qiraxyz/wz-silent/main/dist/avh_key.luau")))
```

- Tanpa key tersimpan: muncul **dialog input key** (UI library yang sama dengan
  menu) → paste key → Activate. Tombol "Copy key link" menyalin tautan beli key.
- Key yang valid **otomatis tersimpan** di `AVH/panda_key` — run berikutnya
  divalidasi senyap, tanpa input ulang (rejoin/teleport pun tidak perlu).
- Key invalid/expired → tersimpanan dihapus, dialog muncul lagi. Bisa juga set
  `getgenv().AVH_Key = "key"` sebelum eksekusi sebagai override programatik.
- Bila validasi gagal, script berhenti sebelum fitur apapun jalan dan mencetak
  tautan beli key (`PUSL.getKeyUrl()`).

## Catatan

- `dist/avh.luau` di-obfuscate secara lokal dengan
  [Prometheus](https://github.com/prometheus-lua/Prometheus) (tanpa VM register,
  agar runtime tetap ringan) setelah pra-proses
  [darklua](https://github.com/seaofvoices/darklua).
- Update bundle cukup dengan menimpa `dist/avh.luau` — loader tidak perlu
  diubah, dan payload auto-execute yang sudah tersimpan akan meng-fetch
  versi baru pada run berikutnya.
- Setiap kali menjalankan ulang di sesi yang sama, **rejoin dulu** — script
  memberi peringatan `[AVH] script is already running in this session`
  bila sesi masih menjalankan instance lama.
