# Tessera: arah visual (draf 25 Des 2026)

Draf untuk disetujui sebelum tahap desain. Menggantikan token lama di `FONDASI.md` bagian 7 setelah disetujui.

## Dunia visual: ubin dan token

*Tessera* adalah ubin kecil penyusun mosaik, dan di Romawi juga token kecil yang membuktikan seseorang berhak masuk atau pernah hadir. Tessera memakai dua makna itu:

- **Ubin.** Setiap pemeriksaan adalah satu ubin. Tanda terima verifikasi adalah susunan ubin yang lengkap: tujuh ubin lulus membentuk satu bukti hadir. Ubin yang gagal tampil kosong bergaris, ubin yang dilewati pudar. Pola ini dipakai di tanda terima, rekap harian (satu ubin per pegawai per hari), dan peta (titik absen sebagai ubin kecil, bukan pin bulat).
- **Token.** Logo adalah token di tengah bingkai pemindai yang tersusun dari ubin: wajah yang sedang diverifikasi dan bukti hadir yang dihasilkannya.

Alasan: produk lain di kategori ini memakai ikon sidik jari, jam, atau wajah generik. Ubin memberi Tessera bentuk sendiri yang juga menjelaskan cara kerjanya (pemeriksaan yang disusun menjadi bukti).

## Register

Formal korporat untuk HR, operasional, dan keamanan perusahaan. Tenang, presisi, padat informasi di konsol, lega di ponsel. Acuan kerapian: panel ExTract (permukaan putih, garis netral tipis, tipografi ringkas) dan standar SantriLink dan Mercu untuk pita kepala dan identitas. Tanpa doodle, tanpa bayangan keras, tanpa krem.

## Warna

| Token | Hex | Peran |
|---|---|---|
| `ink` | `#0F1B2D` | Teks utama, pita kepala konsol, layar kamera |
| `lapis` | `#2449C4` | Aksen merek: token di logo, aksi utama di latar terang, tautan |
| `lapis-light` | `#7D97FF` | Aksen di latar gelap (layar kamera, pita kepala) |
| `porcelain` | `#F4F5F7` | Latar isi (abu dingin, bukan putih polos dan bukan krem) |
| `sheet` | `#FFFFFF` | Kartu dan panel |
| `rule` | `#DDE1E8` | Garis 1 px |
| `muted` | `#5B6474` | Teks pendukung |
| `pass` | `#1C8C5E` | Lulus, Hadir |
| `warn` | `#B7791F` | Terlambat, Perlu tinjau |
| `fail` | `#C8372D` | Ditolak |

Lapis dipilih karena biru adalah warna kepercayaan di perangkat lunak korporat, tetapi lapis yang jenuh membedakan Tessera dari biru SaaS yang pucat. Status memakai warna, ikon, dan kata sekaligus, tidak pernah warna saja.

## Huruf

- **Instrument Sans** untuk judul dan nama merek: tegas dan sedikit sempit, cocok untuk konsol padat.
- **Hanken Grotesk** untuk isi.
- **IBM Plex Mono** hanya untuk angka tanda terima, skor, koordinat, dan kode pegawai.

## Komponen khas

- **Tanda terima ubin:** kolom tujuh ubin di samping baris pemeriksaan; ubin terisi satu per satu (40 ms) saat pemeriksaan selesai.
- **Layar kamera:** latar `ink`, bingkai pemindai dari ubin yang merapat saat wajah pas, token lapis menyala saat lulus.
- **Pita kepala konsol:** `ink` dengan pola ubin halus (opasitas rendah), sapaan dan ringkasan hari ini, tepi bawah bergerigi ubin yang mengalir ke isi.
- **Peta:** area lokasi sebagai poligon bergaris lapis; titik absen sebagai ubin kecil hijau atau merah.

## Logo (draf)

Berkas di folder ini: `tessera-mark.svg`, `tessera-mark-reverse.svg`, `tessera-mark-mono.svg`, `tessera-lockup.svg`, `tessera-lockup-reverse.svg`, `tessera-app-icon.svg`, `favicon.svg`. Eksplorasi di `explore/`.

Konstruksi: kisi 96 unit, ubin 13 unit dengan celah 2,5 unit, tiga ubin per sudut membentuk bingkai pemindai, token 36 unit di tengah. Tetap terbaca di 20 px.

Yang masih dikerjakan di tahap desain: wordmark diubah menjadi kurva (tidak bergantung huruf terpasang), lembar konstruksi, varian ikon Android adaptif, dan uji berdampingan dengan logo SantriLink dan Mercu.
