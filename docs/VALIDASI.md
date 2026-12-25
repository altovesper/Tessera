# Validasi Tessera terhadap produk sejenis

Dicari pada 15 Des 2026 lewat pencarian web. **Batasan jujur:** hampir semua keterangan fitur berasal dari halaman pemasaran vendor dan tidak diverifikasi pihak independen. Hubstaff, Deputy, dan Fingerspot tidak muncul di hasil, jadi tidak ikut dibandingkan.

## Yang ditemukan

| Pembanding | Yang dinyatakan vendor | Sumber |
|---|---|---|
| Mekari Talenta | Selfie dicocokkan dengan foto profil; validasi liveness; titik kerja dan radius, bisa banyak lokasi; absen offline lalu sinkron; tablet sebagai titik absen bersama; data masuk ke penggajian | [Talenta](https://www.talenta.co/blog/mengenal-fitur-face-recognition-untuk-absensi-karyawan), [Absensi mobile](https://www.talenta.co/solusi/absensi-mobile/) |
| Modul Odoo (TechUltra) | Pengenalan wajah dengan liveness, banyak geofence, radius diatur admin | [Odoo Apps](https://apps.odoo.com/apps/modules/19.0/hr_attendance_face_detection) |
| Attendify Vision (iOS) | Wajah + liveness, geofence GPS, absen offline lalu sinkron, pengikatan perangkat | [App Store](https://apps.apple.com/ca/app/attendify-vision/id6751245940) |
| AttendFy | Geolokasi dan liveness pasif (klaim vendor) | [App Store](https://apps.apple.com/ng/app/attendfy/id6459355496) |

Konteks teknis: studi absensi berbasis FaceNet dengan GPS melaporkan deteksi serangan presentasi 98,5 persen, FAR 0,12 persen, FRR 0,88 persen ([IJRASET](https://www.ijraset.com/best-journal/facenetbased-biometric-attendance-with-gps-geofencing-and-aes256-encryption-implementation-and-performance-evaluation)). Liveness aktif dengan aksi acak disebut efektif menahan sebagian besar upaya pemalsuan ([Regula](https://regulaforensics.com/blog/face-recognition-attendance-system/)). Cahaya buruk adalah keterbatasan umum ([UiTM](https://ir.uitm.edu.my/121317/1/121317.pdf)).

## Perbandingan fitur

| Fitur | Tessera | Pembanding |
|---|---|---|
| Wajah + liveness + geofence | Ada | **Sudah standar** di semua pembanding |
| Absen tombol dengan validasi area | Ada | Umum |
| Liveness aktif acak (kedip, tengok, senyum) | Ada | Talenta menyebut liveness, jenisnya tidak dirinci |
| **Tanda terima verifikasi** (kecocokan, liveness, akurasi GPS, jarak, perangkat) | Ada | Tidak ditemukan |
| Hanya templat yang disimpan, di perangkat | Ada | Penanganan data tidak ditemukan |
| Pengenalan suara | Direncanakan | Tidak ditemukan |
| Absen offline lalu sinkron | Belum | Ada (Talenta, Attendify) |
| Pengikatan perangkat | Belum | Ada (Attendify) |
| Mode kiosk / tablet bersama | Belum | Ada (Talenta) |
| Penggajian dan integrasi HR | Tidak | Ada (Talenta) |

## Kesimpulan

- **Wajah + liveness + geofence bukan pembeda.** Itu syarat masuk. Memamerkannya sebagai keunggulan akan terbaca biasa saja oleh orang yang paham.
- **Pembeda yang layak ditonjolkan:** (1) tanda terima verifikasi yang transparan, (2) pendekatan privasi di perangkat tanpa menyimpan foto, (3) demo tolak foto yang jelas, (4) suara sebagai faktor tambahan. Untuk empat hal ini tidak ada bukti di pembanding, tetapi absennya di pencarian belum membuktikan pembanding tidak punya.
- **Celah yang perlu diakui:** offline sync, pengikatan perangkat, dan mode kiosk ada di pembanding. Dua di antaranya (pengikatan perangkat dan antrean offline) realistis dibuat di mock dan akan menaikkan kesan "industri".
- **Jangan klaim akurasi.** Angka FAR/FRR di atas milik studi lain. Jika mau menyebut angka, ukur sendiri dengan data tim.

## Yang belum dicek

Hubstaff, Deputy, Fingerspot, dan privasi data biometrik pembanding. Perlu juga membaca ketentuan penyimpanan data biometrik menurut UU PDP sebelum membuat klaim privasi di publik.
