import 'package:canbridge_clean/src/domain/services_repo/services_repo.dart';

class CommonController {
  final ServicesRepo servicesRepo;

  CommonController({
    required this.servicesRepo,
  });

  Future handleInitialSetting() async {
    await servicesRepo.initialSetting();
  }
}
