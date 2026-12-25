# Tessera: riset pasar dan perbandingan fitur

Dicari 15 dan 20 Des 2026 lewat pencarian web. Melengkapi `VALIDASI.md` (yang juga memuat Odoo, Attendify Vision, AttendFy, dan angka akurasi dari studi lain; jangan klaim angka itu sebagai milik Tessera). Pengikatan perangkat (Attendify) ditiru lewat tabel `devices` di ERD.

**Batasan jujur:** sebagian besar sumber adalah blog vendor dan halaman perbandingan milik pesaing, jadi bias. Gadjian dan LinovHR tidak punya rincian fitur biometrik di hasil pencarian. Belum ada aplikasi yang dicoba langsung.

## Ringkasan untuk portofolio

**Kalimat kartu portofolio:** Tessera adalah absensi wajah dengan liveness dan geofence yang menjelaskan setiap keputusannya lewat tanda terima verifikasi, tanpa menyimpan foto wajah.

### Masalah yang dihadapi
1. **Titip absen.** Survei OnTheClock di AS menemukan 25% pekerja per jam pernah melakukan *buddy punching* dalam 12 bulan terakhir ([Stacker](https://stacker.com/stories/business-economy/time-theft-report-what-800-plus-hourly-workers-admit-about-life-clock)). Di Indonesia ada kasus absen palsu yang diumumkan pemerintah daerah: Lebong, 1.233 ASN terdeteksi vendor memakai GPS palsu ([Kompas, Juni 2025](https://regional.kompas.com/read/2025/06/03/094820578/absensi-pakai-fake-gps-ribuan-asn-lebong-disanksi-tak-terima-tpp-3-bulan)); Kabupaten Cirebon, sekitar 1.320 terindikasi ([Metro TV News, Juni 2026](https://www.metrotvnews.com/read/NnjCWqYJ-1-320-asn-kabupaten-cirebon-diduga-pakai-fake-gps-untuk-absen)); Brebes, sekitar 3.000 diduga memakai aplikasi tidak resmi ([Republika, Mei 2026](https://news.republika.co.id/berita/teknm9416/pemkab-brebes-usut-presensi-fiktif-3-000-asn)). Dicek 25 Des 2026; semuanya angka saat diumumkan, bukan hasil akhir. Tidak ditemukan survei serupa untuk Indonesia; topik ini dibahas luas oleh vendor HR lokal ([Talenta](https://www.talenta.co/blog/buddy-punching/)).
2. **Absen ditolak tanpa penjelasan.** Pegawai hanya melihat "gagal", tidak tahu apakah karena lokasi, cahaya, atau wajah, lalu dianggap terlambat.
3. **Foto selfie dikalahkan foto lain.** Absen selfie tanpa liveness bisa ditipu dengan foto atau layar ponsel.
4. **Data biometrik berisiko.** UU PDP menggolongkan data biometrik sebagai data pribadi spesifik yang butuh persetujuan eksplisit ([UU 27/2022 di JDIH Kemenkeu](https://jdih.kemenkeu.go.id/download/46c17b53-4a45-411c-9b76-c6799e5769fc/UU_Nomor_27_Tahun_2022%20Perlindungan%20Data%20Pribadi.pdf), [SIP Law Firm](https://siplawfirm.id/id/publikasi/perlindungan-data-biometrik)). Banyak aplikasi menyimpan foto selfie.

Catatan jujur: angka 25% dari AS, jangan ditulis seolah data Indonesia.

### Solusi kami
| Masalah | Solusi Tessera |
|---|---|
| Titip absen | Pencocokan wajah 1:1 ke pemilik akun + **liveness aktif** (tantangan acak) + geofence |
| Ditolak tanpa alasan | **Tanda terima verifikasi**: tiap pemeriksaan, skor, ambang, dan saran langkah berikutnya |
| Ditipu foto | **Liveness pasif** anti-spoof yang menolak foto dan layar, dengan alasannya |
| Risiko data biometrik | **Hanya templat numerik**, diproses di perangkat, persetujuan eksplisit, pegawai bisa menghapus datanya |

### Teknologi yang digunakan
Diperbarui 25 Des 2026 (detail di `RISET_TEKNIS.md`):
- **Aplikasi:** Flutter 3.50 dan Dart 3.14, satu basis kode untuk konsol web, aplikasi pegawai, dan kiosk.
- **Computer vision di perangkat:** YuNet (deteksi), SFace (templat 128 dimensi), MiniFASNet (anti-spoof), ML Kit dan MediaPipe untuk liveness aktif.
- **Lokasi:** geolocator, haversine dan poligon di paket domain, flutter_map dengan tile OpenStreetMap.
- **Data:** Drift di browser (WASM) dan ponsel; Postgres dengan RLS di server opsional. Percobaan dan pemeriksaan tambah-saja.
- **Suara:** ditunda sampai akurasinya bisa dipertanggungjawabkan.

## 1. Pembanding

| Produk | Pasar | Yang terverifikasi | Sumber |
|---|---|---|---|
| Mekari Talenta | Indonesia | GPS, geofencing, face recognition, **liveness**, mode luring dengan sinkron, live tracking, tablet sebagai titik absen bersama, terhubung payroll | [Talenta absensi mobile](https://www.talenta.co/solusi/absensi-mobile/), [Talenta blog](https://www.talenta.co/blog/7-aplikasi-absensi-online-gps-terbaik) |
| Hadirr | Indonesia | Liveness detection, geolocation dan geofencing, izin dan cuti, rekap otomatis | [HashMicro](https://www.hashmicro.com/id/blog/absensi-karyawan) |
| Jibble | Global | Pencocokan wajah ke profil saat absen (memblokir bila tidak cocok), GPS, kiosk, mode luring | [Jibble vs Connecteam](https://www.jibble.io/connecteam-alternative), [Jibble Indonesia](https://www.jibble.io/id/aplikasi-absensi-indonesia) |
| Connecteam | Global | Foto saat absen untuk ditinjau manajer (bukan pengenalan wajah), kiosk PIN, geofence (10 lokasi di paket gratis), jadwal shift | [Connecteam vs Jibble](https://connecteam.com/connecteam-vs-jibble/), [Rework](https://resources.rework.com/tools/time-attendance/connecteam-vs-quickbooks-time-vs-jibble) |
| Gadjian, LinovHR | Indonesia | Kehadiran sebagai bagian HR dan payroll; rincian biometrik tidak ditemukan | [HashMicro](https://www.hashmicro.com/id/blog/software-attendance-management) |

## 2. Matriks fitur

| Fitur | Tessera | Talenta | Jibble | Connecteam | Keputusan |
|---|---|---|---|---|---|
| Geofence | Poligon + radius, akurasi GPS diperiksa | Ya | Ya (lebih ketat di berbayar) | Ya | Setara; **pembeda di tampilan peta percobaan ditolak** |
| Pencocokan wajah | Di perangkat, ambang bisa diatur | Ya (selfie vs foto profil) | Ya | Tidak (hanya foto) | Setara |
| Liveness | Aktif (tantangan acak) + pasif (anti-spoof) | Ya | Tidak jelas | Tidak | Setara |
| **Tanda terima verifikasi yang bisa dibaca** | **Ya**: tiap pemeriksaan, skor, ambang | Tidak ditemukan | Tidak ditemukan | Tidak | **Pembeda utama** |
| **Foto wajah tidak disimpan** | **Hanya templat** | Selfie dicocokkan ke foto profil (foto disimpan) | Profil wajah tersimpan | Foto disimpan | **Pembeda**: privasi |
| Hapus data biometrik oleh pegawai | **Ya** | Tidak ditemukan | Tidak ditemukan | - | **Pembeda** |
| Verifikasi suara | Ditunda (eksperimen) | Tidak | Tidak | Tidak | Pembeda, tapi jujur soal akurasi |
| Kiosk bersama (tablet) | Ya (web) | Ya (Talenta Portal) | Ya | Ya (PIN) | **Tiru** |
| Mode luring | Antre lalu sinkron (mobile) | Ya | Ya | ? | **Tiru** |
| Shift, koreksi, izin | Ya | Ya | Tidak ada jadwal shift | Ya | Setara |
| Payroll | Tidak | Ya | Tidak | Tidak | Tidak dibuat |
| Live tracking sepanjang hari | Tidak | Ya | ? | ? | **Sengaja tidak**: bertentangan dengan posisi privasi |

## 3. Kesimpulan untuk desain

1. Pengenalan wajah dan geofence sudah **standar pasar**, bukan pembeda. Yang membuat Tessera berbeda adalah **transparansi** (tanda terima) dan **privasi** (templat saja, bisa dihapus).
2. **Kiosk tablet** dan **antre luring** ditiru karena keduanya ada di pembanding utama.
3. **Tidak ada live tracking**. Tulis ini di landing sebagai keputusan desain.
4. Verifikasi suara dipamerkan sebagai eksperimen yang jujur: tampilkan skor dan batasannya.

## 4. Yang belum dicek

Mencoba Talenta dan Hadirr langsung (alur liveness, pesan galat); regulasi pelindungan data pribadi untuk data biometrik di Indonesia (UU PDP) untuk teks persetujuan.
