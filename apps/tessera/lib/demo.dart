import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tessera_data/tessera_data.dart';

import 'console/shell.dart';
import 'labels.dart';
import 'phone/phone_app.dart';
import 'phone/portrait.dart';
import 'platform/front_page.dart';
import 'scope.dart';
import 'stage.dart';
import 'theme.dart';
import 'tiles.dart';

/// Narrower than this, the demo is the phone app itself.
const demoBreakpoint = 1000.0;

/// Dewi's phone next to Maya's console, both on one store.
class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> with SingleTickerProviderStateMixin {
  final _consoleNav = GlobalKey<NavigatorState>();
  final _stage = GlobalKey(), _phone = GlobalKey(), _console = GlobalKey(), _spot = GlobalKey();
  final _section = ValueNotifier(Section.today);
  late final _flight = AnimationController(
    vsync: this,
    duration: flightAndMark,
    // Reduced motion drops the flight but keeps the mark up long enough to read.
    animationBehavior: AnimationBehavior.preserve,
  );
  StoreTicker? _ticker;
  AttemptRecord? _last;
  var _run = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ticker = StoreScope.ticker(context);
    if (ticker == _ticker) return;
    _ticker?.removeListener(_watch);
    _ticker = ticker..addListener(_watch);
    _last = _newest();
  }

  @override
  void dispose() {
    _ticker?.removeListener(_watch);
    _flight.dispose();
    _section.dispose();
    super.dispose();
  }

  AttemptRecord? _newest() {
    final store = _ticker!.store;
    return store.attempts(since: store.today, employeeCode: demoEmployeeCode).firstOrNull;
  }

  void _watch() {
    final next = _newest();
    if (next?.id == _last?.id) return;
    setState(() => _last = next);
    next == null ? _flight.reset() : _flight.forward(from: 0);
  }

  void _restart() {
    _section.value = Section.today;
    setState(() => _run++);
    StoreScope.ticker(context).restart();
  }

  Rect? _rectOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject(),
        stage = _stage.currentContext?.findRenderObject();
    if (box is! RenderBox || stage is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero, ancestor: stage) & box.size;
  }

  /// Dewi's tile when it is on screen, otherwise the near edge of the console.
  (Rect, bool)? _landing() {
    final console = _rectOf(_console);
    if (console == null) return null;
    final spot = _rectOf(_spot);
    if (spot != null && console.contains(spot.topLeft) && console.contains(spot.bottomRight)) {
      return (spot, true);
    }
    return (Rect.fromLTWH(console.left, console.top + 60, 20, 20), false);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth < demoBreakpoint) return PhoneApp(key: ValueKey(_run));
      final frameHeight = (box.maxHeight - 146).clamp(480.0, 880.0);
      final frameWidth = (frameHeight * 390 / 844).clamp(340.0, 406.0);
      return Material(
        color: C.ink,
        child: CustomPaint(
          painter: const TileBandPainter(steps: false),
          child: Stack(
            key: _stage,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: frameWidth + 98,
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        SizedBox(
                          width: frameWidth + 18,
                          child: const _Role(
                            subject: Subject.dewi,
                            title: 'Kamu Dewi, di ponsel',
                            note: 'Pilih skenario, lalu absen masuk.',
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: CustomPaint(
                              painter: FramePainter(resultOnInk(_last?.verdict.decision)),
                              child: _PhoneFrame(
                                key: _phone,
                                width: frameWidth,
                                height: frameHeight,
                                child: _Screen(child: PhoneApp(key: ValueKey(_run))),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 16, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _bar(),
                          const SizedBox(height: 16),
                          Expanded(child: _consoleFrame()),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: FlightPainter(
                      progress: _flight,
                      record: _last,
                      from: () => _rectOf(_phone),
                      to: _landing,
                      still: MediaQuery.disableAnimationsOf(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _bar() => LayoutBuilder(
    builder: (context, box) {
      final last = _last;
      final wide = box.maxWidth > 760;
      Widget action(IconData icon, String label, VoidCallback onPressed) => wide
          ? TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: C.onInk),
              onPressed: onPressed,
              icon: Icon(icon, size: 17),
              label: Text(label),
            )
          : IconButton(
              tooltip: label,
              color: C.onInk,
              onPressed: onPressed,
              icon: Icon(icon, size: 19),
            );
      return Row(
        children: [
          Expanded(
            child: _Role(
              subject: Subject.maya,
              title: 'Maya memantau dari konsol HR',
              note: last == null
                  ? 'Absen dari ponsel langsung muncul di sini.'
                  : 'Dewi ${hms(last.at)}: ${last.verdict.headline}',
              color: last == null ? null : resultOnInk(last.verdict.decision),
            ),
          ),
          const SizedBox(width: 12),
          if (hasFrontPage) action(LucideIcons.arrowLeft, 'Halaman depan', openFrontPage),
          const SizedBox(width: 8),
          action(LucideIcons.rotateCcw, 'Mulai ulang demo', _restart),
        ],
      );
    },
  );

  Widget _consoleFrame() => CustomPaint(
    key: _console,
    painter: const RimPainter(),
    child: ClipPath(
      clipper: const StepClipper(),
      child: DemoSpot(
        spot: _spot,
        child: _Screen(
          child: Navigator(
            key: _consoleNav,
            onGenerateRoute: (_) => PageRouteBuilder<void>(
              pageBuilder: (_, _, _) => ValueListenableBuilder(
                valueListenable: _section,
                builder: (_, s, _) => ConsoleShell(
                  key: ValueKey(_run),
                  section: s,
                  onNavigate: (next) => _section.value = next,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Keeps each navigator's modal barrier to its own half of the page. Without
/// it, a screen reader loses everything painted before the console.
class _Screen extends StatelessWidget {
  const _Screen({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Semantics(container: true, explicitChildNodes: true, child: child);
}

/// Whose screen this is, and what to do or watch for there.
class _Role extends StatelessWidget {
  const _Role({required this.subject, required this.title, required this.note, this.color});
  final Subject subject;
  final String title;
  final String note;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      FaceThumb(subject, size: 48),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.title.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 1),
            Text(
              note,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.body.copyWith(color: color ?? C.onInkMuted),
            ),
          ],
        ),
      ),
    ],
  );
}

class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({super.key, required this.width, required this.height, required this.child});
  final double width;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: width + 18,
    height: height + 18,
    padding: const EdgeInsets.all(9),
    decoration: BoxDecoration(
      color: const Color(0xFF05080E),
      borderRadius: BorderRadius.circular(40),
      border: Border.all(color: const Color(0xFF46587A), width: 1.5),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(size: Size(width, height), padding: const EdgeInsets.only(top: 14, bottom: 6)),
        child: ScaffoldMessenger(child: child),
      ),
    ),
  );
}
