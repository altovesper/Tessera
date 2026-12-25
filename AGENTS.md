# Tessera: absensi wajah untuk perusahaan

Tessera adalah aplikasi absensi pegawai untuk perusahaan dengan banyak lokasi kerja. Pegawai absen dari ponsel dengan wajah dan lokasi. HR dan supervisor mengelola dari konsol web. Setiap absen menghasilkan **tanda terima verifikasi**: apa saja yang diperiksa, berapa skornya, dan kenapa absen diterima atau ditolak. Foto wajah tidak pernah disimpan, hanya templat numerik.

Ikuti `../AGENTS.md` untuk standar desain, bahasa, proses, dan aturan GitHub. Untuk Tessera, bagian 12 menetapkan **Dart (Flutter)** sebagai bahasa dominan, menggantikan tumpukan TypeScript di bagian 7.

Dokumen pendamping: `docs/RISET_PASAR.md`, `docs/RISET_TEKNIS.md`, `docs/FONDASI.md`, `docs/ERD.md`, `docs/VALIDASI.md`, `docs/brand/`.

---

## 1. Sasaran (diperbarui 25 Des 2026)

- **Pembeli:** perusahaan menengah dan besar dengan kantor, gudang, dan cabang (HR, operasional, keamanan). Register **formal korporat**: tenang, presisi, tepercaya. Tanpa doodle dan tanpa bayangan keras.
- **Organisasi contoh:** PT Arunika Logistik Nusantara (karangan), 64 pegawai di 5 divisi, 4 lokasi: Kantor Pusat Kuningan (Jakarta), Gudang Cikarang, Cabang Surabaya, dan Cabang Makassar (WITA, untuk menunjukkan zona waktu).
- **Bukti kualitas:** konsol web dan aplikasi ponsel dari **satu basis kode Flutter**, mesin verifikasi yang sama di keduanya, dan model computer vision yang jalan di perangkat.

## 2. Fitur unggulan yang dipamerkan

1. **Tanda terima verifikasi.** Lokasi dan jarak, akurasi GPS, lokasi palsu, liveness aktif, liveness pasif, kecocokan wajah (skor dan ambang), perangkat, keyakinan akhir. Setiap baris lulus atau gagal dengan satu kalimat penjelasan. Percobaan yang ditolak juga punya tanda terima.
2. **Demo tolak foto.** Kamera diarahkan ke foto atau layar ponsel, lalu absen ditolak beserta alasannya. Bisa dicoba di browser, tanpa ada yang dikirim ke server.
3. **Peta lokasi kerja.** Admin menggambar area (lingkaran atau poligon) per lokasi, melihat titik absen yang diterima dan ditolak, lalu membuka tanda terimanya.
4. **Ambang dengan pratinjau dampak.** Mengubah ambang kecocokan langsung memperlihatkan berapa percobaan minggu lalu yang akan berubah keputusannya, sebelum disimpan dan dicatat di audit.
5. **Privasi sebagai nilai jual.** Hanya templat numerik, persetujuan eksplisit sesuai UU PDP, dan pegawai bisa menghapus data biometriknya sendiri.

Pendukung (harus ada, boleh lebih sederhana): jadwal dan shift, koreksi absen, izin dan cuti, rekap bulanan dan ekspor CSV, mode kiosk tablet, antrean luring di ponsel, jejak audit, halaman Panduan.

Sengaja **tidak** dibuat: pelacakan lokasi sepanjang hari, payroll, pencarian wajah 1:N. Ditulis terang di landing, Panduan, dan README.

## 3. Permukaan dan demo

| Permukaan | Isi | Teknologi |
|---|---|---|
| Landing (`/`) | Cerita produk sesuai urutan bagian 3 standar, demo tanda terima kecil | HTML, CSS, dan JavaScript statis (ringan untuk SEO); semua demo memakai build Flutter |
| Konsol web (`/console`) | Hari ini, Pegawai, Jadwal, Peta lokasi, Koreksi dan izin, Laporan, Pengaturan verifikasi, Audit, Panduan | Flutter web |
| Aplikasi pegawai (Android, iOS, dan `/m` di browser) | Beranda, Absen (kamera), Tanda terima, Riwayat, Koreksi, Izin, Data biometrik saya | Flutter |
| Kiosk (`/kiosk`) | Absen wajah bergantian di tablet pintu masuk | Flutter |
| Demo (`/demo`) | Pintu masuk tunggal: di desktop membuka konsol beserta ponsel pegawai berdampingan; di ponsel langsung membuka aplikasi pegawai | Deteksi lebar layar dan perangkat, lalu alihkan |

