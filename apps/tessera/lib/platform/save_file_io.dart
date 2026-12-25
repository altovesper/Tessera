import 'package:flutter/services.dart';

/// The console ships on the web; elsewhere the CSV goes to the clipboard.
Future<void> saveCsv(String name, String content) =>
    Clipboard.setData(ClipboardData(text: content));
