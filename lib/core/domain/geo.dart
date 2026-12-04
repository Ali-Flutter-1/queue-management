/// FR-28: distance for "nearest first". Pure Dart; the server computes it
/// too (PostGIS or the same formula) and the tests pin the numbers.
library;

import 'dart:math';

class GeoPoint {
  const GeoPoint(this.lat, this.lng);

  final double lat;
  final double lng;
}

const _earthRadiusKm = 6371.0;

/// Great-circle (haversine) distance in kilometres.
double distanceKm(GeoPoint a, GeoPoint b) {
  double rad(double d) => d * pi / 180;
  final dLat = rad(b.lat - a.lat);
  final dLng = rad(b.lng - a.lng);
  final h = pow(sin(dLat / 2), 2) + cos(rad(a.lat)) * cos(rad(b.lat)) * pow(sin(dLng / 2), 2);
  return 2 * _earthRadiusKm * asin(min(1.0, sqrt(h)));
}

/// Server-side check for a pin sent by a client.
bool isValidCoordinate(double lat, double lng) =>
    lat.isFinite && lng.isFinite && lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180 && !(lat == 0 && lng == 0);
