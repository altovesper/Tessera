import 'dart:math' as math;

/// A WGS84 coordinate in degrees.
final class LatLng {
  const LatLng(this.lat, this.lng);
  final double lat;
  final double lng;

  @override
  bool operator ==(Object other) =>
      other is LatLng && other.lat == lat && other.lng == lng;

  @override
  int get hashCode => Object.hash(lat, lng);

  @override
  String toString() => 'LatLng($lat, $lng)';
}

const double _earthRadiusM = 6371008.8;

double _rad(double deg) => deg * math.pi / 180;

/// Great-circle distance in metres.
double haversineM(LatLng a, LatLng b) {
  final dLat = _rad(b.lat - a.lat);
  final dLng = _rad(b.lng - a.lng);
  final h = math.pow(math.sin(dLat / 2), 2) +
      math.cos(_rad(a.lat)) * math.cos(_rad(b.lat)) * math.pow(math.sin(dLng / 2), 2);
  return 2 * _earthRadiusM * math.asin(math.min(1, math.sqrt(h)));
}

/// Work area of a site: a circle, or a polygon drawn on the admin map.
sealed class Geofence {
  const Geofence();

  /// Signed distance to the boundary in metres: negative inside, positive outside.
  double signedDistanceM(LatLng p);

  bool contains(LatLng p) => signedDistanceM(p) <= 0;
}

final class CircleFence extends Geofence {
  const CircleFence(this.center, this.radiusM);
  final LatLng center;
  final double radiusM;

  @override
  double signedDistanceM(LatLng p) => haversineM(center, p) - radiusM;
}

final class PolygonFence extends Geofence {
  PolygonFence(List<LatLng> vertices)
      : vertices = List.unmodifiable(vertices),
        assert(vertices.length >= 3, 'a polygon needs three vertices');
  final List<LatLng> vertices;

  @override
  double signedDistanceM(LatLng p) {
    final edge = _distanceToEdgesM(p);
    return _rayCast(p) ? -edge : edge;
  }

  // Even-odd rule; sites are small enough that lat/lng can be treated as planar.
  bool _rayCast(LatLng p) {
    var inside = false;
    for (var i = 0, j = vertices.length - 1; i < vertices.length; j = i++) {
      final a = vertices[i], b = vertices[j];
      final crosses = (a.lat > p.lat) != (b.lat > p.lat) &&
          p.lng < (b.lng - a.lng) * (p.lat - a.lat) / (b.lat - a.lat) + a.lng;
      if (crosses) inside = !inside;
    }
    return inside;
  }

  // Project to a local equirectangular plane around p so edge distances are in metres.
  double _distanceToEdgesM(LatLng p) {
    final cosLat = math.cos(_rad(p.lat));
    (double, double) local(LatLng q) => (
          _rad(q.lng - p.lng) * cosLat * _earthRadiusM,
          _rad(q.lat - p.lat) * _earthRadiusM,
        );
    var best = double.infinity;
    for (var i = 0, j = vertices.length - 1; i < vertices.length; j = i++) {
      final (ax, ay) = local(vertices[j]);
      final (bx, by) = local(vertices[i]);
      final dx = bx - ax, dy = by - ay;
      final len2 = dx * dx + dy * dy;
      final t = len2 == 0 ? 0.0 : ((-ax * dx - ay * dy) / len2).clamp(0.0, 1.0);
      final cx = ax + t * dx, cy = ay + t * dy;
      best = math.min(best, math.sqrt(cx * cx + cy * cy));
    }
    return best;
  }
}
