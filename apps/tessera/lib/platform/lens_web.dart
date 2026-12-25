import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// A camera that could not be opened, in words a person can act on.
class LensException implements Exception {
  const LensException(this.message);
  final String message;
}

/// The browser's camera, read only as a coarse grid of colours. Full frames
/// stay inside the video element and are never copied out or stored.
class Lens {
  static const available = true;

  final _video = web.HTMLVideoElement()
    ..muted = true
    ..autoplay = true
    ..playsInline = true;
  final _canvas = web.HTMLCanvasElement();
  web.MediaStream? _stream;
  var _closed = false;

  Future<void> open() async {
    // Browsers expose cameras only on https and localhost.
    if (!web.window.isSecureContext || !web.window.navigator.has('mediaDevices')) {
      throw const LensException('Browser hanya membuka kamera di alamat https atau localhost.');
    }
    try {
      final stream = await web.window.navigator.mediaDevices
          .getUserMedia(
            web.MediaStreamConstraints(
              audio: false.toJS,
              video: web.MediaTrackConstraints(facingMode: 'user'.toJS),
            ),
          )
          .toDart;
      if (_closed) return _stop(stream);
      _stream = stream;
      _video.srcObject = stream;
      await _video.play().toDart;
    } catch (e) {
      close();
      final text = '$e';
      throw LensException(
        text.contains('NotAllowed')
            ? 'Izin kamera ditolak. Izinkan lewat ikon di bilah alamat, lalu coba lagi.'
            : text.contains('NotFound')
            ? 'Tidak ada kamera di perangkat ini.'
            : text.contains('NotReadable')
            ? 'Kamera sedang dipakai aplikasi lain. Tutup dulu, lalu coba lagi.'
            : 'Kamera tidak bisa dibuka. Coba lagi, atau pakai simulasi.',
      );
    }
  }

  /// The current picture as RGBA, mirrored and cropped to cover the grid.
  Uint8List? grab(int cols, int rows) {
    final w = _video.videoWidth, h = _video.videoHeight;
    if (_stream == null || w == 0 || h == 0) return null;
    if (_canvas.width != cols || _canvas.height != rows) {
      _canvas
        ..width = cols
        ..height = rows;
    }
    final g =
        _canvas.getContext('2d', {'willReadFrequently': true}.jsify())!
            as web.CanvasRenderingContext2D;
    final scale = cols / w > rows / h ? cols / w : rows / h;
    final sw = cols / scale, sh = rows / scale;
    g
      ..setTransform((-1).toJS, 0, 0, 1, cols, 0)
      ..imageSmoothingEnabled = true
      ..imageSmoothingQuality = 'high'
      ..drawImage(_video, (w - sw) / 2, (h - sh) / 2, sw, sh, 0, 0, cols, rows);
    return Uint8List.sublistView(g.getImageData(0, 0, cols, rows).data.toDart);
  }

  void _stop(web.MediaStream s) {
    for (final t in s.getTracks().toDart) {
      t.stop();
    }
  }

  void close() {
    _closed = true;
    if (_stream case final s?) _stop(s);
    _stream = null;
    _video.srcObject = null;
  }
}
