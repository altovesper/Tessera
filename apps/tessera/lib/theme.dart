import 'package:material_ui/material_ui.dart';

/// Colour tokens. Names and roles are documented in docs/brand/ARAH.md.
abstract final class C {
  static const ink = Color(0xFF0F1B2D);
  static const inkRaised = Color(0xFF1B2A41);
  static const inkLine = Color(0xFF33445F);
  static const onInk = Color(0xFFE9EDF5);
  static const onInkMuted = Color(0xFFA9B5C9);
  static const lapis = Color(0xFF2449C4);
  static const lapisLight = Color(0xFF7D97FF);
  static const lapisWash = Color(0xFFE8EDFB);
  static const porcelain = Color(0xFFF1F3F6);
  static const sheet = Color(0xFFFFFFFF);
  static const rule = Color(0xFFDDE1E8);
  static const text = ink;
  static const muted = Color(0xFF566073);
  static const pass = Color(0xFF1A7F56);
  static const warn = Color(0xFF94600F);
  static const fail = Color(0xFFBD3127);
  static const warnOnInk = Color(0xFFF0B24A);
  static const failOnInk = Color(0xFFFF8A7E);
}

abstract final class T {
  static const _tnum = [FontFeature.tabularFigures()];

  static const display = TextStyle(
    fontFamily: 'Instrument Sans',
    fontWeight: FontWeight.w600,
    fontSize: 34,
    height: 1.12,
    letterSpacing: -0.7,
    color: C.text,
  );
  static const title = TextStyle(
    fontFamily: 'Instrument Sans',
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 1.25,
    letterSpacing: -0.2,
    color: C.text,
  );
  static const body = TextStyle(
    fontFamily: 'Hanken Grotesk',
    fontSize: 15,
    height: 1.45,
    color: C.text,
    fontFeatures: _tnum,
  );
  static const strong = TextStyle(
    fontFamily: 'Hanken Grotesk',
    fontWeight: FontWeight.w600,
    fontSize: 15,
    height: 1.4,
    color: C.text,
    fontFeatures: _tnum,
  );
  static const small = TextStyle(
    fontFamily: 'Hanken Grotesk',
    fontSize: 13.5,
    height: 1.4,
    color: C.muted,
    fontFeatures: _tnum,
  );
  static const mono = TextStyle(
    fontFamily: 'IBM Plex Mono',
    fontSize: 13,
    height: 1.4,
    color: C.text,
  );
}

/// Screens change at once; a full slide would delay a person at the gate.
class _QuickFade extends PageTransitionsBuilder {
  const _QuickFade();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 180);

  @override
  Widget buildTransitions<R>(
    PageRoute<R> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => MediaQuery.disableAnimationsOf(context)
      ? child
      : FadeTransition(opacity: animation, child: child);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: C.lapis).copyWith(
    primary: C.lapis,
    onPrimary: Colors.white,
    surface: C.sheet,
    onSurface: C.text,
    error: C.fail,
    outline: C.rule,
  );
  const shape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4)));
  const pad = EdgeInsets.symmetric(horizontal: 18, vertical: 14);
  WidgetStateProperty<BorderSide?> focusSide(BorderSide? normal) => WidgetStateProperty.resolveWith(
    (s) =>
        s.contains(WidgetState.focused) ? const BorderSide(color: C.warnOnInk, width: 2.5) : normal,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: C.porcelain,
    fontFamily: 'Hanken Grotesk',
    textTheme: const TextTheme(bodyMedium: T.body, bodyLarge: T.body, bodySmall: T.small),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {for (final p in TargetPlatform.values) p: const _QuickFade()},
    ),
    splashFactory: NoSplash.splashFactory,
    dividerTheme: const DividerThemeData(color: C.rule, thickness: 1, space: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: shape,
        padding: pad,
        minimumSize: const Size(44, 46),
        textStyle: T.strong,
      ).copyWith(side: focusSide(null)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: shape,
        padding: pad,
        minimumSize: const Size(44, 46),
        foregroundColor: C.text,
        textStyle: T.strong,
      ).copyWith(side: focusSide(const BorderSide(color: Color(0xFFB9C1CE)))),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: shape,
        foregroundColor: C.lapis,
        minimumSize: const Size(44, 44),
        textStyle: T.strong,
      ).copyWith(side: focusSide(null)),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: C.sheet,
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: T.small,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
        borderSide: BorderSide(color: Color(0xFFB9C1CE)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
        borderSide: BorderSide(color: Color(0xFFB9C1CE)),
      ),
    ),
    tooltipTheme: const TooltipThemeData(
      decoration: BoxDecoration(
        color: C.ink,
        borderRadius: BorderRadius.all(Radius.circular(4)),
        border: Border.fromBorderSide(BorderSide(color: C.inkLine)),
      ),
      textStyle: TextStyle(fontFamily: 'Hanken Grotesk', fontSize: 13, height: 1.4, color: C.onInk),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: C.ink,
      behavior: SnackBarBehavior.floating,
      shape: shape,
      width: 420,
    ),
  );
}
