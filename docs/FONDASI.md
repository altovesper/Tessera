# Tessera: fondasi produk

## 1. Posisi

**Yang kami tawarkan:** "Absen yang bisa menjelaskan dirinya." Setiap absen menghasilkan tanda terima: apa yang diperiksa, skornya, dan kenapa diterima atau ditolak. Wajah tidak pernah disimpan sebagai foto.

**Yang bisa dilakukan:**
1. Absen wajah dengan liveness di dalam area kantor, menolak foto dan layar ponsel.
2. Tanda terima verifikasi untuk pegawai dan admin, termasuk percobaan yang ditolak.
3. Admin menggambar area di peta, mengatur ambang, dan meninjau koreksi.

## 2. Persona

| Persona | Konteks | Tujuan | Ketakutan |
|---|---|---|---|
| **Dewi Larasati, 27, staf administrasi gudang** | Android kelas menengah, tiba 07.58 di Gudang Cikarang, sinyal GPS di bawah atap baja lemah | Absen dalam 5 detik | Ditolak tanpa alasan lalu dianggap terlambat |
| **Hendra Wibisono, 41, supervisor operasional** | Ponsel di lantai gudang, laptop sore hari | Tahu siapa terlambat, setujui koreksi cepat | Pegawai titip absen |
| **Maya Kusumawardani, 34, HR business partner** | Laptop di Kantor Pusat Kuningan, rekap akhir bulan, ditanya auditor dan tim legal | Data bersih, pengaturan bisa dipertanggungjawabkan | Data biometrik bocor, keluhan privasi, temuan audit |

Organisasi contoh: PT Arunika Logistik Nusantara (karangan), 64 pegawai, 5 divisi (Operasional Gudang, Distribusi, Keuangan, HR dan Umum, Penjualan), 4 lokasi (Kantor Pusat Kuningan, Gudang Cikarang, Cabang Surabaya, Cabang Makassar WITA).

## 3. Peran per permukaan

| Peran | Mobile | Web aplikasi |
|---|---|---|
| Pegawai | **Utama**: absen, tanda terima, riwayat, koreksi, data biometrik saya | Riwayat saja |
| Supervisor | Persetujuan koreksi dan izin | **Utama**: tim hari ini |
| Admin | Tidak | **Utama**: peta geofence, ambang, laporan, audit |
| Kiosk (tablet bersama) | Tidak | **Mode kiosk**: absen wajah bergantian di pintu masuk |
| Pengunjung | Ya, lewat `/demo` di ponsel (langsung aplikasi pegawai) | Landing + `/demo`: konsol dan ponsel pegawai berdampingan |

## 4. Alur utama

**Pendaftaran wajah (mobile):** penjelasan data yang disimpan → persetujuan → panduan oval, umpan balik cahaya dan jarak secara langsung → tiga pose (depan, kiri, kanan) → "Templat tersimpan. Fotomu tidak disimpan." dengan tampilan visual vektor (bukan wajah).

**Absen wajah (mobile):** tombol besar "Absen masuk" → cek lokasi (cincin jarak ke kantor) → kamera dengan oval → tantangan acak ("Kedipkan mata", "Tengok ke kiri") → hasil dalam 1 detik → tanda terima.

**Tanda terima:** struk vertikal: waktu, lokasi dan jarak, akurasi GPS, liveness aktif, liveness pasif, kecocokan wajah (skor vs ambang), perangkat, keyakinan akhir. Setiap baris centang atau silang dengan penjelasan satu kalimat.

**Ditolak:** tanda terima tetap muncul, alasan di atas ("Kamu 140 m dari kantor. Batasnya 100 m."), aksi berikutnya ("Coba lagi" atau "Ajukan koreksi").

**Admin (web):** Hari ini (hadir, terlambat, belum absen, ditolak) → Peta (area, titik diterima hijau, ditolak merah) → klik titik membuka tanda terima → Pengaturan ambang dengan pratinjau dampak ("Dengan 0,62, 3 percobaan minggu lalu akan ditolak").

**Demo publik (web):** pengunjung memberi izin kamera, mencoba liveness di browser, lalu mengarahkan kamera ke foto di ponsel dan melihat penolakannya. Tidak ada yang dikirim ke server.

## 5. Peta layar

- **Mobile:** Beranda (status hari ini + tombol absen), Kamera, Tanda terima, Riwayat, Koreksi, Izin, Data biometrik saya, Pengaturan.
- **Web admin:** Hari ini, Pegawai, Jadwal dan shift, Peta lokasi, Koreksi dan izin, Laporan, Pengaturan verifikasi, Audit.
- **Web publik:** Landing, Demo tanda terima, Halaman privasi.

## 6. Bahasa

Sapaan **kamu** untuk pegawai, nada tenang, faktual, tanpa menyalahkan. Angka selalu dengan satuan dan pembanding ("140 m, batas 100 m").

