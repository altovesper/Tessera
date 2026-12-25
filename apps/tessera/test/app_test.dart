import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tessera/console/shell.dart';
import 'package:tessera/main.dart';
import 'package:tessera/phone/scan.dart';
import 'package:tessera/phone/scenario.dart';
import 'package:tessera_data/tessera_data.dart';

/// Tests fall back to a block font unless the real ones are loaded.
Future<void> loadFonts() async {
  const families = {
    'Instrument Sans': 'InstrumentSans',
    'Hanken Grotesk': 'HankenGrotesk',
    'IBM Plex Mono': 'IBMPlexMono',
  };
  final files = Directory('assets/fonts').listSync().whereType<File>().toList();
  for (final MapEntry(key: family, value: prefix) in families.entries) {
    final loader = FontLoader(family);
    for (final f in files.where((f) => f.uri.pathSegments.last.startsWith(prefix))) {
      loader.addFont(f.readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(loadFonts);

  Future<AttendanceStore> open(WidgetTester tester, String path, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final store = AttendanceStore(elapsed: () => Duration.zero);
    await tester.pumpWidget(TesseraApp(store: store, initial: path));
    await tester.pump(const Duration(milliseconds: 400));
    return store;
  }

  Future<void> close(WidgetTester tester) => tester.pumpWidget(const SizedBox());

  // The clock and tiles never stop, so pumpAndSettle would not return.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> scan(WidgetTester tester, String button) async {
    await tester.tap(find.text(button));
    for (var i = 0; i < 90; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  // Overflow raises an exception in tests, so rendering is the assertion.
  for (final width in const [390.0, 768.0, 1024.0, 1440.0, 1920.0]) {
    for (final s in Section.values) {
      testWidgets('console ${s.name} fits at ${width.round()}', (tester) async {
        await open(tester, '/console/${s.name}', Size(width, 900));
        expect(find.byType(ConsoleShell), findsOneWidget);
        await close(tester);
      });
    }
  }

  testWidgets('a clean scan ends in an accepted receipt', (tester) async {
    final store = await open(tester, '/m', const Size(390, 844));
    await scan(tester, 'Absen masuk');
    expect(find.text('Absen diterima.'), findsOneWidget);
    expect(store.stateOf(store.employee(demoEmployeeCode)), TodayState.present);
    await tester.tap(find.text('Kembali ke beranda'));
    await settle(tester);
    expect(find.text('Lihat tanda terima'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a replayed video is rejected and can be corrected', (tester) async {
    final store = await open(tester, '/m', const Size(390, 844));
    await tester.ensureVisible(find.text('Ganti'));
    await tester.tap(find.text('Ganti'));
    await settle(tester);
    final option = find.text(Scenario.replay.title).last;
    await tester.ensureVisible(option);
    await tester.tap(option);
    await settle(tester);
    await scan(tester, 'Absen masuk');
    expect(find.textContaining('foto atau layar'), findsWidgets);
    final before = store.corrections.length;
    await tester.tap(find.text('Ajukan koreksi'));
    await settle(tester);
    await tester.tap(find.text('Kirim ke supervisor'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(store.corrections.length, before);
    await tester.enterText(find.byType(TextField), 'Kamera memantulkan lampu gudang.');
    await tester.tap(find.text('Kirim ke supervisor'));
    await settle(tester);
    expect(store.corrections.length, before + 1);
    await close(tester);
  });

  for (final (s, code) in const [
    (Scenario.stranger, 'face_mismatch'),
    (Scenario.outside, 'outside_geofence'),
    (Scenario.weakGps, 'gps_inaccurate'),
    (Scenario.replay, 'spoof_suspected'),
    (Scenario.unsure, 'face_review'),
    (Scenario.own, null),
  ]) {
    test('scenario ${s.name} gives $code', () {
      final store = AttendanceStore(elapsed: () => Duration.zero);
      final r = store.submit(demoEmployeeCode, s.input(store), device: 'Uji');
      expect(r.verdict.reasonCode, code);
    });
  }

  testWidgets('deleting the template asks first, then blocks face check-in', (tester) async {
    final store = await open(tester, '/m', const Size(390, 844));
    await tester.tap(find.text('Saya'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Hapus data wajah'));
    await settle(tester);
    await tester.tap(find.text('Hapus data wajah').last);
    await settle(tester);
    expect(store.enrolled(demoEmployeeCode), isFalse);
    await tester.tap(find.text('Beranda'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Daftarkan wajah dulu'), findsOneWidget);
    await close(tester);
  });

  testWidgets('the desktop demo shares one store between phone and console', (tester) async {
    await open(tester, '/demo', const Size(1440, 900));
    expect(find.text('Dewi Larasati'), findsNothing);
    await scan(tester, 'Absen masuk');
    expect(find.text('Dewi Larasati'), findsWidgets);
    await close(tester);
  });

  for (final width in const [1024.0, 1440.0]) {
    testWidgets('the account menu shows sign out switched off at ${width.round()}', (tester) async {
      await open(tester, '/console/today', Size(width, 900));
      await tester.tap(find.text('MK'));
      await settle(tester);
      final button = find.ancestor(of: find.text('Keluar'), matching: find.byType(MenuItemButton));
      expect(tester.widget<MenuItemButton>(button).onPressed, isNull);
      expect(find.text('Hendra Wibisono'), findsOneWidget);
      await close(tester);
    });
  }

  testWidgets('a camera that will not open can fall back to the simulation', (tester) async {
    await open(tester, '/m', const Size(390, 844));
    tester
        .state<NavigatorState>(find.byType(Navigator).last)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => const ScanPage(scenario: Scenario.own, live: true),
          ),
        );
    await settle(tester);
    expect(find.text('Kamera belum menyala'), findsOneWidget);
    await tester.tap(find.text('Pakai simulasi'));
    await settle(tester);
    expect(find.text('Kamera simulasi'), findsOneWidget);
    for (var i = 0; i < 90; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Lihat tanda terima'), findsOneWidget);
    await close(tester);
  });

  for (final size in const [Size(1000, 620), Size(1280, 720), Size(1440, 900), Size(1920, 1080)]) {
    testWidgets('the demo says what Dewi just did at ${size.width.round()}', (tester) async {
      await open(tester, '/demo', size);
      expect(find.text('Absen dari ponsel langsung muncul di sini.'), findsOneWidget);
      await scan(tester, 'Absen masuk');
      expect(find.textContaining('Dewi 07.56.00: Absen diterima'), findsOneWidget);
      await close(tester);
    });
  }

  testWidgets('a screen reader reaches both halves of the demo', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, '/demo', const Size(1440, 900));
    for (final label in ['Absen masuk', 'Mulai ulang demo', 'Hari ini']) {
      expect(find.semantics.byLabel(RegExp('^$label')), findsAtLeast(1), reason: label);
    }
    handle.dispose();
    await close(tester);
  });

  testWidgets('a restarted demo forgets the last check-in', (tester) async {
    await open(tester, '/demo', const Size(1440, 900));
    await scan(tester, 'Absen masuk');
    await tester.tap(find.text('Mulai ulang demo'));
    await settle(tester);
    expect(find.text('Absen dari ponsel langsung muncul di sini.'), findsOneWidget);
    expect(find.text('Absen masuk'), findsOneWidget);
    await close(tester);
  });

  testWidgets('the demo opens the phone app on a phone', (tester) async {
    await open(tester, '/demo', const Size(390, 844));
    expect(find.text('Absen masuk'), findsOneWidget);
    expect(find.byType(ConsoleShell), findsNothing);
    await close(tester);
  });
}
