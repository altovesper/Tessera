import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'console/shell.dart';
import 'phone/phone_app.dart';
import 'platform/front_page.dart';
import 'scope.dart';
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

class _DemoPageState extends State<DemoPage> {
  final _console = GlobalKey<NavigatorState>();
  final _section = ValueNotifier(Section.today);
  var _run = 0;

  @override
  void dispose() {
    _section.dispose();
    super.dispose();
  }

  void _restart() {
    StoreScope.ticker(context).restart();
    _section.value = Section.today;
    setState(() => _run++);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth < demoBreakpoint) return PhoneApp(key: ValueKey(_run));
      final frameHeight = (box.maxHeight - 124).clamp(560.0, 860.0);
      final frameWidth = (frameHeight * 390 / 844).clamp(340.0, 398.0);
      return Material(
        color: C.ink,
        child: CustomPaint(
          painter: const TileBandPainter(steps: false),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: frameWidth + 72,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Kamu Dewi, di ponsel', style: T.title.copyWith(color: Colors.white)),
                    const SizedBox(height: 14),
                    _PhoneFrame(
                      width: frameWidth,
                      height: frameHeight,
                      child: PhoneApp(key: ValueKey(_run)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 16, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Maya memantau dari konsol HR',
                              style: T.title.copyWith(color: Colors.white),
                            ),
                          ),
                          if (hasFrontPage) ...[
                            TextButton.icon(
                              style: TextButton.styleFrom(foregroundColor: C.onInk),
                              onPressed: openFrontPage,
                              icon: const Icon(LucideIcons.arrowLeft, size: 17),
                              label: const Text('Halaman depan'),
                            ),
                            const SizedBox(width: 8),
                          ],
                          TextButton.icon(
                            style: TextButton.styleFrom(foregroundColor: C.onInk),
                            onPressed: _restart,
                            icon: const Icon(LucideIcons.rotateCcw, size: 17),
                            label: const Text('Mulai ulang demo'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: DecoratedBox(
                            position: DecorationPosition.foreground,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: C.inkLine),
                            ),
                            child: Navigator(
                              key: _console,
                              onGenerateRoute: (_) => PageRouteBuilder<void>(
                                pageBuilder: (_, _, _) => ValueListenableBuilder(
                                  valueListenable: _section,
                                  builder: (_, s, _) => ConsoleShell(
                                    section: s,
                                    onNavigate: (next) => _section.value = next,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({required this.width, required this.height, required this.child});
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
