import 'geo.dart';

enum Direction { checkIn, checkOut }

enum Method { button, face }

enum Decision { accepted, rejected, needsReview }

enum Confidence { low, medium, high, veryHigh }

enum CheckKind {
  gpsAccuracy,
  mockLocation,
  geofence,
  deviceIntegrity,
  livenessActive,
  livenessPassive,
  faceMatch,
}

enum CheckResult { pass, fail, review, skipped }

enum LocationSource { gps, network, simulated }

enum LivenessChallenge { blink, turnLeft, turnRight, smile }

/// Verification rules of an organization, optionally overridden per division.
final class Policy {
  const Policy({
    this.faceMatchThreshold = 0.363,
    this.faceReviewFloor = 0.30,
    this.passiveLivenessThreshold = 0.80,
    this.defaultMaxAccuracyM = 50,
    this.requireFace = false,
    this.rejectFailedIntegrity = true,
  }) : assert(faceReviewFloor <= faceMatchThreshold);

  /// Cosine similarity at or above which a face matches (SFace reference value).
  final double faceMatchThreshold;

  /// Scores between this floor and the threshold go to a human instead of failing.
  final double faceReviewFloor;
  final double passiveLivenessThreshold;
  final double defaultMaxAccuracyM;
  final bool requireFace;
  final bool rejectFailedIntegrity;

  Policy copyWith({double? faceMatchThreshold, double? faceReviewFloor, bool? requireFace}) =>
      Policy(
        faceMatchThreshold: faceMatchThreshold ?? this.faceMatchThreshold,
        faceReviewFloor: faceReviewFloor ?? this.faceReviewFloor,
        passiveLivenessThreshold: passiveLivenessThreshold,
        defaultMaxAccuracyM: defaultMaxAccuracyM,
        requireFace: requireFace ?? this.requireFace,
        rejectFailedIntegrity: rejectFailedIntegrity,
      );
}

final class Site {
  const Site({required this.id, required this.name, required this.fence, this.maxAccuracyM});
  final String id;
  final String name;
  final Geofence fence;
  final double? maxAccuracyM;
}

final class LocationSample {
  const LocationSample({
    required this.position,
    required this.accuracyM,
    this.mocked = false,
    this.source = LocationSource.gps,
  });
  final LatLng position;
  final double accuracyM;
  final bool mocked;
  final LocationSource source;
}

final class LivenessOutcome {
  const LivenessOutcome({
    required this.challenges,
    required this.completed,
    required this.durationMs,
  });
  final List<LivenessChallenge> challenges;
  final int completed;
  final int durationMs;
  bool get passed => completed == challenges.length;
}

/// Everything the device measured during one attempt. Frames are never part of it.
final class AttemptInput {
  const AttemptInput({
    required this.direction,
    required this.method,
    required this.location,
    this.deviceIntegrityOk,
    this.liveness,
    this.passiveLivenessScore,
    this.faceMatchScore,
  });
  final Direction direction;
  final Method method;
  final LocationSample location;
  final bool? deviceIntegrityOk;
  final LivenessOutcome? liveness;
  final double? passiveLivenessScore;
  final double? faceMatchScore;
}

final class VerificationCheck {
  const VerificationCheck({
    required this.kind,
    required this.result,
    required this.explanation,
    this.score,
    this.threshold,
  });
  final CheckKind kind;
  final CheckResult result;
  final double? score;
  final double? threshold;

  /// One sentence for the receipt, in the employee's language.
  final String explanation;
}

final class Verdict {
  const Verdict({
    required this.decision,
    required this.confidence,
    required this.checks,
    required this.headline,
    this.reasonCode,
    this.nextStep,
  });
  final Decision decision;
  final Confidence confidence;
  final List<VerificationCheck> checks;
  final String headline;
  final String? reasonCode;
  final String? nextStep;
}
