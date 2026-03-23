import 'package:canbridge_clean/src/presentation/bookings/detailsorder.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:canbridge_clean/src/presentation/widgets/full_screen_loader.dart';
import 'package:canbridge_clean/src/presentation/widgets/text_button.dart';
import 'package:canbridge_clean/src/presentation/widgets/text_field.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import '../../controllers/auth_controller.dart';
import '../../../../main.dart';
import 'package:dio/dio.dart';
import 'package:canbridge_clean/src/presentation/screens/login/login.dart';

class ForgotPasswordScreen extends StatefulWidget {
  static const routeName = "/Forgot-Password-Screen";
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final AuthController _auth = GetIt.I<AuthController>();

  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();

  int step = 1; // 1=email, 2=otp, 3=change password

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants().white,
      body: SafeArea(
        child: Obx(() => FullScreenLoader(
              isLoading: _auth.loginLoading.value,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: responsivePadding20,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            /// ---------- LOGO ----------
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.30,
                              child: Image.asset("assets/images/logo.png"),
                            ),
                            SizedBox(height: 20),

                            /// ---------- TITLE ----------
                            Text(
                              _getTitle(),
                              style: TextStyle(
                                color: ColorConstants().secondaryColor,
                                fontWeight: FontWeight.w600,
                                fontSize: responsiveFontSize18,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 25),

                            /// ---------- FORM CONTENT ----------
                            _buildStepContent(context),

                            SizedBox(height: 30),

                            /// ---------- BUTTON ----------
                            _buildButton(context),

                            if (step == 1) ...[
                              SizedBox(height: 15),
                              InkWell(
                                onTap: () => navigatorKey.currentState?.pop(),
                                child: Text(
                                  "Back to Login",
                                  style: TextStyle(
                                    color: ColorConstants().primaryColor,
                                    fontWeight: FontWeight.w500,
                                    fontSize: responsiveFontSize14,
                                  ),
                                ),
                              ),
                            ],

                            SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            )),
      ),
    );
  }

  // ---------- STEP TITLE ----------
  String _getTitle() {
    if (step == 1) return "Reset your password";
    if (step == 2) return "Enter OTP Verification";
    return "Set New Password";
  }

  // ---------- STEP BODY ----------
  Widget _buildStepContent(BuildContext context) {
    if (step == 1) return _emailStep(context);
    if (step == 2) return _otpStep(context);
    return _passwordStep(context);
  }

  // ---------- STEP 1 : ENTER EMAIL ----------
  Widget _emailStep(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(children: [
        TextFieldWidget(
          hintText: "Client@example.com",
          controller: emailController,
          isPassword: false,
          validationFunction: (value) {
            if (value == null || value.isEmpty) return 'Email is required';
            if (!value.contains("@")) return 'Invalid email';
            return null;
          },
          textInputType: TextInputType.emailAddress,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (v) {},
          maxLines: 1,
          borderCircular: 10,
          icon: Icon(Icons.email_outlined,
              color: ColorConstants().secondaryColor),
          showIcon: true,
          isEnabled: true,
          filledColor: ColorConstants().thirdColor,
        ),
      ]),
    );
  }

  // ---------- STEP 2 : ENTER OTP ----------
  Widget _otpStep(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(children: [
        TextFieldWidget(
          hintText: "Enter 6-digit OTP",
          controller: otpController,
          isPassword: false,
          validationFunction: (value) {
            if (value == null || value.isEmpty) return 'OTP required';
            if (value.length != 6) return 'Must be 6 digits';
            return null;
          },
          textInputType: TextInputType.number,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (v) {},
          maxLines: 1,
          borderCircular: 10,
          icon: Icon(Icons.verified, color: ColorConstants().secondaryColor),
          showIcon: true,
          isEnabled: true,
          filledColor: ColorConstants().thirdColor,
        ),
      ]),
    );
  }

  // ---------- STEP 3 : ENTER OLD + NEW PASSWORD ----------
  Widget _passwordStep(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextFieldWidget(
          hintText: "New Password",
          controller: oldPasswordController,
          isPassword: true,
          validationFunction: (value) {
            if (value == null || value.isEmpty) return 'Old password required';
            return null;
          },
          textInputType: TextInputType.text,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (v) {},
          maxLines: 1,
          borderCircular: 10,
          icon: Icon(Icons.lock_outline),
          showIcon: true,
          isEnabled: true,
          filledColor: ColorConstants().thirdColor,
        ),
        const SizedBox(height: 20),
        TextFieldWidget(
          hintText: "Confirm Password",
          controller: newPasswordController,
          isPassword: true,
          validationFunction: (value) {
            if (value == null || value.isEmpty) return 'New password required';
            /*  if (value == oldPasswordController.text)
              return 'New password cannot match old password';*/
            if (!_isStrongPassword(value)) return 'Weak password';
            return null;
          },
          textInputType: TextInputType.text,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (v) => setState(() {}),
          maxLines: 1,
          borderCircular: 10,
          icon: Icon(Icons.lock),
          showIcon: true,
          isEnabled: true,
          filledColor: ColorConstants().thirdColor,
        ),
        const SizedBox(height: 10),
        _buildPasswordStrengthBar(newPasswordController.text),
        const SizedBox(height: 10),
        _buildPasswordRules(newPasswordController.text),
      ]),
    );
  }

  // ---------- STRENGTH BAR ----------
  Widget _buildPasswordStrengthBar(String password) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SizedBox(width: 20),
        _bar(_getStrengthColor(password, 1)),
        const SizedBox(width: 4),
        _bar(_getStrengthColor(password, 2)),
        const SizedBox(width: 4),
        _bar(_getStrengthColor(password, 3)),
      ],
    );
  }

  Widget _bar(Color c) => Container(
        width: 60,
        height: 5,
        color: c,
      );

  int _strength(String p) {
    bool hasLetters = RegExp(r"[A-Za-z]").hasMatch(p);
    bool hasDigits = RegExp(r"[0-9]").hasMatch(p);
    bool hasSpecial = RegExp(r"[^A-Za-z0-9]").hasMatch(p);

    if (p.length >= 8 && hasLetters && hasDigits && hasSpecial) return 3;
    if (p.length >= 6 && hasLetters && hasDigits) return 2;
    if (p.length >= 4) return 1;
    return 0;
  }

  Color _getStrengthColor(String p, int bar) {
    int s = _strength(p);
    if (s >= bar) {
      if (s == 1) return Colors.orange;
      if (s == 2) return Colors.yellow;
      return Colors.green;
    }
    return Colors.grey;
  }

  // ---------- RULES ----------
  Widget _buildPasswordRules(String p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ruleItem(p.length >= 8, "At least 8 characters"),
        _ruleItem(RegExp(r"[A-Z]").hasMatch(p), "Contains uppercase letter"),
        _ruleItem(RegExp(r"[0-9]").hasMatch(p), "Contains a number"),
        _ruleItem(
            RegExp(r"[^A-Za-z0-9]").hasMatch(p), "Contains special character"),
      ],
    );
  }

  Widget _ruleItem(bool ok, String text) {
    return Row(children: [
      Icon(ok ? Icons.check_circle : Icons.circle_outlined,
          color: ok ? Colors.green : Colors.grey, size: 18),
      const SizedBox(width: 8),
      Text(text, style: TextStyle(fontSize: 14)),
    ]);
  }

  bool _isStrongPassword(String p) => _strength(p) == 3;

  // ---------- BUTTON ACTION ----------
  Widget _buildButton(BuildContext context) {
    return TextButtonWidget(
      buttonWidth: MediaQuery.of(context).size.width,
      onPressed: () async {
        FocusScope.of(context).unfocus();
        if (!_formKey.currentState!.validate()) return;

        _showLoadingDialog(); // Show your custom loader

        /// STEP 1 → SEND OTP TO EMAIL
        if (step == 1) {
          bool ok = await sendEmailReset();

          Navigator.pop(context); // close loader

          if (ok) {
            setState(() => step = 2);
          } else {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text("Failed to send OTP")));
          }
        }

        /// STEP 2 → VERIFY OTP
        else if (step == 2) {
          bool ok = await verifyOtp();

          Navigator.pop(context); // close loader

          if (ok) {
            setState(() => step = 3);
          } else {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text("Invalid OTP")));
          }
        }

        /// STEP 3 → RESET PASSWORD
        else if (step == 3) {
          bool ok = await resetPassword();

          Navigator.pop(context); // close loader

          if (ok) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Password changed successfully")),
            );

            navigatorKey.currentState?.pushNamedAndRemoveUntil(
              LoginScreen.routeName,
              (route) => false,
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Could not change password")),
            );
          }
        }
      },
      text: step == 1
          ? "Send OTP"
          : step == 2
              ? "Verify OTP"
              : "Change Password",
      fontSize: responsiveFontSize20,
      padding: responsivePadding15,
      hasShadow: false,
      isFilled: true,
      buttonColor: ColorConstants().primaryColor,
    );
  }

  Future<bool> sendEmailReset() async {
    Dio dio = Dio();
    try {
      final response = await dio.post(
        "https://canbridge.devarch-digital.com/api/customer/auth/request-password-reset",
        data: {"email": emailController.text.trim()},
      );
      print("📧 Send email response: ${response.data}");
      return response.statusCode == 200;
    } catch (e) {
      print("❌ sendEmailReset error: $e");
      return false;
    }
  }

  String resetToken = ""; // store reset token globally in the class

  Future<bool> verifyOtp() async {
    Dio dio = Dio();
    final url =
        "https://canbridge.devarch-digital.com/api/customer/auth/verify/reset-password";

    print("\n==================== 🔐 VERIFY OTP START ====================");
    print("➡️ URL: $url");
    print(
        "➡️ PAYLOAD: { email: ${emailController.text.trim()}, otp: ${otpController.text.trim()} }");
    print("==============================================================");

    try {
      final response = await dio.post(url, data: {
        "email": emailController.text.trim(),
        "otp": otpController.text.trim(),
      });

      print("📥 RESPONSE RAW: ${response.toString()}");
      print("📥 STATUS CODE: ${response.statusCode}");
      print("📥 DATA: ${response.data}");

      if (response.statusCode == 200) {
        // Extract reset_token from response
        resetToken = response.data["reset_token"] ?? "";

        print("🔑 RESET TOKEN EXTRACTED: $resetToken");

        print(
            "==================== 🔐 VERIFY OTP SUCCESS ===================\n");
        return true;
      } else {
        print("❌ VERIFY OTP FAILED");
        return false;
      }
    } catch (e, stack) {
      print("❌ ERROR verifyOtp:");
      print("❌ Exception: $e");
      print("❌ Stacktrace: $stack");

      if (e is DioError) {
        print("❌ DIO ERROR TYPE: ${e.type}");
        print("❌ MESSAGE: ${e.message}");
        print("❌ RESPONSE: ${e.response?.data}");
      }

      print("==================== 🔐 VERIFY OTP ERROR END ================\n");
      return false;
    }
  }

  Future<bool> resetPassword() async {
    Dio dio = Dio();
    final url =
        "https://canbridge.devarch-digital.com/api/customer/auth/reset-password";

    final oldPass = oldPasswordController.text.trim();
    final newPass = newPasswordController.text.trim();

    print(
        "\n==================== 🔄 RESET PASSWORD START ====================");
    print("➡️ URL: $url");
    print("➡️ TOKEN USED: $resetToken");
    print(
        "➡️ PAYLOAD: { password: $oldPass, password_confirmation: $newPass, reset_token: $resetToken }");
    print("==================================================================");

    try {
      final response = await dio.post(
        url,
        data: {
          "password": oldPass,
          "password_confirmation": newPass,
          // "reset_token": resetToken,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $resetToken",
            "Accept": "application/json",
          },
        ),
      );

      print("📥 RESPONSE RAW: ${response.toString()}");
      print("📥 STATUS CODE: ${response.statusCode}");
      print("📥 DATA: ${response.data}");

      final ok = response.statusCode == 200;

      print("🔄 RESULT: ${ok ? "SUCCESS ✅" : "FAILED ❌"}");
      print(
          "==================== 🔄 RESET PASSWORD END =====================\n");

      return ok;
    } catch (e, stack) {
      print("❌ ERROR resetPassword:");
      print("❌ Exception: $e");
      print("❌ Stacktrace: $stack");

      if (e is DioError) {
        print("❌ DIO ERROR TYPE: ${e.type}");
        print("❌ MESSAGE: ${e.message}");
        print("❌ RESPONSE: ${e.response?.data}");
        print("❌ STATUS CODE: ${e.response?.statusCode}");
      }

      print(
          "==================== 🔄 RESET PASSWORD ERROR END ===============\n");
      return false;
    }
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Center(
            child: BeautifulLoader(),
          ),
        );
      },
    );
  }
}
