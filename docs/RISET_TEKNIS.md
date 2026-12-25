# Tessera: riset teknis (25 Des 2026)

Melengkapi `RISET_PASAR.md`. Semua versi dicek di pub.dev, npm, dan kanal rilis Flutter pada 25 Des 2026; tabel lengkapnya ada di `../AGENTS.md` bagian 4.

## 1. Satu basis kode Flutter

| Pilihan | Untung | Rugi | Keputusan |
|---|---|---|---|
| Flutter untuk web, ponsel, dan kiosk | Satu bahasa (Dart), komponen dan mesin keputusan dipakai bersama, sesuai pin GitHub | Build web lebih berat untuk halaman publik | **Dipilih** untuk semua aplikasi |
| Landing di Flutter web | Semuanya Dart | Muat awal berat, buruk untuk SEO dan pratinjau tautan | Ditolak |
| Landing HTML statis | Cepat, SEO baik | Sedikit kode di luar Dart | **Dipilih**; demo tetap Flutter |

Pintu demo: `/demo` memeriksa lebar layar dan perangkat. Di ponsel langsung membuka aplikasi pegawai (`/m`). Di desktop membuka konsol dengan bingkai ponsel pegawai di sampingnya, sehingga absen di ponsel muncul di konsol saat itu juga (dua tampilan di satu halaman yang berbagi basis data lokal).

## 2. Model computer vision

Syarat: open source, lisensi bobot jelas untuk dipakai dan dipamerkan, jalan di perangkat, dan model yang sama di web dan ponsel supaya skornya sebanding.

| Fungsi | Kandidat | Lisensi | Keputusan |
|---|---|---|---|
| Deteksi wajah | YuNet (OpenCV Zoo) | MIT ([HF opencv/face_detection_yunet](https://huggingface.co/opencv/face_detection_yunet)) | **Dipilih** |
| Templat wajah | SFace (OpenCV Zoo), 128 dimensi | Apache 2.0 menurut README direktori modelnya ([ringkasan](https://mixpeek.com/models/yunet-sface)); periksa langsung berkas LICENSE sebelum dirilis | **Dipilih** |
| Templat wajah | MobileFaceNet | Bobot tidak punya lisensi yang jelas; dilatih dengan MS-Celeb-1M ([arXiv 1804.07573](https://arxiv.org/abs/1804.07573), [Qualcomm AI Hub](https://huggingface.co/qualcomm/MobileFaceNet)) | Ditolak |
| Templat wajah | Model InsightFace (ArcFace, buffalo) | Bobot hanya untuk riset non-komersial | Ditolak |
| Liveness pasif | MiniFASNet dari Silent-Face-Anti-Spoofing | Apache 2.0 ([face-antispoof-onnx](https://github.com/suriAI/face-antispoof-onnx), [uniface-weights](https://huggingface.co/yakhyo/uniface-weights)) | **Dipilih** |
| Landmark dan kedip (ponsel) | Google ML Kit Face Detection | Gratis, di perangkat, bukan open source | **Dipilih** untuk liveness aktif saja |
| Landmark dan kedip (web) | MediaPipe Face Landmarker | Apache 2.0 | **Dipilih** |

Catatan: lisensi kode yang longgar belum tentu berlaku untuk bobot model, karena data latihnya bisa punya batasan sendiri. Sumber data latih SFace tidak disebut di direktorinya. Ini ditulis di halaman Metode.

### Pipeline

```
bingkai kamera
  -> YuNet: kotak wajah + 5 landmark
  -> cek kualitas: ukuran wajah, terang, buram, sudut kepala
  -> liveness aktif: tantangan acak dari landmark (ML Kit / MediaPipe), batas 6 detik
  -> perataan wajah 112x112 dari 5 landmark
  -> MiniFASNet: skor asli vs palsu (foto, layar)
  -> SFace: embedding 128 dimensi
  -> kemiripan kosinus dengan templat pemilik akun
  -> mesin keputusan (paket core) -> tanda terima
```

Bingkai hanya ada di memori. Yang disimpan hanya skor, ambang, dan durasi tiap pemeriksaan.

Target yang diukur di tahap spike: total unduhan model web di bawah 10 MB, inferensi di ponsel kelas menengah di bawah 300 ms per bingkai.

## 3. Lokasi

- Jarak memakai haversine; area poligon memakai uji titik dalam poligon (ray casting) dan jarak ke tepi terdekat untuk pesan "Kamu 140 m di luar area".
- Akurasi GPS diambil dari `geolocator`; Android memberi tanda `isMocked`.
- Di web tidak ada deteksi lokasi palsu yang andal. Demo punya simulator lokasi dan menandai sumber lokasinya di tanda terima.

## 4. Data

- Drift dengan sqlite3 WASM di browser dan sqlite native di ponsel, skema yang sama dengan `docs/ERD.md`.
- Seed tetap (generator berbiji) untuk 64 pegawai, 4 lokasi, 30 hari riwayat, dan percobaan ditolak yang beragam.
- Server opsional: shelf + Postgres, RLS per `org_id`, kunci idempoten pada sinkron antrean luring.

## 5. Pembanding korporat yang dicek ulang

Mekari Talenta: pencocokan selfie dengan foto profil, liveness, geofence, mode luring dengan sinkron, tablet Talenta Portal sebagai titik absen bersama, dan integrasi mesin sidik jari ([Talenta absensi mobile](https://www.talenta.co/solusi/absensi-mobile/), [face recognition Talenta](https://www.talenta.co/blog/mengenal-fitur-face-recognition-untuk-absensi-karyawan)). GreatDay HR disebut punya verifikasi wajah, liveness, dan lokasi di daftar pihak ketiga ([HashMicro](https://www.hashmicro.com/id/blog/absensi-karyawan)); halaman resminya belum dicek. Kesimpulan di `RISET_PASAR.md` tetap: wajah, liveness, dan geofence adalah syarat masuk, sedangkan pembeda Tessera adalah tanda terima yang transparan dan privasi templat.
