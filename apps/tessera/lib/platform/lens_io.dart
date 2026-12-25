import 'dart:typed_data';

/// A camera that could not be opened, in words a person can act on.
class LensException implements Exception {
  const LensException(this.message);
  final String message;
}

/// The phone builds get their camera together with the on-device face models.
class Lens {
  static const available = false;

  Future<void> open() async =>
      throw const LensException('Kamera di aplikasi ini belum terpasang. Pakai simulasi dulu.');

  Uint8List? grab(int cols, int rows) => null;

  void close() {}
}
