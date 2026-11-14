# AVH — World Zero Script Hub

Script hub Roblox untuk game **World Zero** (GameId: `985731078`), rebranding
**AVH**. Repository ini sengaja hanya mempublikasikan **hasil build** — semua
source code, tooling, dan dokumentasi internal tidak disimpan di sini.

## Isi repository

```
dist/
├── avh.luau      ← bundle utuh, TER-OBFUSCATE (Prometheus: string encryption,
│                   constant array, number obfuscation, name mangling) - tanpa key
├── avh_key.luau  ← gate Panda PUSL-V4 (serviceId "avhsc") + bundle ter-obfuscate;
│                   hanya jalan kalau key valid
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

**Versi key** (`dist/avh_key.luau`, auth Panda PUSL-V4) — set key sebelum
eksekusi:

```lua
getgenv().AVH_Key = "key-kamu-di-sini"
local ok, err = pcall(loadstring(game:HttpGet("https://raw.githubusercontent.com/qiraxyz/wz-silent/main/dist/avh_key.luau")))
```

Bila key tidak ada/invalid: script berhenti sebelum bundle jalan dan mencetak
tautan beli key dari `PUSL.getKeyUrl()`.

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
