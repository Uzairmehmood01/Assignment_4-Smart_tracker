import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<Position> getLiveLocation() async {
    await Geolocator.requestPermission();
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }
}
