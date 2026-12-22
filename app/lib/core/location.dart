import 'package:geolocator/geolocator.dart';

import '../data/models.dart';

/// One GPS reading. Location is read only when the person checks in, starts
/// work or posts work, never in the background (BUILD_GUIDE section 8).
class GpsReading {
  GpsReading({required this.lat, required this.lng, required this.accuracyM, required this.mocked});
  final double lat;
  final double lng;
  final int accuracyM;

  /// True when Android reports a fake-GPS app.
  final bool mocked;

  /// How far this reading is from a farm pin.
  FarmFix against(double pinLat, double pinLng) => FarmFix(
        distanceM: Geolocator.distanceBetween(lat, lng, pinLat, pinLng).round(),
        mocked: mocked,
        reading: this,
      );
}

abstract class Locator {
  /// Null when location is off, not allowed, or no fix came in time.
  Future<GpsReading?> read();
}

class DeviceLocator implements Locator {
  @override
  Future<GpsReading?> read() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return null;
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 25),
        ),
      );
      return GpsReading(lat: p.latitude, lng: p.longitude, accuracyM: p.accuracy.round(), mocked: p.isMocked);
    } catch (_) {
      return null;
    }
  }
}

/// Sample data: always "at the farm", about 60 m from the pin.
class DemoLocator implements Locator {
  @override
  Future<GpsReading?> read() async => GpsReading(lat: 20.3915, lng: 78.1310, accuracyM: 12, mocked: false);
}
