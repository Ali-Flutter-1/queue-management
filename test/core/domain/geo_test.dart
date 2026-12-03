import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/geo.dart';

void main() {
  test('distanceKm (haversine)', () {
    const gulberg = GeoPoint(31.5204, 74.3587);
    expect(distanceKm(gulberg, gulberg), 0);
    // Lahore → Karachi is about 1,030 km in a straight line.
    expect(distanceKm(gulberg, const GeoPoint(24.8607, 67.0011)), closeTo(1030, 15));
    // Symmetric, and small distances stay accurate.
    const modelTown = GeoPoint(31.4835, 74.3240);
    expect(distanceKm(gulberg, modelTown), closeTo(distanceKm(modelTown, gulberg), 1e-9));
    expect(distanceKm(gulberg, modelTown), closeTo(5.2, 0.3));
  });
}
