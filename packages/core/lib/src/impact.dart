import 'model.dart';

/// How many stored face attempts would change outcome under a new threshold.
final class ThresholdImpact {
  const ThresholdImpact({
    required this.total,
    required this.newlyRejected,
    required this.newlyAccepted,
    required this.newlyReview,
  });
  final int total;
  final int newlyRejected;
  final int newlyAccepted;
  final int newlyReview;
  int get changed => newlyRejected + newlyAccepted + newlyReview;
}

CheckResult _classify(double s, double threshold, double floor) => s >= threshold
    ? CheckResult.pass
    : s >= floor
        ? CheckResult.review
        : CheckResult.fail;

/// Replays recorded face-match scores against [next] before the admin saves it.
ThresholdImpact previewThreshold({
  required Iterable<double> scores,
  required Policy current,
  required Policy next,
}) {
  var total = 0, rej = 0, acc = 0, rev = 0;
  for (final s in scores) {
    total++;
    final before = _classify(s, current.faceMatchThreshold, current.faceReviewFloor);
    final after = _classify(s, next.faceMatchThreshold, next.faceReviewFloor);
    if (before == after) continue;
    switch (after) {
      case CheckResult.fail:
        rej++;
      case CheckResult.pass:
        acc++;
      case CheckResult.review:
        rev++;
      case CheckResult.skipped:
        break;
    }
  }
  return ThresholdImpact(total: total, newlyRejected: rej, newlyAccepted: acc, newlyReview: rev);
}
