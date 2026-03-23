import 'package:canbridge_clean/src/dependency_injection/di.dart';
import 'package:canbridge_clean/src/domain/service_details_repo/initalize.dart';
import 'package:canbridge_clean/src/presentation/screens/login/login.dart';
import 'package:canbridge_clean/src/presentation/screens/login/verifyemail.dart';
import 'package:canbridge_clean/src/presentation/screens/profile/widgets/otp_verification.dart';
import 'package:canbridge_clean/src/presentation/widgets/full_screen_loader.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get_it/get_it.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../../core/messages.dart';
import '../../controllers/auth_controller.dart';
import '../../provider/screen_provider.dart';
import '../../widgets/check_box.dart';
import '../../widgets/overlay_loading.dart';
import '../../widgets/svg_icon.dart';
import '../../widgets/text_button.dart';
import '../../widgets/text_field.dart';
import '../../widgets/toast.dart';

class SignUpScreen extends StatelessWidget {
  SignUpScreen({super.key});

  static const routeName = "/SignUp-Screen";
  final _formKey = GlobalKey<FormState>();
  final TextEditingController firstnameController = TextEditingController();
  final TextEditingController lastnameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  PhoneNumber initialNumber = PhoneNumber(isoCode: 'US');
  String fullPhoneNumber = ""; // store the full number for API

