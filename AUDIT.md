# Audit Keamanan — wz-hub

Tanggal: 2026-11-08 · Ruang lingkup: `src/**` (main.luau, ObsidianOld.luau, ClassData.luau, PetData.luau, UtilObfuscated.luau)

## Kesimpulan

**Tidak ditemukan kode malicious** — tidak ada webhook hardcoded, tidak ada telemetry, tidak ada exfiltrasi
(baca clipboard, snif keystroke, token `.ROBLOSECURITY`, POST ke endpoint pihak ketiga).
Satu-satunya jalur HTTP POST (`EF.SendRequest`) dipakai **hanya** untuk Discord webhook yang disediakan
pengguna sendiri dari input UI (fitur log dungeon/perk — dikecualikan sesuai instruksi).

## Temuan

| # | Temuan | Lokasi | Verdict |
|---|--------|--------|---------|
| 1 | POST HTTP terpusat: `RequestMessage(WebsiteLink, MessageContent)` | `main.luau:641-657` | Aman — URL = `SV.DiscordWebhookLink` |
| 2 | `SV.DiscordWebhookLink` hanya ditulis dari input UI webhook user | `main.luau:4897-4905` | Aman — tidak ada nilai hardcoded |
| 3 | Isi pesan webhook: nama dungeon, waktu clear, chest drops, item/perk yang di-keep, unlock mastery, cap limit, `PlayerName` (= `LocalPlayer.Name`), `DiscordPingType` (default `@everyone`) | `main.luau:1474-1498, 1940-1950, 2010-2022, 3008-3021, 4945-4954` | Aman — data game ke webhook milik user sendiri |
| 4 | `game:HttpGet` outbound: thumbnails.roblox.com (image), script dari repos milik maintainer (`arveliohub/World-Zero` autofarm, `arveliohub/old_obsidian_library`, `arveliohub/oldobsidianlibrary` c/p, `deividcomsono/Obsidian`) — sejak rebrand nov 2026 pindah dari repos author asli | `main.luau:496, 1857, 3098-3100, 6993-6994, 7874` | Aman — dengan catatan supply-chain di bawah |
| 5 | Debug tools user-triggered: `remote spy` = Cobalt (gitlab `upio/cobalt`), `dex` = DexPlusPlus (`AZYsGithub/DexPlusPlus/releases/latest/download`) | `main.luau:5159-5174` | Aman — tombol manual, bukan autorun; versi `latest` berarti mutable |
| 6 | `writefile` hanya ke folder lokal executor `AVH/*` (error log, image cache, rejoin data, setting, tanggal download) | `main/*.luau` | Aman — hanya data lokal |
| 7 | Debug tools (nov 2026, `src/main/14-debug-tools.luau`, bundle-only): opt-in spy hooks (`__namecall`/`__index`, `getconnections` Rx callbacks, wrap `request`-style globals) → log console; opsional `appendfile("AVH/debug_log.txt")` + `setclipboard` untuk copy log | `14-debug-tools.luau` | Aman — tidak ada jaringan baru; semua hook default OFF dan di-restore saat toggle off; file log lokal + clipboard hanya saat user aktifkan |
| 8 | Trading module (nov 2026, `src/main/15-trading.luau`, bundle-only; port dari liomarket.luau): listener `Remotes.Shop_PurchasedFromShop` → kirim embed ke **webhook yang diisi USER** (max 2) via `RequestMessage`; opsional URL `assetdelivery.roblox.com` (official Roblox, hanya sebagai thumbnail embed dari asset ID coin); settings lokal `AVH/trading.json` | `15-trading.luau` | Aman — pattern sama dengan webhook fitur hub lama (data game → webhook milik user); tidak ada fetch ke repos pihak ketiga; URL webhook divalidasi input user sendiri |
| 7 | `queue_on_teleport` (`EF.Queue`): re-load script setelah teleport server → fetch ulang script dari repo author | `main.luau:333, 496, 6968` | Netral — perilaku sah; konten runtime datang dari repo eksternal |
| 8 | Killswitch: `game:Shutdown()` bila GameId ≠ 985731078 (World Zero) | `main.luau:4-6` | Benign — anti cross-game |
| 9 | Anti double-run `_G.ScriptRunning`; pembersihan locals di akhir (`= nil`) | `main.luau:8-11, 7843-7870` | Benign — proteksi tamper |
| 10 | UI library ObsidianOld: tidak ada POST/webhook/websocket; hanya `HttpGet` icon asset GitHub (`lucide-roblox-direct`) | `ObsidianOld.luau:31, 1068` | Aman |
| 11 | Anti-tamper built-in: cek `type(loadstring)..type(pcall)`, pesan "jkalkhashlaslhasd Protection v2" | `UtilObfuscated.luau` | Benign — proteksi paket; tidak menunjukkan aktivitas jaringan |
| 12 | ClassData/PetData: murni tabel data + helper `GetRemote()`, tanpa I/O jaringan | `data/*.luau` | Aman |

## Rebranding log (nov 2026)

- Prefix `JDRS` (72x: print/warn log + semua path cache `JDRS/...`) → `AVH`
- URL fetch runtime: repos `justdoingrandomstuff` & `Veltrinix` → repos `arveliohub`
  (harus dipastikan tersedia di repos tujuan: `World-Zero/autofarm`,
  `old_obsidian_library/old_library`, `oldobsidianlibrary/c` & `p`)
- Footer: `Script made by: arveliohub (original by justdoingrandomstuff)`
- Invite discord (tombol copy) → `discord.gg/782gpXHVvd`
- Konsekuensi: pemakai lama yang punya folder `JDRS/...` tidak akan membaca
  setting dari folder baru `AVH/...` — namespace bersih, cache tua terabaikan.

## Catatan supply-chain (bukan malware, tapi risiko kepercayaan)

1. Script yang di-fetch saat runtime dapat berubah tanpa pemberitahuan dari sisi server. Sejak rebranding
   (nov 2026), repos autofarm/legacy lib/c/p milik **arveliohub** — artinya dependensi tadi kini berada
   kendali maintainer itu sendiri; pastikan file-file itu benar-benar ada di repos tersebut
   (autofarm, old_obsidian_library/old_library, oldobsidianlibrary/c & p), else runtime akan gagal
   saat `SaveScriptToFiles` meng-fetch. Lib deividcomsono (Obsidian/SaveManager) tetap pihak ketiga.
   `SaveScriptToFiles` meng-cache file ke disk executor, jadi risiko hanya muncul saat pembaruan
   di-fetch. Mitigasi: pin ke commit tertentu atau cache manual.
2. UtilObfuscated.luau adalah bundle terkompilasi yang didistribusikan via loadstring raw GitHub. Tidak ada
   string plain URL/webhook; kontennya terencode (VM + konstanta bit32.bxor), sehingga audit statisnya tidak
   exhaustif. Jika memang ini bundle seluruh `src` (sesuai asumsi Anda), permukaan jaringannya setara dengan
   hasil audit di atas — tidak menambah jalur jaringan baru. Cara murah memonitor perubahan: simpan hash file
   SHA256 setiap distribusi dan bandingkan.

## Yang sudah diverifikasi tidak ada

- [x] webhook `discord.com/api/webhooks` hardcoded (hanya placeholder UI)
- [x] token `.ROBLOSECURITY` / cookies
- [x] baca clipboard (hanya `setclipboard` menulis invite Discord)
- [x] sniffing keystroke / listener global
- [x] websocket / telemetry eksternal
- [x] POST ke endpoint selain webhook user
- [x] export `_G`/`getgenv` berisi data user (hanya `Library` dari UI lib dan flag script)
