<p align="center">
  <img src="assets/logo.svg" width="128" alt="Sorot logo">
</p>

<p align="center">
  Satu tombol Option, roda alat muncul di kursor. Semua jalan offline.
</p>

<p align="center">
  <a href="https://github.com/pahlevikun/sorot/actions/workflows/ci.yml"><img src="https://github.com/pahlevikun/sorot/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="https://github.com/pahlevikun/sorot/releases"><img src="https://img.shields.io/github/v/release/pahlevikun/sorot" alt="Release"></a>
  <img src="https://img.shields.io/badge/licence-MIT-blue.svg" alt="Licence">
  <img src="https://img.shields.io/badge/platform-macOS%2014%2B-lightgrey" alt="Platform">
</p>

<p align="center">
  <img src="docs/wireframes/01-wheel-selection.png" width="720" alt="Roda alat di seleksi teks">
</p>

- Tahan **Option**, roda muncul di kursor dengan maksimal lima alat yang cocok dengan konteks.
- Arahkan ke chip, lihat pratinjau, lepas Option untuk menerapkan atau menyalin hasil.
- Seret region saat Option untuk menangkap tabel ke TSV dengan OCR di perangkat.

## Cara pasang

1. Unduh `Sorot-1.0.0.dmg` dari [Releases](https://github.com/pahlevikun/sorot/releases).
2. Tarik Sorot ke Applications.
3. Buka dari Applications. Klik **Buka** pada peringatan Gatekeeper (build belum ditandatangani).
4. Izinkan **Accessibility** dan **Screen Recording** saat diminta.

SHA-256 DMG (isi setelah build rilis di Mac):

```
PENDING_MAC_BUILD
```

## Cara pakai

| Gestur | Hasil |
|---|---|
| Option + hover chip | Pratinjau transformasi |
| Lepas Option pada chip | Terapkan atau salin |
| Option singkat (&lt; 120 ms) | Tidak ada roda |
| Option + seret region | Marquee dan TSV |
| Command Z setelah toast | Urungkan edit |

## Tool yang tersedia

| ID | Judul | Konteks |
|---|---|---|
| uppercase | HURUF BESAR | seleksi |
| lowercase | huruf kecil | seleksi |
| titlecase | Huruf Judul | seleksi |
| slug | Slug | seleksi |
| copyplain | Salin polos | seleksi, desktop |
| trimlines | Rapikan baris | seleksi, terminal |
| sortlines | Urutkan baris | seleksi, terminal |
| uniquelines | Hapus duplikat | seleksi, terminal |
| base64 | Base64 | seleksi, desktop |
| sha256 | SHA256 | seleksi, desktop |
| md5 | MD5 | seleksi, desktop |
| prettyjson | Rapi JSON | seleksi |
| minifyjson | Rapat JSON | seleksi |
| urlencode | Encode URL | seleksi |
| urldecode | Decode URL | seleksi |
| jwt | Baca JWT | seleksi |
| unit | Ubah satuan | seleksi |
| timestamp | Ubah waktu | seleksi |
| tsv | Salin TSV | region |
| csv | Salin CSV | region |

## Privasi

Tidak ada jaringan, tidak ada akun, tidak ada analitik. Data tidak pernah keluar dari Mac Anda.

## Bangun sendiri

Prasyarat: Xcode 15 atau lebih baru, macOS 14 SDK.

```bash
git clone https://github.com/pahlevikun/sorot.git
cd sorot/Sorot
xcodebuild -scheme Sorot -destination 'platform=macOS' build
xcodebuild test -scheme Sorot -destination 'platform=macOS' -only-testing:SorotTests
open build/Release/Sorot.app
```

## Peta jalan

**v1.1.0** menambah alat AI dengan kunci sendiri dan opt in.

## Kredit

Nothing here is derived from another project.

## Lisensi

MIT. Lihat [LICENSE](LICENSE).
