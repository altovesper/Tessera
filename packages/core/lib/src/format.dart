/// Indonesian number formats used on receipts and in the console.
library;

String _group(int n) {
  final s = n.abs().toString();
  final b = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

/// Distance rounded to whole metres, kilometres from 1.000 m: `140 m`, `1,2 km`.
String meters(double m) {
  final v = m.abs();
  if (v >= 1000) return '${(v / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';
  return '${_group(v.round())} m';
}

/// Score with two decimals and a decimal comma: `0,41`.
String score(double v) => v.toStringAsFixed(2).replaceAll('.', ',');

/// Duration in seconds with one decimal: `3,4 detik`.
String seconds(int ms) => '${(ms / 1000).toStringAsFixed(1).replaceAll('.', ',')} detik';

/// Whole number with thousands separators: `1.204`.
String count(int n) => _group(n);

/// Clock time in Indonesian style: `07.05`.
String clock(int hour, int minute) =>
    '${hour.toString().padLeft(2, '0')}.${minute.toString().padLeft(2, '0')}';
