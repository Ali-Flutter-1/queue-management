import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../domain/geo.dart';

/// Device location for "nearest first" (FR-28, ADR-038). Asked only when the
/// customer taps "Nearest"; used for that search and never stored.
abstract interface class LocationService {
  /// Null when location is off, denied, or unavailable.
  Future<GeoPoint?> current();
}

class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<GeoPoint?> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return null;
      // City-block accuracy is enough to sort places and is faster and kinder
      // to battery than GPS-precise.
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 15)),
      );
      return GeoPoint(p.latitude, p.longitude);
    } catch (_) {
      return null;
    }
  }
}

/// Tests override this with a fixed point (or null for "denied").
final locationServiceProvider = Provider<LocationService>((_) => const GeolocatorLocationService());