Data demo berjalan di browser lewat SQLite (WebAssembly) dengan seed tetap, memakai skema Drift yang sama dengan aplikasi ponsel. Server Dart bersifat opsional, hanya untuk demo lintas perangkat sungguhan.

## 4. Teknologi (dicek 25 Des 2026)

Versi dicek langsung di pub.dev, npm, dan kanal rilis Flutter pada 25 Des 2026.

**Sudah dipakai:** Dart, Flutter, pub workspaces, go_router, flutter_map + latlong2, lucide_icons_flutter, dan `material_ui` 1.14 (sejak Flutter 3.47 Material dipisah dari SDK). State memakai `AttendanceStore` sendiri di `packages/data` lewat `InheritedNotifier`, grafik digambar dengan `CustomPainter`, dan huruf dibundel di `assets/fonts`. Karena itu Riverpod, freezed, fl_chart, dan google_fonts belum diperlukan; tambahkan hanya bila ada kebutuhan nyata. **Baris lain di tabel masih rencana.**

| Bagian | Teknologi | Versi | Kenapa |
|---|---|---|---|
| Bahasa | Dart | 3.14.4 | Satu bahasa untuk domain, aplikasi, dan server |
| Kerangka UI | Flutter stable | 3.50.4 | Satu basis kode untuk web, Android, iOS, dan kiosk |
| Monorepo | Pub workspaces (bawaan Dart) | - | Paket `core`, `data`, `vision`, `ui` dipakai semua aplikasi |
| Rute | go_router | 18.2.1 | URL web yang bisa dibagikan (`/console/map`), deep link ponsel |
| State | flutter_riverpod | 3.5.0 | State yang bisa diuji tanpa widget |
| Model data | freezed, json_serializable | 4.0.3, 6.15.2 | Tipe tak berubah untuk percobaan dan pemeriksaan |
| Basis data lokal | drift + sqlite3 (WASM di web) | 2.36.0, 3.9.4 | Skema yang sama di browser dan ponsel; seed tetap |
| Server (opsional) | shelf + shelf_router, postgres | 1.4.3, 1.1.5, 3.8.0 | API kecil dan Postgres dengan RLS sesuai ERD |
| Kamera | camera (+ camera_web) | 0.12.2, 0.3.6 | Bingkai kamera di ponsel dan browser |
| Deteksi wajah dan landmark (ponsel) | google_mlkit_face_detection | 1.0.3 | Probabilitas mata terbuka dan sudut kepala untuk liveness aktif |
| Deteksi wajah dan landmark (web) | MediaPipe Tasks Vision (interop JS) | 1.5.0 | Blendshape kedip dan pose kepala di browser |
| Inferensi model (ponsel) | flutter_litert | 4.5.0 | Menjalankan model TFLite di perangkat |
| Detektor wajah | YuNet (OpenCV Zoo) | 2023mar | Lisensi MIT, kecil, dipakai sama di web dan ponsel |
| Templat wajah | SFace (OpenCV Zoo), vektor 128 dimensi | 2021dec | Lisensi Apache 2.0. MobileFaceNet ditolak karena lisensi bobotnya tidak jelas |
| Liveness pasif | MiniFASNet (Silent-Face-Anti-Spoofing) | v2 | Lisensi Apache 2.0, sekitar 600 KB |
| Lokasi | geolocator | 14.2.0 | Akurasi GPS dan tanda lokasi palsu di Android |
| Peta | flutter_map + latlong2, tile OpenStreetMap | 8.4.0, 0.10.1 | Gratis, tanpa kunci API |
| Grafik | fl_chart | 1.3.2 | Rekap kehadiran dan distribusi skor |
| Ikon | lucide_icons_flutter | 4.0.5 | Set yang sama dengan proyek SCRIPTA lain |
| Huruf | google_fonts (dihosting sendiri di build) | 9.0.0 | Huruf lokal di aset, tanpa panggilan ke Google saat jalan |
| Keamanan perangkat | freerasp | 9.2.1 | Root, emulator, dan hook terdeteksi; hasilnya masuk tanda terima |
| Uji | package:test, flutter_test, integration_test | - | Mesin keputusan diuji lengkap, alur utama diuji di emulator |

Status 25 Des 2026: demo web jalan di `/demo`, `/m`, dan `/console` dengan kamera simulasi atau kamera browser (skor wajah tetap simulasi) dan data dari seed di memori. Landing statis ada di `site/` dan tampil di `/`. Berikutnya: model wajah di perangkat, Drift, kiosk, lalu build Android.

