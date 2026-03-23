import 'package:geolocator/geolocator.dart';

abstract class ServicesRepo {
  Future initialSetting();

  Future<Position> getCurrentPosition();

  Future<String> getLocationName();
}
