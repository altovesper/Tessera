import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<void> saveCsv(String name, String content) async {
  // The byte order mark makes spreadsheet apps read the file as UTF-8.
  final blob = web.Blob(['\uFEFF$content'.toJS].toJS, web.BlobPropertyBag(type: 'text/csv'));
  final url = web.URL.createObjectURL(blob);
  (web.HTMLAnchorElement()
        ..href = url
        ..download = name)
      .click();
  web.URL.revokeObjectURL(url);
}
