import 'package:canbridge_clean/src/domain/service_details_repo/initalize.dart';
import 'package:canbridge_clean/src/presentation/controllers/auth_controller.dart';
import 'package:canbridge_clean/src/presentation/controllers/common_controller.dart';
import 'package:canbridge_clean/src/presentation/screens/login/login.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../../routes/Nvigation.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final CommonController _commonController = GetIt.I<CommonController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      initialize();
    });
  }

  Future<void> initialize() async {
    try {
      await _commonController.handleInitialSetting();

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("tokenClient");
      final storedEmail = prefs.getString("stored_email");
      final storedPassword = prefs.getString("stored_password");
      final AuthController _userController = GetIt.I<AuthController>();

      // Check if we have a valid token first (faster path)
      if (token != null && token.isNotEmpty) {
        // Try to auto-login with stored credentials if available
        if (storedEmail != null && storedPassword != null) {
          bool success = await _userController.handleLogin(
            email: storedEmail,
            password: storedPassword,
          );
          
          if (!success) {
            // Auto-login failed, but we have a token - try to validate it
            // by fetching user data or just proceed with existing token
            await _tryRestoreSession(_userController);
          }
        } else {
          // No stored credentials but have token - restore session
          await _tryRestoreSession(_userController);
        }
      } else if (storedEmail != null && storedPassword != null) {
        // No token but have credentials - try to login
        bool success = await _userController.handleLogin(
          email: storedEmail,
          password: storedPassword,
        );
        
        if (!success) {
          navigatorKey.currentState?.pushReplacementNamed(LoginScreen.routeName);
        }
      } else {
        // No token, no credentials - go to login
        navigatorKey.currentState?.pushReplacementNamed(LoginScreen.routeName);
      }
    } catch (e) {
      navigatorKey.currentState?.pushReplacementNamed(LoginScreen.routeName);
    }
  }

  Future<void> _tryRestoreSession(AuthController controller) async {
    try {
      // Fetch fresh data to validate token
      await controller.homeController.handleGetGigs();
      navigatorKey.currentState?.pushReplacementNamed(BottomNavWrapper.routeName);
    } catch (e) {
      // Token invalid or expired
      navigatorKey.currentState?.pushReplacementNamed(LoginScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    constants.updateResponsiveVariables(context);
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: ColorConstants().screenColor,
      body: Container(
        padding: EdgeInsets.all(20),
        color: ColorConstants().screenColor,
        alignment: Alignment.center,
        child: Column(
          children: [
            const Spacer(),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.7,
              child: Image.asset("assets/images/logo.png"),
            ),
            const Spacer(),
            SizedBox(
              child: CircularProgressIndicator(
                color: ColorConstants().primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
