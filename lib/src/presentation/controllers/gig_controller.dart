import 'package:canbridge_clean/src/domain/gig_repo/gig_repo.dart';

class GigController {
  final GigRepo gigRepo;

  GigController({
    required this.gigRepo,
  });

  Future handleGetGigs() async {
    await gigRepo.getGigs();
  }
}