| Antarmuka | Kode |
|---|---|
| Absen masuk / Absen pulang | `check_in` / `check_out` |
| Percobaan absen | `attendance_attempt` |
| Tanda terima verifikasi | `receipt` |
| Pemeriksaan | `verification_check` |
| Area absen | `site` + geofence |
| Uji keaktifan (liveness) | `liveness_active` / `liveness_passive` |
| Kecocokan wajah | `face_match` |
| Templat wajah | `face_template` |
| Ambang | `threshold` |
| Keyakinan: Rendah, Sedang, Tinggi, Sangat tinggi | `low`, `medium`, `high`, `very_high` |
| Koreksi absen | `correction_request` |
| Perlu tinjau | `needs_review` |

Status hari: Hadir, Terlambat, Izin, Alfa, Libur.

## 7. Base design

> Diganti tahap desain: token di bawah adalah arah lama (keluarga krem SCRIPTA). Sejak 25 Des 2026 sasaran Tessera adalah perusahaan, jadi arah visual baru yang formal korporat ditulis di `docs/brand/ARAH.md` dan menggantikan tabel ini setelah disetujui.

**Kepribadian:** presisi dan tenang, seperti alat ukur. Gaya SCRIPTA diredam; bayangan offset **hanya** di kartu tanda terima, supaya struk itu menjadi bintang.

| Token | Hex | Peran |
|---|---|---|
| `night` | `#0E1B3D` | Latar layar kamera, header, teks |
| `paper` | `#F2F2EC` | Latar terang (krem dingin) |
| `sheet` | `#FFFFFF` | Kartu |
| `lime` | `#C6F432` | Aksen utama di atas `night`: oval aktif, tombol absen |
| `signal` | `#2563EB` | Perlu tinjau, tautan |
| `pass` | `#1E9E5A` | Hadir, pemeriksaan lulus |
| `warn` | `#D99A00` | Terlambat |
| `fail` | `#D23B2F` | Ditolak |
| `muted` | `#5F6878` | Teks pendukung |

- **Huruf:** Instrument Sans (judul), Hanken Grotesk (isi), IBM Plex Mono (angka tanda terima, skor, koordinat).
- **Komponen khas:** layar kamera gelap dengan oval limau yang menebal saat wajah pas; cincin jarak ke kantor; struk tanda terima dengan tepi bergerigi dan bayangan offset; peta dengan titik diterima/ditolak.
- **Gerak:** oval "mengunci" dengan pegas saat liveness lulus; baris tanda terima muncul satu per satu (40 ms selang) untuk menunjukkan urutan pemeriksaan.
- **Mobile:** tab bawah Beranda, Riwayat, Saya. Tombol absen besar di tengah bawah.

## 8. Teknologi computer vision (riwayat 20 Des 2026; keputusan terbaru di `RISET_TEKNIS.md`)

Keputusan lama memakai `@vladmandic/face-api`. Hasil riset: paket itu **diarsipkan** (push terakhir Sep 2024) dan digantikan pustaka Human dari penulis yang sama. Arsitektur baru:

| Fungsi | Web | Mobile |
|---|---|---|
| Kamera | `getUserMedia` | react-native-vision-camera + frame processor |
| Deteksi wajah dan landmark | MediaPipe Face Landmarker (blendshape kedip, pose kepala) | Plugin VisionCamera berbasis ML Kit (probabilitas mata terbuka, sudut kepala) |
| Templat wajah (embedding) | MobileFaceNet ONNX lewat ONNX Runtime Web, atau Human | MobileFaceNet lewat ONNX Runtime React Native (pola dari panduan Margelo, Jul 2026) atau `vision-camera-face-detection` 3.x (VisionCamera 5) |
| Liveness aktif | Tantangan acak dari landmark | Sama |
| Liveness pasif (anti foto/layar) | Model anti-spoof ringan (kandidat: MiniFASNet ONNX) | Sama |
| Verifikasi suara | `wavlm-base-plus-sv` lewat Transformers.js (embedding + cosine) | Kandidat yang sama lewat ONNX Runtime RN, atau diturunkan ke pendukung |
| Isi frasa suara | Whisper kecil lewat Transformers.js, atau Web Speech API | Pengenal ucapan bawaan perangkat |
| Lokasi | Geolocation API + turf.js (titik dalam poligon) | expo-location (Android memberi tanda lokasi palsu) |
| Opsional "analisis kedua" | Model vision lewat API di belakang bendera fitur, mati secara bawaan | Sama |

Wajib diperiksa saat spike pertama: lisensi bobot model (sebagian bobot pengenalan wajah hanya untuk riset), ukuran unduhan model di web (target di bawah 10 MB total), dan waktu inferensi di ponsel kelas menengah (target di bawah 300 ms per bingkai).

Catatan jujur untuk README: web tidak bisa mendeteksi lokasi palsu secara andal; jalur produksi memakai aplikasi native dengan Play Integrity dan App Attest.

## 9. Keputusan terbuka

Diputuskan 25 Des 2026: organisasi contoh perusahaan logistik dengan 4 lokasi; suara ditunda. Masih terbuka: radius per lokasi dan pola shift gudang (2 atau 3 shift).
