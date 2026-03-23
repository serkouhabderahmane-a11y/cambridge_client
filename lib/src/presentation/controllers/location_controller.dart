import 'package:canbridge_clean/src/domain/services_repo/services_repo.dart';
import 'package:geolocator/geolocator.dart';

class LocationController {
  final ServicesRepo servicesRepo;

  LocationController({
    required this.servicesRepo,
  });

  Future<Position> handleGettingCurrentPosition() async {
    return await servicesRepo.getCurrentPosition();
  }

  Future<String> handleGettingLocationName() async {
    return await servicesRepo.getLocationName();
  }
}
