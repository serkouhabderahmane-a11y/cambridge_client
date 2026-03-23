import 'package:get_it/get_it.dart';

import 'di_controller.dart';
import 'di_network.dart';
import 'di_repo.dart';

GetIt getIt = GetIt.instance;

Future<void> initializeDependencies() async {
  await Future.wait(
    [
      initializeNetworkDependencies(),
      initializeRepoDependencies(),
      initializeControllers(),
    ],
  );
}
