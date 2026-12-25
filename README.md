<div align="center">

<img src="docs/brand/tessera-app-icon.png" alt="Logo Tessera" width="96" />

# Tessera

**Absensi wajah yang memberi tanda terima.**

Setiap absen melewati tujuh pemeriksaan. Hasil, skor, dan alasannya ditulis di satu tanda terima yang bisa dibaca pegawai dan HR.<br />
Proyek [SCRIPTA Team](https://scripta.web.id).

![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)
![go_router](https://img.shields.io/badge/go__router-18-0F1B2D)
![OpenStreetMap](https://img.shields.io/badge/peta-OpenStreetMap-2449C4)
![Lisensi](https://img.shields.io/badge/lisensi-MIT-0F1B2D)

</div>

![Demo Tessera: ponsel pegawai di samping konsol HR](docs/showcase/demo.webp)

Setiap absen dari ponsel terbang sebagai ubin ke mosaik di konsol, lalu kotak pegawainya ditandai dengan hasilnya.

![Video wajah ditolak di ponsel dan langsung tampak di konsol](docs/showcase/demo-ditolak.webp)

| | |
|---|---|
| **Masalah** | Absensi wajah biasanya hanya menjawab berhasil atau gagal. Pegawai tidak tahu kenapa ditolak, HR tidak punya bukti saat ada dugaan titip absen, dan orang khawatir fotonya disimpan. |
| **Untuk siapa** | Perusahaan dengan banyak lokasi kerja: pegawai yang bergerak, supervisor lapangan, dan HR. |
| **Yang kami bawakan** | Tujuh pemeriksaan yang bisa dijelaskan, batas lokasi yang digambar di peta, dan pratinjau akibat sebelum aturan diubah. |
| **Teknologi** | Dart dan Flutter untuk web dan ponsel dari satu basis kode, dengan mesin keputusan dalam Dart murni. |

**Status:** demo web. Kamera browser bisa dinyalakan, tetapi skor wajahnya masih simulasi. Keputusannya dibuat oleh mesin verifikasi yang sebenarnya. Nama perusahaan dan orang di layar adalah karangan.

## Masalah yang dihadapi

1. **Penolakan tanpa alasan.** Pegawai yang datang tepat waktu ditolak karena GPS lemah, tetapi yang tampil hanya "gagal".
2. **Titip absen.** Foto atau video rekan kerja diputar di depan kamera.
3. **Batas lokasi yang kasar.** Gudang jarang berbentuk lingkaran, sehingga radius selalu terlalu luas atau terlalu sempit.
4. **Aturan diubah sambil menebak.** Ambang yang diperketat bisa menolak puluhan orang yang benar, dan baru ketahuan besok paginya.
5. **Kekhawatiran privasi.** Pegawai tidak tahu apa yang disimpan dan cara menghapusnya.

## Yang kami bawakan

| Masalah | Jawaban di Tessera |
|---|---|
| Penolakan tanpa alasan | **Tanda terima** untuk setiap percobaan, termasuk yang ditolak: hasil, angka, batas, dan langkah berikutnya |
| Titip absen | **Gerakan acak, pemeriksaan foto atau layar, dan pencocokan** dengan templat pemilik akun |
| Batas lokasi yang kasar | **Area lingkaran atau poligon** yang digeser langsung di peta, dengan jarak ke tepi |
| Aturan ditebak | **Pratinjau akibat**: skor yang sudah ada dinilai ulang dengan ambang baru sebelum disimpan |
| Privasi | **Tanpa foto tersimpan** dan templat bisa dihapus pemiliknya sendiri |

## Untuk siapa

| Persona | Konteks | Memakai |
|---|---|---|
| **Dewi, staf gudang** | Di gerbang, satu tangan, menjelang sif | Aplikasi pegawai di ponsel |
| **Hendra, supervisor** | Meninjau absen yang ragu dan koreksi | Konsol web |
| **Maya, HR** | Memantau 64 pegawai di 4 lokasi | Konsol web |

## Tampilan

### Ponsel: pegawai

| Beranda | Kamera simulasi | Diterima | Video ditolak |
|---|---|---|---|
| ![Beranda dengan token hari ini yang masih kosong](docs/showcase/ponsel-beranda.webp) | ![Bingkai pemindai dan perintah tengok ke kiri](docs/showcase/ponsel-kamera.webp) | ![Tanda terima yang diterima](docs/showcase/ponsel-diterima.webp) | ![Tanda terima yang ditolak di pemeriksaan wajah asli](docs/showcase/ponsel-ditolak.webp) |

### Web: HR dan supervisor

Satu ubin untuk satu pegawai. Mosaiknya terisi saat orang datang.

![Konsol Hari ini](docs/showcase/hari-ini.webp)

| Batas lokasi di peta | Ambang dengan pratinjau akibat |
|---|---|
| ![Batas Gudang Cikarang di peta](docs/showcase/lokasi-kerja.webp) | ![Sebaran skor kecocokan wajah](docs/showcase/verifikasi.webp) |

### Landing

Wajah dan tanda terima di hero disusun dari ubin yang sama dan bisa dicoba: pilih siapa yang berdiri di depan kamera, lalu tanda terimanya terpasang baris demi baris.

![Landing Tessera saat video di ponsel ditolak](docs/showcase/landing-ditolak.webp)

Bagian masalah memakai kasus yang diberitakan di Lebong, Cirebon, dan Brebes, satu ubin untuk satu orang, lengkap dengan sumber dan statusnya.

![5.553 ubin merah, satu untuk setiap pegawai yang diduga absen palsu](docs/showcase/landing-masalah.webp)

Satu absen juga bisa diputar maju mundur untuk melihat bukaan mata, arah wajah, dan skor yang dibaca di setiap saat.

![Ponsel Dewi di samping grafik gerakan wajah](docs/showcase/landing-alur.webp)

## Logo

Huruf T di dalam token tersusun dari tujuh ubin, satu untuk setiap pemeriksaan. Palangnya memeriksa tempat, batangnya memeriksa ponsel dan orang. Di aplikasi, token yang sama diwarnai oleh hasil absen yang sebenarnya, sehingga absen yang lulus semua adalah logo Tessera itu sendiri.

Cerita lengkapnya, termasuk enam arah yang digambar dan alasan pemilihannya, ada di [`docs/brand`](docs/brand/README.md). Buka `docs/brand/index.html` untuk versi presentasi.

## Cara kerja

```mermaid
flowchart LR
  A[Lokasi] --> B[Akurasi GPS] --> C[Keaslian lokasi] --> D[Area kerja]
  D --> E[Perangkat] --> F[Tantangan gerak] --> G[Wajah asli] --> H[Kecocokan wajah]
  H --> I{Keputusan}
  I --> J[Diterima]
  I --> K[Perlu tinjau]
  I --> L[Ditolak]
```

Pemeriksaan berhenti di kegagalan pertama dan sisanya ditandai "tidak diperiksa". Skor wajah yang sedikit di bawah ambang masuk ke supervisor.

| Paket | Isi |
|---|---|
| `packages/core` | Mesin verifikasi, geofence lingkaran dan poligon, sif lintas tengah malam, pratinjau ambang. Tanpa ketergantungan pada Flutter |
| `packages/data` | 64 pegawai, 4 lokasi, dan sebulan riwayat dari seed tetap, beserta store yang dipakai kedua permukaan |
| `apps/tessera` | Aplikasi pegawai (`/m`), konsol HR (`/console`), dan demo berdampingan (`/demo`) |
| `site` | Landing statis di `/`, HTML, CSS, dan JavaScript tanpa kerangka |

## Belum ada

- Penilaian wajah dari gambar kamera, dengan model di perangkat (direncanakan YuNet, SFace, dan MiniFASNet)
- Penyimpanan antarkunjungan: demo kembali ke awal saat dimuat ulang
- Absen pulang di demo, izin dan cuti, jadwal, kiosk, dan server
- Build Android dan iOS yang sudah diuji di ponsel

Lokasi palsu tidak bisa dideteksi secara andal di browser. Pelacakan sepanjang hari, pencarian wajah 1:N, dan penggajian sengaja tidak dibuat.

## Menjalankan

Butuh Flutter 3.50 atau lebih baru.

```
flutter pub get
cd apps/tessera
flutter build web --no-web-resources-cdn
dart run tool/compose.dart
dart run tool/serve.dart
```

Buka http://localhost:8801 untuk landing atau http://localhost:8801/demo untuk demo. Ubin peta diambil dari OpenStreetMap dan butuh koneksi. `tool/compose.dart` memasang landing di depan hasil build Flutter; server lain perlu mengarahkan alamat tanpa berkas ke `app.html`.

## Pengujian

```
(cd packages/core && dart test)
(cd packages/data && dart test)
(cd apps/tessera && flutter test)
```

Uji aplikasi membuka setiap bagian konsol di lima lebar dari 390 sampai 1920 px, dan luapan tata letak membuat uji gagal. Alur absen, penolakan, koreksi, dan penghapusan templat juga dijalankan.

## Dokumen

| Berkas | Isi |
|---|---|
| [`docs/RISET_PASAR.md`](docs/RISET_PASAR.md) | Pembanding dan matriks fitur |
| [`docs/RISET_TEKNIS.md`](docs/RISET_TEKNIS.md) | Platform, lisensi model, dan rancangan pipeline wajah |
| [`docs/FONDASI.md`](docs/FONDASI.md) | Posisi, persona, permukaan, dan alur |
| [`docs/ERD.md`](docs/ERD.md) | Model data dan aturan integritas |
| [`docs/brand`](docs/brand/README.md) | Cerita logo, konstruksi, dan arah visual |
| [`docs/showcase`](docs/showcase/README.md) | Tangkapan layar |

Kode berlisensi MIT. Peta © kontributor OpenStreetMap.
