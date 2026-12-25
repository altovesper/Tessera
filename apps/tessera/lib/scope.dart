import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:tessera_data/tessera_data.dart';

/// Rebuilds on every store change and once a second, so clocks and arrivals
/// move together on both surfaces.
class StoreTicker extends ChangeNotifier {
  StoreTicker(this._store) {
    _store.addListener(notifyListeners);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => notifyListeners());
  }

  AttendanceStore _store;
  late final Timer _timer;

  AttendanceStore get store => _store;

  void restart() {
    _store.removeListener(notifyListeners);
    _store = AttendanceStore()..addListener(notifyListeners);
    notifyListeners();
  }

  @override
  void dispose() {
    _timer.cancel();
    _store.removeListener(notifyListeners);
    super.dispose();
  }
}

class StoreScope extends InheritedNotifier<StoreTicker> {
  const StoreScope({super.key, required StoreTicker ticker, required super.child})
    : super(notifier: ticker);

  /// The store, rebuilding the caller when it changes.
  static AttendanceStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!.store;

  /// The store without subscribing, for callbacks.
  static AttendanceStore read(BuildContext context) => ticker(context).store;

  static StoreTicker ticker(BuildContext context) =>
      context.getInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}
