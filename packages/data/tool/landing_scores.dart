import 'dart:io';

import 'package:tessera_core/tessera_core.dart';
import 'package:tessera_data/tessera_data.dart';

/// Writes the seeded face scores the landing page plots.
///
///     dart run packages/data/tool/landing_scores.dart
void main() {
  final store = AttendanceStore();
  final Policy(:faceMatchThreshold, :faceReviewFloor) = store.policy;
  final scores = store.recentFaceScores.map((s) => (s * 1000).round()).toList()..sort();
  File.fromUri(Platform.script.resolve('../../../site/landing/scores.js')).writeAsStringSync(
    '// Written by packages/data/tool/landing_scores.dart from the fixed seed.\n'
    'export const threshold = $faceMatchThreshold, floor = $faceReviewFloor;\n'
    'export const scores = [${scores.join(',')}].map((s) => s / 1000);\n',
  );
}
