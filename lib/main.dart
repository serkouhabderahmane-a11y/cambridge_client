import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/dependency_injection/di.dart';
import 'package:canbridge_clean/src/presentation/bookings/bookoverview.dart';
import 'package:canbridge_clean/src/presentation/screens/chat/chat.dart';
import 'package:canbridge_clean/src/presentation/screens/chat_contacts/chat_contacts.dart';
import 'package:canbridge_clean/src/presentation/screens/current_order/current_order.dart';
import 'package:canbridge_clean/src/presentation/screens/edit_profile/edit_profile.dart';
import 'package:canbridge_clean/src/presentation/screens/home/home.dart';
import 'package:canbridge_clean/src/presentation/screens/login/login.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/order_encours.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/order_history.dart';
import 'package:canbridge_clean/src/presentation/screens/profile/profile.dart';
import 'package:canbridge_clean/src/presentation/screens/proof_for_milestone/proof_for_milestone.dart';
import 'package:canbridge_clean/src/presentation/screens/review/review.dart';
import 'package:canbridge_clean/src/presentation/screens/signup/signup.dart';
import 'package:canbridge_clean/src/presentation/screens/splash/splash.dart';
import 'package:canbridge_clean/src/presentation/screens/travel_service/travel_service.dart';
import 'package:canbridge_clean/src/routes/Nvigation.dart';
import 'package:canbridge_clean/src/routes/custom_page_route.dart';
import 'package:canbridge_clean/src/presentation/controllers/auth_controller.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

Constants constants = Constants();

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Background notification received: ${message.notification?.title}");
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await initializeDependencies();
  await _initializeStripe();
  await _setupFirebaseMessaging();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const ProviderScope(child: MyApp()));
}

Future<void> _initializeStripe() async {
  Stripe.publishableKey = 'pk_test_aL6Ou797S34qkuVGYLvSIEAF000IcuYk2z';
  Stripe.merchantIdentifier = 'any string works';

  await Stripe.instance.applySettings();
}

Future<void> _setupFirebaseMessaging() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    print('User granted permission for notifications');
  } else {
    print('User denied notification permissions');
  }

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print("Foreground notification received: ${message.notification?.title}");

    Fluttertoast.showToast(
      msg: message.notification?.title ?? "New Notification",
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.TOP,
      backgroundColor: Colors.black87,
      textColor: Colors.white,
      fontSize: responsiveFontSize15,
    );
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print("Notification opened: ${message.notification?.title}");
  });

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("tokenClient");
      final storedEmail = prefs.getString("stored_email");
      final storedPassword = prefs.getString("stored_password");

      if (token != null && token.isNotEmpty && storedEmail != null && storedPassword != null) {
        final authController = getIt<AuthController>();
        
        final currentRoute = navigatorKey.currentState?.runtimeType.toString();
        if (currentRoute != 'MaterialPageRoute<dynamic>' && 
            currentRoute != 'CustomPageRoute<dynamic>') {
          return;
        }

        bool success = await authController.handleLogin(
          email: storedEmail,
          password: storedPassword,
        );
        if (success) {
          navigatorKey.currentState?.pushReplacementNamed(BottomNavWrapper.routeName);
        }
      } else {
        final tokenOnly = prefs.getString("tokenClient");
        if (tokenOnly != null && tokenOnly.isNotEmpty) {
          final authController = getIt<AuthController>();
          try {
            await authController.homeController.handleGetGigs();
            navigatorKey.currentState?.pushReplacementNamed(BottomNavWrapper.routeName);
          } catch (e) {
            // Token invalid
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Canbridge',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      initialRoute: "/",
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return CustomPageRoute(child: const SplashScreen());
          case LoginScreen.routeName:
            return CustomPageRoute(child: LoginScreen());
          case SignUpScreen.routeName:
            return CustomPageRoute(child: SignUpScreen());
          case HomeScreen.routeName:
            return CustomPageRoute(child: HomeScreen());
          case BottomNavWrapper.routeName:
            final args = settings.arguments as Map<String, dynamic>?;

            final initialIndex = args?['initialIndex'] as int? ?? 0;

            return CustomPageRoute(
              child: BottomNavWrapper(initialIndex: initialIndex),
            );

          case ProfileScreen.routeName:
            return CustomPageRoute(child: const ProfileScreen());
          /*case ProfileServicesScreen.routeName:
            return CustomPageRoute(child: const ProfileServicesScreen());*/
          case TravelServiceScreen.routeName:
            final args = settings.arguments as Map<String, dynamic>?;
            return CustomPageRoute(
              child: TravelServiceScreen(
                id: args?['id'] ?? 0,
              ),
            );
          case ChatScreen.routeName:
            return CustomPageRoute(child: const ChatScreen());
          case ChatContactsScreen.routeName:
            return CustomPageRoute(child: const ChatContactsScreen());
          case EditProfileScreen.routeName:
            return CustomPageRoute(child: EditProfileScreen());
          case OrderHistoryScreen.routeName:
            return CustomPageRoute(child: const OrderHistoryScreen());
          case OrderHistoryEncoursScreen.routeName:
            return CustomPageRoute(
                child: OrderHistoryEncoursScreen(
              his: false,
            ));
          case CurrentOrderScreen.routeName:
            return CustomPageRoute(child: const CurrentOrderScreen());
          case ProofForMilestoneScreen.routeName:
            final args = settings.arguments as Map<String, dynamic>?;
            return CustomPageRoute(
              child: ProofForMilestoneScreen(
                subServices: args?['subServices'],
              ),
            );
          /* case ReviewScreen.routeName:
            return CustomPageRoute(child: ReviewScreen());*/
          default:
            return null;
        }
      },
      theme: ThemeData(
        useMaterial3: false, // Disable Material 3 to revert to Material 2
        colorScheme: ColorScheme.light(
          primary: ColorConstants().primaryColor, // Header background color
          onPrimary: Colors.white, // Header text color
          onSurface: Colors.black, // Body text color
        ),
        dialogBackgroundColor: Colors.white,
      ),
      /*  builder: (context, child) {
        return Overlay(
          initialEntries: [
            OverlayEntry(builder: (context) => child!),
          ],
        );
      },*/
    );
  }
}
