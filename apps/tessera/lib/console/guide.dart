import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tiles.dart';
import '../widgets.dart';

class GuideBody extends StatelessWidget {
  const GuideBody({super.key});

  static const _who = [
    (
      'Pegawai',
      'Ponsel',
      'Absen dengan wajah, melihat tanda terima, mengajukan koreksi, menghapus data wajahnya sendiri.',
    ),
    (
      'Supervisor dan HR',
      'Konsol web',
      'Memantau pagi ini, memutuskan koreksi, mengatur area kerja dan ambang, mengunduh rekap.',
    ),
  ];
  static const _day = [
    ('07.56', 'Dewi tiba di Gudang Cikarang dan menekan Absen masuk di ponselnya.'),
    (
      '07.57',
      'Tessera memeriksa lokasi, perangkat, dua gerakan acak, keaslian wajah, lalu kecocokannya.',
    ),
    ('07.57', 'Tanda terima muncul di ponsel Dewi. Ubinnya di konsol Maya ikut terisi.'),
    (
      '08.20',
      'Seorang rekan ditolak karena berada di luar pagar. Ia mengajukan koreksi dari tanda terimanya.',
    ),
    (
      '09.00',
      'Maya membaca alasannya, membuka hasil pemeriksaan, lalu menyetujui. Keputusan masuk ke jejak audit.',
    ),
  ];
  static const _missing = [
    'Penilaian wajah dari kamera. Kameramu bisa dinyalakan di layar absen, tetapi skor wajahnya masih simulasi.',
    'Penyimpanan. Data kembali seperti semula saat halaman dimuat ulang.',
    'Absen pulang. Jam demo berjalan di pagi hari, jadi alur yang dipamerkan adalah absen masuk.',
    'Pengajuan izin dan cuti, penyusunan jadwal, dan mode kiosk tablet.',
    'Deteksi lokasi palsu di browser. Itu hanya bisa diandalkan di aplikasi ponsel.',
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SplitView(
        main: Panel(
          title: 'Untuk apa Tessera',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Text(
                  'Tessera mencatat kehadiran dan menjelaskan setiap keputusannya. Satu absen melewati tujuh pemeriksaan. '
                  'Hasilnya disusun menjadi tanda terima yang bisa dibaca pegawai dan HR, termasuk ketika absennya ditolak.',
                  style: T.body.copyWith(fontSize: 16),
                ),
              ),
              const SizedBox(height: 20),
              for (final (who, where, what) in _who)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 150, child: TwoLine(who, where)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(what, style: T.body)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        side: Panel(
          title: 'Belum ada di demo',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final m in _missing)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(m, style: T.body),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 20),
      SplitView(
        main: Panel(
          title: 'Satu pagi',
          child: Column(
            children: [
              for (final (at, what) in _day)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 70, child: Text(at, style: T.mono.copyWith(fontSize: 14))),
                      Expanded(child: Text(what, style: T.body)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        side: const Panel(
          title: 'Sengaja tidak dibuat',
          child: Text(
            'Tidak ada pelacakan lokasi sepanjang hari, pencarian wajah ke seluruh pegawai, dan penggajian. '
            'Dua yang pertama bertentangan dengan janji privasi Tessera; penggajian lebih baik ditangani sistem yang sudah dipakai perusahaan.',
            style: T.body,
          ),
        ),
      ),
      const SizedBox(height: 28),
      const ScriptaFooter(),
    ],
  );
}

class ScriptaFooter extends StatelessWidget {
  const ScriptaFooter({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: CustomPaint(
      painter: const TileBandPainter(steps: false),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            Image.asset('assets/scripta.png', height: 64, semanticLabel: 'SCRIPTA'),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dibangun oleh SCRIPTA Team', style: T.title.copyWith(color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(
                    'scripta.web.id. Nama perusahaan dan orang di layar adalah karangan.',
                    style: T.body.copyWith(color: C.onInkMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
