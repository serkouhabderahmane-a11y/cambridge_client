import 'dart:convert';

import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_clean/src/routes/Nvigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class EnterCodeScreen extends StatefulWidget {
  final void Function(String code) onConfirm;

  const EnterCodeScreen({
    super.key,
    required this.onConfirm,
  });

  @override
  _EnterCodeScreenState createState() => _EnterCodeScreenState();
}

class _EnterCodeScreenState extends State<EnterCodeScreen> {
  String _enteredCode = "";
  bool isLoading = false;
  String? errorText;

  Future<void> _verifyCode() async {
    setState(() {
      isLoading = true;
      errorText = null;
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString("email");
    final String otp = _enteredCode;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("tokenClient") ?? "";
      print("Token in verify email: $token");
      final response = await http.post(
        Uri.parse(
            'https://canbridge.devarch-digital.com/api/customer/auth/verify/email'), // replace with real URL
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token", // send token here
        },
        body: {
          //  "email": email,
          "otp": otp,
        },
      );
      print(token);
      print(otp);
      print(response.body);
      if (response.statusCode == 200) {
        toastWidget(message: "Verification sucessfull", isError: false);
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const BottomNavWrapper()),
          (route) => false,
        );
        widget.onConfirm(otp);
      } else {
        // Try to read API error message
        String message = "Verification failed.";
        try {
          final Map<String, dynamic> data = jsonDecode(response.body);
          if (data.containsKey('message')) {
            message = data['message'].toString();
          } else if (data.containsKey('error')) {
            message = data['error'].toString();
          }
        } catch (e) {
          // If body is not valid JSON, do nothing — fallback to default message
        }

        toastWidget(message: message, isError: true);
        setState(() {
          errorText = message;
        });
      }
    } catch (e) {
      final message = "An error occurred. Please try again.";
      toastWidget(message: message, isError: true);
      setState(() {
        errorText = message;
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _sendCode() async {
    setState(() {
      isLoading = true;
      errorText = null;
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString("email");
    final String otp = _enteredCode;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("tokenClient") ?? "";
      final response = await http.post(
        Uri.parse(
            'https://canbridge.devarch-digital.com/api/customer/auth/resend/email-verification-otp'), // replace with real URL
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token", // send token here
        },
        /*   body: {
          "email": email,
          "otp": otp,
        },*/
      );
      print(response.body);
      if (response.statusCode == 200) {
        toastWidget(
            message: "Email verification OTP has been sent to your email",
            isError: false);
        widget.onConfirm(otp);
      } else {
        // Try to read API error message
        String message = "Failed to resend otp";
        try {
          final Map<String, dynamic> data = jsonDecode(response.body);
          if (data.containsKey('message')) {
            message = data['message'].toString();
          } else if (data.containsKey('error')) {
            message = data['error'].toString();
          }
        } catch (e) {
          // If body is not valid JSON, do nothing — fallback to default message
        }

        toastWidget(message: message, isError: true);
        setState(() {
          errorText = message;
        });
      }
    } catch (e) {
      final message = "An error occurred. Please try again.";
      toastWidget(message: message, isError: true);
      setState(() {
        errorText = message;
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title:
              const Text('Enter code', style: TextStyle(color: Colors.black)),
          backgroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
          leading: const BackButton(color: Colors.black),
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        body: SingleChildScrollView(
          // <== Make everything scrollable
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context)
                  .size
                  .height, // Take at least full screen height
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 48),
                  /*const Text(
                'Enter code',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),*/

                  Image.asset(
                    "assets/images/Calque_1.png", // Replace with your image path
                    width: 64, // Adjust size as needed
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Check your email',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Enter the 6 digits code we just sent you by email\n to confirm your account.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 48),
                  PinCodeTextField(
                    length: 6,
                    obscureText: false,
                    animationType: AnimationType.fade,
                    keyboardType: TextInputType.number,
                    pinTheme: PinTheme(
                      shape: PinCodeFieldShape.circle,
                      fieldHeight: 50,
                      fieldWidth: 50,
                      activeColor: Colors.grey,
                      inactiveColor: Colors.grey,
                      selectedColor: Colors.blue,
                      // Add static spacing
                      inactiveFillColor: Colors.white,
                      selectedFillColor: Colors.white,
                      activeFillColor: Colors.white,
                    ),
                    animationDuration: const Duration(milliseconds: 300),
                    backgroundColor: Colors.white,
                    enableActiveFill: false,
                    onChanged: (value) {
                      setState(() {
                        _enteredCode = value;
                      });
                    },
                    appContext: context,
                    // This is the key for spacing
                    mainAxisAlignment:
                        MainAxisAlignment.spaceEvenly, // evenly spaced
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      _sendCode();
                    },
                    child: Text(
                      'Resend code',
                      style: TextStyle(
                        color: ColorConstants().primaryColor,
                        decoration: TextDecoration.underline,
                        decorationColor: ColorConstants()
                            .primaryColor, // underline same color
                        decorationThickness:
                            1.5, // a bit thicker = more visible
                        height: 1.5, // space between text and underline
                      ),
                    ),
                  ),
                  const SizedBox(height: 96),
                  isLoading
                      ? const CircularProgressIndicator()
                      : SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              _verifyCode();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(32),
                              ),
                            ),
                            child: const Text(
                              'Confirm',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ));
  }
}
