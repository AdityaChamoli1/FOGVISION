import 'package:geolocator/geolocator.dart';

class LocationStatus {
  const LocationStatus({required this.message, this.position});

  final String message;
  final Position? position;

  bool get available => position != null;
}

class LocationService {
  Future<LocationStatus> getCurrentStatus() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationStatus(message: 'Location services are turned off');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return const LocationStatus(message: 'Location permission was denied');
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationStatus(
        message: 'Location permission is blocked in app settings',
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 12),
        ),
      );
      return LocationStatus(message: 'GPS fix received', position: position);
    } catch (_) {
      return const LocationStatus(message: 'Could not get a GPS fix');
    }
  }
}
