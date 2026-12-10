import 'package:geolocator/geolocator.dart';

class DeviceLocation {
  static const Duration _timeout = Duration(seconds: 6);

  const DeviceLocation();

  Future<(double, double)?> current() async {
    try {
      final permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return null;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: _timeout),
      );
      return (_coarse(position.latitude), _coarse(position.longitude));
    } catch (_) {
      return null;
    }
  }

  double _coarse(double degrees) => double.parse(degrees.toStringAsFixed(2));
}