  final AuthController _authController = GetIt.I<AuthController>();
  final Messages _messages = Messages();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      backgroundColor: ColorConstants().white,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        title: const Text(
          "Create Account",
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: true,
        iconTheme:
            const IconThemeData(color: Colors.black), // Makes back button black
      ),
      body: SafeArea(
        child: Obx(
          () {
            return FullScreenLoader(
              isLoading: _authController.registerLoading.value,
              child: Stack(
                children: [
                  Padding(
                    padding: EdgeInsets.all(responsivePadding20),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(
                            height: 30,
                          ),
                          Form(
                              key: _formKey,
                              child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    TextFieldWidget(
                                      hintText: "First name",
                                      controller: firstnameController,
                                      isPassword: false,
                                      validationFunction: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Name is required';
                                        }
                                        return null;
                                      },
                                      textInputType: TextInputType.emailAddress,
                                      textFieldWidth:
                                          MediaQuery.of(context).size.width,
                                      onValueChange: (value) {},
                                      maxLines: 1,
                                      borderCircular: 10,
                                      icon: Icon(
                                        Icons.email_outlined,
                                        color: ColorConstants().primaryColor,
                                      ),
                                      showIcon: false,
                                      isEnabled: true,
                                      filledColor: ColorConstants().thirdColor,
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    TextFieldWidget(
                                      hintText: "Last name",
                                      controller: lastnameController,
                                      isPassword: false,
                                      validationFunction: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Name is required';
                                        }
                                        return null;
                                      },
                                      textInputType: TextInputType.emailAddress,
                                      textFieldWidth:
                                          MediaQuery.of(context).size.width,
                                      onValueChange: (value) {},
                                      maxLines: 1,
                                      borderCircular: 10,
                                      icon: Icon(
                                        Icons.email_outlined,
                                        color: ColorConstants().primaryColor,
                                      ),
                                      showIcon: false,
                                      isEnabled: true,
                                      filledColor: ColorConstants().thirdColor,
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    TextFieldWidget(
                                      hintText: "Email",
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
                                        return null;
                                      },
                                      textInputType: TextInputType.emailAddress,
                                      textFieldWidth:
                                          MediaQuery.of(context).size.width,
                                      onValueChange: (value) {},
                                      maxLines: 1,
                                      borderCircular: 10,
                                      icon: Icon(
                                        Icons.email_outlined,
                                        color: ColorConstants().primaryColor,
                                      ),
                                      showIcon: false,
                                      isEnabled: true,
                                      filledColor: ColorConstants().thirdColor,
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    InternationalPhoneNumberInput(
                                      onInputChanged: (PhoneNumber number) {
                                        fullPhoneNumber =
                                            number.phoneNumber ?? '';
                                        print(
                                            "📞 Full phone number: $fullPhoneNumber");
                                      },
                                      onInputValidated: (bool valid) {
                                        print("🔍 Is valid? $valid");
                                      },
                                      selectorConfig: SelectorConfig(
                                        selectorType:
                                            PhoneInputSelectorType.BOTTOM_SHEET,
                                        showFlags: true,
                                      ),
                                      ignoreBlank: false,
                                      autoValidateMode:
                                          AutovalidateMode.disabled,
                                      initialValue: initialNumber,
                                      textFieldController: phoneController,
                                      formatInput: false,
                                      keyboardType: TextInputType.phone,
                                      validator: (value) {
                                        return null;
                                      },
                                      inputDecoration: InputDecoration(
                                        hintText: 'Phone',
                                        filled: true,
                                        fillColor: ColorConstants().thirdColor,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: BorderSide.none,
                                        ),
                                        prefixIcon: Icon(Icons.phone,
                                            color:
                                                ColorConstants().primaryColor),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    TextFieldWidget(
                                      hintText: "Password",
                                      controller: passwordController,
                                      isPassword: true,
                                      validationFunction: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Password is required';
                                        } else if (value.length < 8) {
                                          return 'Password must have 8 characters';
                                        }
                                        return null;
                                      },
                                      textInputType: TextInputType.text,
                                      textFieldWidth:
                                          MediaQuery.of(context).size.width,
                                      onValueChange: (value) {
                                        final passwordService =
                                            Get.find<PasswordStrengthService>();
                                        passwordService.password.value =
                                            value ??
                                                ""; // update the observable
                                      },
                                      maxLines: 1,
                                      borderCircular: 10,
                                      icon: const Icon(Icons.password),
                                      showIcon: false,
                                      isEnabled: true,
                                      filledColor: ColorConstants().thirdColor,
                                    ),
                                    SizedBox(
                                      height: 5,
                                    ),
                                    Obx(() {
                                      final passwordService =
                                          Get.find<PasswordStrengthService>();
                                      return Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          SizedBox(width: 20),
                                          Container(
                                            width: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.15,
                                            height: 5,
                                            color: _getLineColor(
                                                passwordService.password.value,
                                                1),
                                          ),
                                          const SizedBox(width: 4),
                                          Container(
                                            width: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.15,
                                            height: 5,
                                            color: _getLineColor(
                                                passwordService.password.value,
                                                2),
                                          ),
                                          const SizedBox(width: 4),
                                          Container(
                                            width: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.15,
                                            height: 5,
                                            color: _getLineColor(
                                                passwordService.password.value,
                                                3),
                                          ),
                                        ],
                                      );
                                    }),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    TextFieldWidget(
                                      hintText: "Confirm Password",
                                      controller: confirmPasswordController,
                                      isPassword: true,
                                      validationFunction: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Confirm Password is required';
                                        } else if (value.length < 8) {
                                          return 'Confirm Password must have 8 characters';
                                        }
                                        return null;
                                      },
                                      textInputType: TextInputType.text,
                                      textFieldWidth:
                                          MediaQuery.of(context).size.width,
                                      onValueChange: (value) {},
                                      maxLines: 1,
                                      borderCircular: 10,
                                      icon: const Icon(Icons.password),
                                      showIcon: false,
                                      isEnabled: true,
                                      filledColor: ColorConstants().thirdColor,
                                    )
                                  ])),
                          const SizedBox(
                            height: 40,
                          ),
                          Consumer(builder: (context, ref, child) {
                            return TextButtonWidget(
                              buttonWidth: MediaQuery.of(context).size.width,
                              onPressed: () async {
                                FocusScope.of(context).unfocus();
                                print("clicked");
                                if (_authController.isChecked.value == false) {
                                  toastWidget(
                                    message: _messages.termsAndConditionError,
                                    isError: true,
                                  );
                                } else if (_formKey.currentState!.validate()) {
                                  await _authController.handleRegister(
                                      Context: context,
                                      email: emailController.text,
                                      firstname: firstnameController.text,
                                      lastname: lastnameController.text,
                                      password: passwordController.text,
                                      passwordConfirmation:
                                          confirmPasswordController.text,
                                      phoneNumber: fullPhoneNumber);
                                }
                                UserService().updateUserData();
                              },
                              text: 'Sign up',
                              fontSize: responsiveFontSize20,
                              padding: responsivePadding15,
                              hasShadow: true,
                              isFilled: true,
                              buttonColor: ColorConstants().primaryColor,
                            );
                          }),
                          const SizedBox(
                            height: 20,
                          ),
                          InkWell(
                            onTap: () {
                              navigatorKey.currentState?.pushReplacementNamed(
                                LoginScreen.routeName,
                              );
                            },
                            child: RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                style: TextStyle(
                                  color: ColorConstants().secondaryColor,
                                  fontWeight: FontWeight.w500,
                                  fontSize: responsiveFontSize14,
                                ),
                                children: const [
                                  TextSpan(
                                      text:
                                          "By creating an account, you agree to our "),
                                  TextSpan(
                                    text: "Privacy policy",
                                    style: TextStyle(color: Colors.blue),
                                  ),
                                  TextSpan(text: " and "),
                                  TextSpan(
                                    text: "Terms of use",
                                    style: TextStyle(color: Colors.blue),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 15,
                          ),
                          Consumer(builder: (context, ref, _) {
                            return ImageIconWidget(
                              onPressedFunction: () async {
                                final screenNotifier =
                                    ref.watch(screenNotifierProvider.notifier);
                                screenNotifier.updateLoading(isLoading: true);
                                await _authController.handleGoogleSignIn();
                                screenNotifier.updateLoading(isLoading: false);
                              },
                              imagePath:
                                  "assets/images/9baefbe8f8feffab0fe67682e140e1b1.png",
                              text: "Sign-Up with Google",
                            );
                          }),
                          const SizedBox(
                            height: 30,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ));
  }

  Color _getLineColor(String password, int lineNumber) {
    int strength = _calculatePasswordStrength(password);

    if (strength == 0) {
      return _getWeakPasswordColor(lineNumber);
    } else if (strength == 1) {
      return _getMediumPasswordColor(lineNumber);
    } else {
      return _getStrongPasswordColor(lineNumber);
    }
  }

  int _calculatePasswordStrength(String password) {
    if (password.length >= 8 &&
        RegExp(r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{8,}$').hasMatch(password)) {
      return 2;
    } else if (password.length >= 6) {
      return 1;
    }
    return 0;
  }

  Color _getWeakPasswordColor(int lineNumber) {
    if (lineNumber == 1) return Colors.yellow;
    return Colors.grey;
  }

  Color _getMediumPasswordColor(int lineNumber) {
    if (lineNumber == 1 || lineNumber == 2) return Colors.orange;
    return Colors.grey;
  }

  Color _getStrongPasswordColor(int lineNumber) {
    return Colors.green;
  }
}

class PasswordStrengthService extends GetxService {
  var password = ''.obs;

  void updatePassword(String newPassword) {
    password.value = newPassword;
  }

  int calculateStrength() {
    final _password = password.value;
    if (_password.length >= 8 &&
        RegExp(r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{8,}$').hasMatch(_password)) {
      return 2;
    } else if (_password.length >= 6) {
      return 1;
    }
    return 0;
  }
}
