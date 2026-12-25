import 'dart:io';

/// Puts the static landing page in front of the Flutter build:
/// index.html becomes the landing page and app.html the application.
void main() {
  final web = Directory.fromUri(Platform.script.resolve('../build/web/'));
  final site = Directory.fromUri(Platform.script.resolve('../../../site/'));
  final index = File('${web.path}/index.html');
  if (index.readAsStringSync().contains('flutter_bootstrap.js')) {
    index.renameSync('${web.path}/app.html');
  }
  File('${site.path}/index.html').copySync(index.path);
  final out = Directory('${web.path}/landing')..createSync();
  for (final f in Directory('${site.path}/landing').listSync().whereType<File>()) {
    f.copySync('${out.path}/${f.uri.pathSegments.last}');
  }
}
