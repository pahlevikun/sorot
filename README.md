<p align="center">
  <img src="assets/logo.svg" width="112" alt="Sorot">
</p>

<h1 align="center">Sorot</h1>

<p align="center">
  Roda alat di kursor. Tahan Option, pilih, lepas.<br>
  Semua jalan offline. Tanpa akun. Tanpa jaringan.
</p>

<p align="center">
  <a href="https://github.com/pahlevikun/sorot/actions/workflows/ci.yml"><img src="https://github.com/pahlevikun/sorot/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/lisensi-MIT-blue.svg" alt="MIT">
  <img src="https://img.shields.io/badge/macOS-14%2B-lightgrey.svg" alt="macOS 14+">
  <img src="https://img.shields.io/badge/dependensi-nol-brightgreen.svg" alt="Nol dependensi">
</p>

<p align="center">
  <img src="assets/preview-live.png" width="900" alt="Roda alat muncul di kursor, di atas dokumen yang sedang diedit">
</p>

## Kenapa

Raycast dan sejenisnya minta lo hafal nama perintah, buka jendela, lalu ketik.

Sorot tidak. Tahan Option di mana pun, roda muncul di kursor, isinya sudah
disaring sesuai apa yang ada di bawah pointer. Lepas di chip yang lo mau.

Tidak ada jendela baru. Tidak ada yang diketik. Tidak ada satu byte pun yang
keluar dari Mac.

## Cara pakai

| Gestur | Hasil |
|---|---|
| Tahan **Option** | Roda muncul, maksimal lima alat sesuai konteks |
| Geser ke sebuah chip | Chip menyala, pratinjau hasil muncul |
| Lepas **Option** di atas chip | Terapkan ke seleksi, atau salin ke clipboard |
| Tekan **Option** kurang dari 120 ms | Tidak terjadi apa pun |
| **Option** lalu seret area | Marquee, tabel di layar jadi TSV |
| **Command Z** selama toast muncul | Kembalikan teks asli |

Konteks yang dikenali: teks terseleksi, area yang diseret, terminal, dan
desktop kosong. Roda hanya menampilkan alat yang masuk akal untuk konteks itu.

## Alat yang tersedia

Semuanya offline, semuanya selesai di bawah satu milidetik.

| ID | Judul | Konteks | Hasil |
|---|---|---|---|
| `uppercase` | HURUF BESAR | seleksi | ubah di tempat |
| `lowercase` | huruf kecil | seleksi | ubah di tempat |
| `titlecase` | Huruf Judul | seleksi | ubah di tempat |
| `slug` | Slug | seleksi | ubah di tempat |
| `copyplain` | Salin polos | seleksi, desktop | clipboard |
| `trimlines` | Rapikan baris | seleksi, terminal | ubah di tempat |
| `sortlines` | Urutkan baris | seleksi, terminal | ubah di tempat |
| `uniquelines` | Hapus duplikat | seleksi, terminal | ubah di tempat |
| `base64` | Base64 | seleksi, desktop | clipboard |
| `sha256` | SHA256 | seleksi, desktop | clipboard |
| `md5` | MD5 | seleksi, desktop | clipboard |
| `prettyjson` | Rapi JSON | seleksi | ubah di tempat |
| `minifyjson` | Rapat JSON | seleksi | ubah di tempat |
| `urlencode` | Encode URL | seleksi | ubah di tempat |
| `urldecode` | Decode URL | seleksi | ubah di tempat |
| `jwt` | Baca JWT | seleksi | pratinjau |
| `unit` | Ubah satuan | seleksi | ubah di tempat |
| `timestamp` | Ubah waktu | seleksi | ubah di tempat |
| `tsv` | Salin TSV | area | clipboard |
| `csv` | Salin CSV | area | clipboard |

## Cara pasang

Rilis biner belum tersedia. Bangun sendiri, butuh Xcode 15 atau lebih baru:

```bash
git clone https://github.com/pahlevikun/sorot.git
cd sorot/Sorot
xcodebuild -scheme Sorot -destination 'platform=macOS' -configuration Release build
open ~/Library/Developer/Xcode/DerivedData/Sorot-*/Build/Products/Release/Sorot.app
```

Saat pertama jalan, macOS meminta dua izin:

- **Accessibility**, untuk membaca teks terseleksi, menulis balik hasilnya, dan
  menangkap tombol Option secara global.
- **Screen Recording**, hanya dipakai saat lo menyeret area untuk OCR.

Aplikasi muncul di menu bar. Tidak ada ikon di Dock.

## Bangun dan uji

```bash
cd Sorot
xcodebuild test -scheme Sorot -destination 'platform=macOS' -only-testing:SorotTests
```

Semua logika di `Core/` dan `Tools/` bebas AppKit dan SwiftUI, jadi bisa diuji
tanpa layar. Untuk host tanpa Xcode, ada harness yang menjalankan kasus uji yang
sama:

```bash
python3 scripts/verify-core.py
```

Bikin DMG tanpa tanda tangan, hanya jalan di macOS:

```bash
./scripts/build-dmg.sh
```

Skrip itu mencetak SHA-256 ke stdout. Artefaknya `build/Sorot-1.0.0.dmg`.

Regenerasi aset vektor dari sumber yang ada di repo:

```bash
python3 scripts/render_assets.py    # ikon app, logo, social preview
python3 scripts/render_glyphs.py    # glyph alat dan mark menu bar
python3 scripts/render_preview.py   # lembar pratinjau ikon dan buddy
python3 scripts/render_motion.py    # filmstrip motion
python3 scripts/check_icons.py      # pastikan cincin dan inti ada di tiap slot
```

## Arsitektur

```
Sorot/
  Core/       geometri roda, state machine, registry alat, bentuk tabel   murni
  Tools/      teks, data, satuan, tabel                                    murni
  Input/      event tap Option, pelacak kursor, aksesibilitas
  UI/         panel overlay, roda, chip, buddy, pratinjau, toast
  Services/   tangkap layar, OCR Vision, clipboard, setelan
  App/        Coordinator, satu-satunya pemegang state lintas modul
```

Satu panel transparan per layar pada level `.screenSaver`, click-through,
mengikuti kursor lewat poll 60 fps. Alasan tiap keputusan ada di
[docs/architecture.md](docs/architecture.md).

## Privasi

Tidak ada panggilan jaringan di versi 1.0. Tidak ada akun, tidak ada analitik,
tidak ada pelaporan crash. OCR berjalan di perangkat lewat Vision bawaan Apple.
Berkas dan teks tidak pernah meninggalkan Mac.

## Peta jalan

- **v1.0** alat offline, seperti sekarang.
- **v1.1** alat AI dengan kunci sendiri, opt in, mati secara bawaan.

## Kredit

Mekanisme roda dan pelacakan kursor terinspirasi oleh
Nothing here is derived from another project.

## Lisensi

MIT. Lihat [LICENSE](LICENSE).