## 5. Fitur kompleks yang dipamerkan

1. **Mesin keputusan verifikasi** (paket `core`, Dart murni): rangkaian pemeriksaan berurutan, ambang per organisasi dan per divisi, zona abu-abu yang menjadi "Perlu tinjau", dan keyakinan akhir. Diuji dengan uji tabel dan uji properti.
2. **Pipeline computer vision di perangkat:** deteksi, perataan wajah lewat lima titik landmark, embedding SFace, kemiripan kosinus, dan anti-spoof MiniFASNet. Model yang sama di web dan ponsel, jadi skor bisa dibandingkan.
3. **Liveness aktif dengan tantangan acak** (kedip, tengok kiri atau kanan, senyum) dan batas waktu, supaya rekaman video tidak bisa dipakai ulang.
4. **Geofence lingkaran dan poligon** dengan jarak ke tepi, penolakan akurasi GPS buruk, dan deteksi lokasi palsu.
5. **Pratinjau dampak ambang:** memutar ulang skor percobaan tersimpan terhadap ambang baru.
6. **Antrean luring:** absen tersimpan di perangkat lalu disinkronkan tanpa duplikat (kunci idempoten).
7. **Satu skema untuk tiga runtime:** Drift di browser (WASM) dan ponsel, Postgres dengan RLS di server.

## 6. Aturan bisnis

| Aturan | Keterangan |
|---|---|
| Identitas | Setiap pegawai mendaftarkan wajahnya sendiri. Pencocokan 1:1 ke templat pemilik akun |
| Cara absen | Tombol (keyakinan Rendah) atau Wajah + liveness (Tinggi); keduanya wajib di dalam area |
| Akurasi GPS | Ditolak bila akurasi lebih buruk dari batas lokasi (bawaan 50 m) |
| Anti kecurangan | Tantangan acak, liveness pasif, tanda lokasi palsu, integritas perangkat |
| Koreksi | Diajukan pegawai, disetujui supervisor atau HR, tercatat di audit |
| Jadwal | Shift, toleransi terlambat, status Hadir, Terlambat, Izin, Alfa, Libur |
| Metode wajib | HR bisa mewajibkan wajah per divisi (misalnya Gudang) |

Verifikasi suara dari rencana lama **ditunda**: akurasinya di browser belum bisa dipertanggungjawabkan. Bila dikerjakan nanti, statusnya eksperimen di balik bendera fitur. Gemini Vision sebagai pemeriksaan kedua juga ditunda dan tetap mati secara bawaan.

## 7. Struktur repo

```
Tessera/
  AGENTS.md  README.md  pubspec.yaml (workspace)
  docs/        RISET_PASAR, RISET_TEKNIS, ERD, FONDASI, VALIDASI, brand/, showcase/
  packages/
    core/      domain murni: tipe, kebijakan, mesin keputusan, geofence, jadwal + uji
    data/      skema Drift, seed tetap, repository
    vision/    antarmuka pipeline wajah, implementasi ponsel dan web, model
    ui/        token, tema, komponen bersama
  apps/
    tessera/   aplikasi Flutter: konsol, aplikasi pegawai, kiosk, demo (web + Android + iOS)
    server/    API shelf opsional + migrasi Postgres
  site/        landing statis
```

## 8. Batasan yang ditulis jujur

- Web tidak bisa mendeteksi lokasi palsu secara andal; jalur produksi memakai aplikasi native dengan Play Integrity dan App Attest.
- Angka akurasi tidak diklaim kecuali diukur sendiri dengan data tim. Demo hanya memakai wajah tim sendiri (dengan persetujuan) atau wajah sintetis.
- Model SFace dan MiniFASNet berasal dari proyek sumber terbuka dan tidak dilatih ulang untuk wajah Indonesia. Ini disebut di halaman Metode dan README.

## 9. Riwayat keputusan

- 15 Des 2026: rencana awal PWA React dengan face-api.
- 20 Des 2026: web dan mobile (Next.js + Expo); face-api ditolak karena diarsipkan.
- 22 Des 2026: Tessera menjadi pin Dart (Flutter). Computer vision di perangkat sebagai penentu.
- 25 Des 2026: sasaran perusahaan (register formal korporat), satu basis kode Flutter, model YuNet, SFace, dan MiniFASNet dipilih karena lisensinya jelas; suara dan Gemini ditunda.
