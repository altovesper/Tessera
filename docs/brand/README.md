# Logo Tessera

Logo Tessera adalah gambar satu absen yang lulus semua pemeriksaan. Versi untuk dipresentasikan: buka `index.html` di browser. Arah visual aplikasinya ada di `ARAH.md`.

## Masalah

Absensi wajah mudah dicurigai. Pegawai bertanya ke mana fotonya pergi, HR bertanya kenapa seseorang ditolak, dan kebanyakan aplikasi hanya menjawab berhasil atau gagal. Tessera menjawab dengan tanda terima berisi tujuh pemeriksaan, jadi logonya juga harus bisa dibuka dan dijelaskan.

Syaratnya: pantas untuk perusahaan, tanpa gambar wajah, menyebut namanya sendiri, dan terbaca dari ikon ponsel sampai cap satu warna.

## Gagasan

| Bagian | Arti |
|---|---|
| Bingkai, 12 ubin | Pemindai yang mengunci wajah |
| Token di tengah | *Tessera* berarti kepingan mosaik, dan di Romawi kuno juga keping tanda masuk |
| Huruf T, 7 ubin | Tujuh pemeriksaan. Palang: akurasi GPS, keaslian lokasi, area kerja. Batang: perangkat, tantangan gerak, wajah asli, kecocokan wajah |

Urutan ubin sama dengan urutan `CheckKind` di `packages/core`.

## Arah yang dicoba

| Arah | Penilaian |
|---|---|
| Bingkai dan token polos | Rapi, tetapi tengahnya kosong dan bisa milik aplikasi pemindai apa pun |
| T tinggi dari ubin | Terbaca, tetapi kurus dan tenggelam di antara ubin bingkai |
| T lebar dari ubin | Pada 32 px terbaca sebagai pesawat atau salib |
| T padat | Paling mudah dibaca, tetapi cerita tujuh pemeriksaan hilang |
| T tanpa bingkai | Kuat di ukuran kecil, tetapi umum dan lepas dari pemindaian wajah |
| **Token berhuruf T** | Dipilih: mempertahankan bingkai dan token, memberi nama, dan setiap ubin punya arti |

## Konstruksi

Kanvas 96 satuan, gambar di `explore/construction.svg`.

| Bagian | Nilai |
|---|---|
| Ubin bingkai | 13, sudut 1,6, nat 2,5, tepi 8 |
| Token | 46, sudut 2,8 |
| Palang T | 3 ubin 8 x 8, nat 1 |
| Batang T | 4 ubin 8 x 4,75, nat 1 |

Koreksi optik: ubin batang dipipihkan supaya T tidak keluar dari token. Di bawah 41 px tujuh ubin disatukan (`tessera-mark-small.svg`), dan pada 16 px bingkai dilepas (`favicon.svg`). Huruf T adalah lubang, jadi warna latar terlihat melaluinya.

## Warna

| Nama | Hex | Peran |
|---|---|---|
| Tinta | `#0F1B2D` | Bingkai, tulisan |
| Lapis | `#2449C4` | Token di latar terang |
| Lapis terang | `#7D97FF` | Token di latar tinta |
| Ubin terang | `#E9EDF5` | Bingkai di latar tinta |

Hijau, kuning tua, dan merah milik hasil pemeriksaan, tidak pernah dipakai untuk logo.

## Aturan pakai

- Ruang kosong selebar satu ubin bingkai di setiap sisi.
- Lockup minimal 24 px tinggi, tanda lengkap 41 px, versi kecil 20 px, favicon 16 px.
- Jangan mengubah jumlah ubin, menaruh wajah di bingkai, memberi gradien atau bayangan, atau memakai bingkai tanpa token.
- Token hasil absen hanya untuk absen yang benar-benar ada, bukan hiasan.

## Berkas

| Berkas | Untuk |
|---|---|
| `tessera-lockup.svg`, `-reverse.svg` | Kepala halaman dan dokumen |
| `tessera-lockup-small.svg`, `-small-reverse.svg` | Lockup di bawah 41 px, misalnya di navigasi |
| `tessera-mark.svg`, `-reverse.svg`, `-mono.svg` | Tanda mandiri |
| `tessera-mark-small.svg`, `-small-reverse.svg` | Di bawah 41 px |
| `tessera-app-icon.svg`, `.png` | Ikon aplikasi, 1024 px |
| `favicon.svg` | Tab browser |
| `src/marks.py`, `page.py`, `build.py` | Sumber. `python docs/brand/src/build.py` menulis ulang semua berkas di sini beserta ikon web, Android, dan iOS |

Huruf Instrument Sans, Hanken Grotesk, dan IBM Plex Mono berlisensi SIL Open Font License. Semua bentuk digambar sendiri.
