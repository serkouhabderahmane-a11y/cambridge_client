import 'package:canbridge_clean/src/domain/auth_repo/auth_repo.dart';
import 'package:canbridge_clean/src/domain/gig_repo/gig_repo.dart';
import 'package:canbridge_clean/src/domain/orders_repo/orders_repo.dart';
import 'package:canbridge_clean/src/domain/services_repo/services_repo.dart';
import 'package:canbridge_clean/src/domain/chat_repo/chat_repo.dart';
import 'package:canbridge_clean/src/presentation/controllers/common_controller.dart';
import 'package:canbridge_clean/src/presentation/screens/home/home_controller.dart';
import 'package:canbridge_clean/src/presentation/controllers/location_controller.dart';
import 'package:canbridge_clean/src/presentation/controllers/auth_controller.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/order_history_controller.dart';
import 'package:canbridge_clean/src/presentation/controllers/chat_controller.dart';
import 'package:canbridge_clean/src/presentation/controllers/chat_contacts_controller.dart';

import '../presentation/screens/order_history/orders_controller.dart';
import '../presentation/screens/profile/profile_controller.dart';
import 'di.dart';

Future initializeControllers() async {
  await initializeCommonController();
  await initializeUserController();
  await initializeLocationController();
  await initializeGigController();
  await initializeOrderHistoryController();
  await initializeProfileController();
  await initializeOrdersController();
  initializeChatController();
}

Future initializeCommonController() async {
  getIt.registerLazySingleton<CommonController>(
    () => CommonController(
      servicesRepo: getIt<ServicesRepo>(),
    ),
  );
}

Future initializeLocationController() async {
  getIt.registerLazySingleton<LocationController>(
    () => LocationController(
      servicesRepo: getIt<ServicesRepo>(),
    ),
  );
}

Future initializeUserController() async {
  getIt.registerLazySingleton<AuthController>(
    () => AuthController(
      authRepo: getIt<AuthRepo>(),
    ),
  );
}

Future initializeProfileController() async {
  getIt.registerLazySingleton<ProfileController>(
    () => ProfileController(
      authRepo: getIt<AuthRepo>(),
    ),
  );
}

Future initializeGigController() async {
  getIt.registerLazySingleton<HomeController>(
    () => HomeController(
      gigRepo: getIt<GigRepo>(),
    ),
  );
}

Future initializeOrderHistoryController() async {
  getIt.registerLazySingleton<OrderHistoryController>(
    () => OrderHistoryController(
      ordersRepo: getIt<OrdersRepo>(),
    ),
  );
}

Future initializeOrdersController() async {
  getIt.registerLazySingleton<OrdersController>(
    () => OrdersController(
      ordersRepo: getIt<OrdersRepo>(),
    ),
  );
}

void initializeChatController() {
  getIt.registerFactory<ChatController>(
    () => ChatController(
      chatRepo: getIt<ChatRepo>(),
    ),
  );
  getIt.registerLazySingleton<ChatContactsController>(
    () => ChatContactsController(
      chatRepo: getIt<ChatRepo>(),
    ),
  );
}
