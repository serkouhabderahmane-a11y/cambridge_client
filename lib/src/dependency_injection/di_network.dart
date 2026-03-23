import 'package:canbridge_clean/src/data/network_repo/network_repo.dart';
import 'package:canbridge_clean/src/data/network_repo/network_repo_impl.dart';
import 'di.dart';

Future initializeNetworkDependencies() async {
  getIt.registerLazySingleton<NetworkHelper>(
    () => NetworkHelperImpl(),
  );
}
