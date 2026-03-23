import 'package:canbridge_clean/src/data/storage/storage_repo.dart';
import 'package:canbridge_clean/src/data/storage/storage_repo_impl.dart';
import 'package:canbridge_clean/src/domain/auth_repo/auth_repo.dart';
import 'package:canbridge_clean/src/domain/auth_repo/auth_repo_impl.dart';
import 'package:canbridge_clean/src/domain/gig_repo/gig_repo.dart';
import 'package:canbridge_clean/src/domain/gig_repo/gig_repo_impl.dart';
import 'package:canbridge_clean/src/domain/orders_repo/orders_repo.dart';
import 'package:canbridge_clean/src/domain/orders_repo/orders_repo_impl.dart';
import 'package:canbridge_clean/src/domain/service_details_repo/service_detail_repo.dart';
import 'package:canbridge_clean/src/domain/services_repo/services_repo.dart';
import 'package:canbridge_clean/src/domain/services_repo/services_repo_impl.dart';
import 'package:canbridge_clean/src/domain/chat_repo/chat_repo.dart';
import 'package:canbridge_clean/src/domain/chat_repo/chat_repo_impl.dart';
import 'package:canbridge_clean/src/presentation/screens/signup/signup.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/service_details_repo/service_detail_repo_impl.dart';
import 'di.dart';

late StorageRepo storage;

Future<void> initializeRepoDependencies() async {
  storage = StorageRepoImpl(
    sharedPreferences: await SharedPreferences.getInstance(),
  );
  Get.put(PasswordStrengthService());

  getIt.registerLazySingleton<AuthRepo>(
    () => AuthRepoImpl(
      servicesRepo: getIt(),
      networkHelper: getIt(),
      storage: storage,
    ),
  );
  getIt.registerLazySingleton<ServicesRepo>(
    () => ServicesRepoImpl(
      networkHelper: getIt(),
      storage: storage,
    ),
  );

  getIt.registerLazySingleton<GigRepo>(
    () => GigRepoImpl(
      networkHelper: getIt(),
      storage: storage,
    ),
  );
  getIt.registerLazySingleton<OrdersRepo>(
    () => OrdersRepoImpl(
      networkHelper: getIt(),
      storage: storage,
    ),
  );
  getIt.registerLazySingleton<ServiceDetailRepo>(
    () => ServiceDetailRepoImpl(
      networkHelper: getIt(),
      storage: storage,
    ),
  );
  getIt.registerLazySingleton<ChatRepo>(
    () => ChatRepoImpl(),
  );
}
