import 'package:canbridge_clean/src/domain/service_details_repo/initalize.dart';
import 'package:canbridge_clean/src/presentation/screens/login/forgot_password.dart';
import 'package:canbridge_clean/src/presentation/screens/signup/signup.dart';
import 'package:canbridge_clean/src/presentation/widgets/full_screen_loader.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter/foundation.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../controllers/auth_controller.dart';
import '../../provider/screen_provider.dart';
import '../../widgets/svg_icon.dart';
import '../../widgets/text_button.dart';
import '../../widgets/text_field.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = "/Login-Screen";

  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final AuthController _userController = GetIt.I<AuthController>();

  @override
  void initState() {
    super.initState();
    if (kDebugMode) {
      emailController.text = "trisepski@gmail.com";
      passwordController.text = "password";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants().white,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Obx(
          () {
            return FullScreenLoader(
              isLoading: _userController.loginLoading.value,
              child: Stack(
                children: [
                  /* Positioned(
                      right: 0,
                      child: Image.asset("assets/images/upper frame.png")),
                  Positioned(
                      bottom: 0,
                      left: 0,
                      child: Image.asset("assets/images/lower frame.png")),*/
                  Padding(
                    padding: EdgeInsets.all(responsivePadding20),
                    child: Column(
                      children: [
                        const Spacer(
                          flex: 2,
                        ),
                        SizedBox(
                            width: MediaQuery.of(context).size.width * 0.5,
                            child: Image.asset("assets/images/logo.png")),
                        const Spacer(
                          flex: 1,
                        ),
                        Text(
                          "We help you bridge your way in Canada",
                          style: TextStyle(
                            color: ColorConstants().secondaryColor,
                            fontWeight: FontWeight.w500,
                            fontSize: responsiveFontSize15,
                          ),
                        ),
                        const Spacer(
                          flex: 2,
                        ),
                        // Error Banner
                        Obx(() {
                          if (_userController.loginErrorMessage.value.isNotEmpty) {
                            return Container(
                              width: MediaQuery.of(context).size.width,
                              margin: const EdgeInsets.only(bottom: 20),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.red.shade200,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    color: Colors.red.shade700,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _userController.loginErrorMessage.value,
                                      style: TextStyle(
                                        color: Colors.red.shade700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _userController.clearErrors,
                                    child: Icon(
                                      Icons.close,
                                      color: Colors.red.shade700,
                                      size: 18,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        }),
                        Form(
                          key: _formKey,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Obx(() {
                                final emailErrors = _userController.getFieldErrors('email');
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextFieldWidget(
                                      hintText: "Client@exemple.com",
                                      controller: emailController,
                                      isPassword: false,
                                      validationFunction: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Email is required';
                                        } else if (value.length < 8) {
                                          return 'Email must have 8 characters';
                                        } else if (!value.contains("@") ||
                                            !value.contains(".com")) {
                                          return 'Please enter correct email';
                                        }
                                        // Check for server-side validation errors
                                        if (emailErrors != null && emailErrors.isNotEmpty) {
                                          return emailErrors.first;
                                        }
                                        return null;
                                      },
                                      textInputType: TextInputType.emailAddress,
                                      textFieldWidth:
                                          MediaQuery.of(context).size.width,
                                      onValueChange: (value) {
                                        // Clear field errors when user starts typing
                                        if (_userController.fieldErrors.value != null) {
                                          _userController.clearErrors();
                                        }
                                      },
                                      maxLines: 1,
                                      borderCircular: 10,
                                      icon: Icon(
                                        Icons.email_outlined,
                                        color: ColorConstants().secondaryColor,
                                      ),
                                      showIcon: true,
                                      isEnabled: true,
                                      filledColor: ColorConstants().thirdColor,
                                    ),
                                    if (emailErrors != null && emailErrors.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4, left: 12),
                                        child: Text(
                                          emailErrors.first,
                                          style: TextStyle(
                                            color: Colors.red.shade700,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              }),
                              const SizedBox(
                                height: 20,
                              ),
                              Obx(() {
                                final passwordErrors = _userController.getFieldErrors('password');
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextFieldWidget(
                                      hintText: "******",
                                      controller: passwordController,
                                      isPassword: true,
                                      validationFunction: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Password is required';
                                        } else if (value.length < 8) {
                                          return 'Password must have 8 characters';
                                        }
                                        // Check for server-side validation errors
                                        if (passwordErrors != null && passwordErrors.isNotEmpty) {
                                          return passwordErrors.first;
                                        }
                                        return null;
                                      },
                                      textInputType: TextInputType.text,
                                      textFieldWidth:
                                          MediaQuery.of(context).size.width,
                                      onValueChange: (value) {
                                        // Clear field errors when user starts typing
                                        if (_userController.fieldErrors.value != null) {
                                          _userController.clearErrors();
                                        }
                                      },
                                      maxLines: 1,
                                      borderCircular: 10,
                                      icon: const Icon(Icons.password),
                                      showIcon: true,
                                      isEnabled: true,
                                      filledColor: ColorConstants().thirdColor,
                                    ),
                                    if (passwordErrors != null && passwordErrors.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4, left: 12),
                                        child: Text(
                                          passwordErrors.first,
                                          style: TextStyle(
                                            color: Colors.red.shade700,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              }),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 15,
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        ForgotPasswordScreen()),
                              );
                            },
                            child: Text(
                              "Forgot password",
                              style: TextStyle(
                                color: ColorConstants().primaryColor,
                                fontWeight: FontWeight.w500,
                                fontSize: responsiveFontSize14,
                              ),
                            ),
                          ),
                        ),

                        // const SizedBox(
                        //   height: 30,
                        // ),
                        // Align(
                        //   alignment: Alignment.centerRight,
                        //   child: Text(
                        //     "Forget your password",
                        //     style: TextStyle(
                        //         color: ColorConstants().primaryColor,
                        //         fontWeight: FontWeight.w500,
                        //         fontSize: responsiveFontSize13),
                        //   ),
                        // ),
                        const SizedBox(
                          height: 30,
                        ),
                        Consumer(builder: (context, ref, child) {
                          return TextButtonWidget(
                            buttonWidth: MediaQuery.of(context).size.width,
                            onPressed: () async {
                              FocusScope.of(context).unfocus();
                              _userController.clearErrors();
                              if (_formKey.currentState!.validate()) {
                                final success = await _userController.handleLogin(
                                  email: emailController.text,
                                  password: passwordController.text,
                                );
                                if (success) {
                                  UserService().updateUserData();
                                }
                              }
                            },
                            text: 'Login',
                            fontSize: responsiveFontSize20,
                            padding: responsivePadding15,
                            hasShadow: false,
                            isFilled: true,
                            buttonColor: ColorConstants().primaryColor,
                          );
                        }),
                        const SizedBox(
                          height: 30,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: () {
                                navigatorKey.currentState?.pushReplacementNamed(
                                    SignUpScreen.routeName);
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(0),
                                child: Text(
                                  "You don’t have an account yet?",
                                  style: TextStyle(
                                      color: ColorConstants().secondaryColor,
                                      fontWeight: FontWeight.w500,
                                      fontSize: responsiveFontSize14),
                                ),
                              ),
                            ),
                            InkWell(
                                onTap: () {
                                  navigatorKey.currentState
                                      ?.pushNamed(SignUpScreen.routeName);
                                },
                                child: Text(
                                  " Click-here",
                                  style: TextStyle(
                                      color: ColorConstants().primaryColor,
                                      fontWeight: FontWeight.w500,
                                      fontSize: responsiveFontSize14),
                                )),
                          ],
                        ),

                        const SizedBox(
                          height: 30,
                        ),
                        const Divider(
                          thickness: 0.5,
                          color: Colors.grey,
                        ),
                        const SizedBox(
                          height: 10,
                        ),

                        Consumer(builder: (context, ref, _) {
                          return ImageIconWidget(
                            onPressedFunction: () async {
                              final screenNotifier =
                                  ref.watch(screenNotifierProvider.notifier);
                              screenNotifier.updateLoading(isLoading: true);
                              await _userController.handleGoogleSignIn();
                              // Note: Navigation is handled inside handleGoogleSignIn on success
                              // Only turn off loading if it failed (success navigates away)
                              if (navigatorKey.currentState?.canPop() ?? false) {
                                screenNotifier.updateLoading(isLoading: false);
                              }
                            },
                            imagePath:
                                "assets/images/9baefbe8f8feffab0fe67682e140e1b1.png",
                            text: "Sign-In with Google",
                          );
                        }),
                        const Spacer(
                          flex: 2,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
