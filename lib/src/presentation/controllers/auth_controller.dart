import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/core/LocalStorageHandler.dart';
import 'package:canbridge_clean/src/data/models/login_response_model.dart';
import 'package:canbridge_clean/src/data/models/register_response_model.dart';
import 'package:canbridge_clean/src/dependency_injection/di.dart';
import 'package:canbridge_clean/src/domain/auth_repo/auth_repo.dart';
import 'package:canbridge_clean/src/domain/service_details_repo/initalize.dart';
import 'package:canbridge_clean/src/presentation/screens/home/home_controller.dart';
import 'package:canbridge_clean/src/presentation/screens/login/login.dart';
import 'package:canbridge_clean/src/presentation/screens/login/verifyemail.dart';
import 'package:canbridge_clean/src/presentation/screens/profile/widgets/otp_verification.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_clean/src/routes/Nvigation.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  final AuthRepo authRepo;

  AuthController({
    required this.authRepo,
  });

  Rx<bool> isChecked = true.obs;
  Rx<bool> registerLoading = false.obs;
  Rx<bool> loginLoading = false.obs;
  Rx<LoginResponseModel> loginResponseModel = LoginResponseModel().obs;
  Rx<RegisterResponseModel> registerResponseModel = RegisterResponseModel().obs;
  Rx<String> loginErrorMessage = ''.obs;
  Rx<Map<String, List<String>>?> fieldErrors = Rx<Map<String, List<String>>?>(null);
  final Rx<TextEditingController> firstNameController =
      TextEditingController().obs;
  final Rx<TextEditingController> lastNameController =
      TextEditingController().obs;
  final HomeController homeController = Get.put(
    HomeController(
      gigRepo: getIt(),
    ),
  );

  void clearErrors() {
    loginErrorMessage.value = '';
    fieldErrors.value = null;
  }

  List<String>? getFieldErrors(String fieldName) {
    return fieldErrors.value?[fieldName];
  }

  Future<bool> handleLogin({
    required String email,
    required String password,
  }) async {
    clearErrors();
    loginLoading.value = true;
    final response = await authRepo.login(
      email: email,
      password: password,
    );
    print(response);
    return response.fold(
      (success) async {
        final SharedPreferences prefs = await SharedPreferences.getInstance();

        await prefs.setString("stored_email", email);
        await prefs.setString("stored_password", password);
        SharedPreferencesHelper().saveLoginResponseToSharedPreferences(success);
        loginResponseModel.value = success;
        
        toastWidget(
          isError: false,
          message: "Login successful! Welcome back",
        );
        
        String? fcmToken = await FirebaseMessaging.instance.getToken();
        if (fcmToken != null) {
          await UserService().sendFcmToken(fcmToken);
        }
        await homeController.handleGetGigs();
        navigatorKey.currentState
            ?.pushReplacementNamed(BottomNavWrapper.routeName);
        loginLoading.value = false;
        return true;
      },
      (failure) {
        loginLoading.value = false;
        
        final errorMessage = failure.message.toLowerCase();
        if (errorMessage.contains('invalid') || 
            errorMessage.contains('credential') ||
            errorMessage.contains('password') ||
            errorMessage.contains('email') ||
            errorMessage.contains('auth')) {
          loginErrorMessage.value = 'Wrong credentials. Please check your email and password.';
        } else {
          loginErrorMessage.value = failure.message;
        }
        
        // Extract field-specific errors if available
        if (failure.hasValidationErrors && failure.errors != null) {
          final errors = <String, List<String>>{};
          failure.errors!.forEach((key, value) {
            if (value is List) {
              errors[key] = value.cast<String>();
            } else if (value is String) {
              errors[key] = [value];
            }
          });
          fieldErrors.value = errors;
        }
        
        print(failure.message);
        toastWidget(
          isError: true,
          message: loginErrorMessage.value,
        );
        return false;
      },
    );
  }

  Future handleRegister({
    required String firstname,
    required String lastname,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String phoneNumber,
    required BuildContext Context,
  }) async {
    try {
      registerLoading.value = true;
      final response = await authRepo.register(
        firstname: firstname,
        lastname: lastname,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
        phoneNumber: phoneNumber,
      );
      return response.fold(
        (success) async {
          final SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString("stored_email", email);
          await prefs.setString("stored_password", password);
          
          SharedPreferencesHelper()
              .saveRegisterResponseToSharedPreferences(success);
          registerResponseModel.value = success;
          registerLoading.value = false;
          await homeController.handleGetGigs();
          toastWidget(
            isError: false,
            message: "Account created successfully! Welcome to CanBridge",
          );String? fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        await UserService().sendFcmToken(fcmToken);
      }
          Navigator.push(
            Context,
            MaterialPageRoute(
              builder: (context) => EnterCodeScreen(
                onConfirm: (number) {
                  print("aaaaaaaaaaaaaaaaaaa");
                },
              ),
            ),
          );
        },
        (r) {
          registerLoading.value = false;
          final errorMessage = r.message.toLowerCase();
          String displayMessage;
          
          if (errorMessage.contains('email') || errorMessage.contains('already')) {
            displayMessage = 'Email already registered. Please use a different email.';
          } else if (errorMessage.contains('phone')) {
            displayMessage = 'Phone number already registered.';
          } else {
            displayMessage = r.message;
          }
          
          toastWidget(
            isError: true,
            message: displayMessage,
          );
        },
      );
    } catch (e) {
      registerLoading.value = false;
      toastWidget(
        isError: true,
        message: "Something went wrong",
      );
    }
  }

  Future handleLogout() async {
    homeController.servicesLoading.value = true;
    final response = await authRepo.logout();
    return response.fold(
      (success) {
        homeController.servicesLoading.value = false;
        navigatorKey.currentState?.pushNamedAndRemoveUntil(
          LoginScreen.routeName,
          (route) => false,
        );
      },
      (r) {
        homeController.servicesLoading.value = false;
        return Right(
          navigatorKey.currentState?.pushNamedAndRemoveUntil(
            LoginScreen.routeName,
            (route) => false,
          ),
        );
      },
    );
  }

  Future<bool> handleGoogleSignIn() async {
    clearErrors();
    try {
      final response = await authRepo.googleSignIp();
      return response.fold(
        (success) async {
          await homeController.handleGetGigs();
          navigatorKey.currentState
              ?.pushReplacementNamed(BottomNavWrapper.routeName);
          return true;
        },
        (failure) {
          loginErrorMessage.value = failure.message;
          toastWidget(
            isError: true,
            message: failure.message,
          );
          return false;
        },
      );
    } catch (e) {
      loginErrorMessage.value = "Google Sign-In failed. Please try again.";
      toastWidget(
        isError: true,
        message: "Google Sign-In failed. Please try again.",
      );
      return false;
    }
  }
}
