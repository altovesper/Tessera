import 'dart:io';

/// Serves build/web locally with the same fallback the real host needs:
/// / is the landing page and paths without a file return app.html, so /demo
/// survives a reload.
Future<void> main(List<String> args) async {
  final port = args.isEmpty ? 8801 : int.parse(args.first);
  final root = Directory.fromUri(Platform.script.resolve('../build/web/'));
  const types = {
    'html': 'text/html; charset=utf-8',
    'js': 'text/javascript',
    'mjs': 'text/javascript',
    'json': 'application/json',
    'wasm': 'application/wasm',
    'css': 'text/css',
    'webp': 'image/webp',
    'woff2': 'font/woff2',
    'svg': 'image/svg+xml',
    'png': 'image/png',
    'ttf': 'font/ttf',
    'otf': 'font/otf',
  };
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln('http://localhost:$port');
  await for (final request in server) {
    final segments = request.uri.pathSegments.where((s) => s.isNotEmpty && s != '..');
    var file = File([root.path, ...segments].join('/'));
    if (segments.isEmpty) file = File('${root.path}/index.html');
    if (!file.existsSync()) file = File('${root.path}/app.html');
    final type = types[file.path.split('.').last] ?? 'application/octet-stream';
    request.response.headers
      ..set('content-type', type)
      ..set('cache-control', 'no-store');
    await file.openRead().pipe(request.response);
  }
}
