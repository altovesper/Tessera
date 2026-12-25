import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tessera_data/tessera_data.dart';

import 'console/shell.dart';
import 'demo.dart';
import 'phone/phone_app.dart';
import 'scope.dart';
import 'theme.dart';

void main() {
  usePathUrlStrategy();
  // On the web, Flutter otherwise waits for a screen reader user to opt in.
  WidgetsFlutterBinding.ensureInitialized().ensureSemantics();
  runApp(TesseraApp(store: AttendanceStore()));
}

GoRouter buildRouter({String initial = '/demo'}) => GoRouter(
  initialLocation: initial,
  routes: [
    GoRoute(path: '/', redirect: (_, _) => '/demo'),
    GoRoute(path: '/demo', builder: (_, _) => const DemoPage()),
    GoRoute(
      path: '/m',
      builder: (_, _) => const _PhoneWidth(child: PhoneApp()),
    ),
    GoRoute(path: '/console', redirect: (_, _) => '/console/today'),
    GoRoute(
      path: '/console/:section',
      redirect: (_, s) => Section.values.any((x) => x.name == s.pathParameters['section'])
          ? null
          : '/console/today',
      pageBuilder: (context, s) => NoTransitionPage(
        child: ConsoleShell(
          section: Section.values.byName(s.pathParameters['section']!),
          onNavigate: (next) => context.go('/console/${next.name}'),
        ),
      ),
    ),
  ],
  errorBuilder: (context, _) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Halaman ini tidak ada.', style: T.title),
          const SizedBox(height: 14),
          FilledButton(onPressed: () => context.go('/demo'), child: const Text('Buka demo')),
        ],
      ),
    ),
  ),
);

class TesseraApp extends StatefulWidget {
  const TesseraApp({super.key, required this.store, this.initial = '/demo'});
  final AttendanceStore store;
  final String initial;

  @override
  State<TesseraApp> createState() => _TesseraAppState();
}

class _TesseraAppState extends State<TesseraApp> {
  late final _ticker = StoreTicker(widget.store);
  late final _router = buildRouter(initial: widget.initial);

  @override
  void dispose() {
    _router.dispose();
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StoreScope(
    ticker: _ticker,
    child: MaterialApp.router(
      title: 'Tessera',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: _router,
    ),
  );
}

/// On a wide browser the employee app keeps the width of a phone.
class _PhoneWidth extends StatelessWidget {
  const _PhoneWidth({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: C.ink,
    child: Center(
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 430), child: child),
    ),
  );
}
