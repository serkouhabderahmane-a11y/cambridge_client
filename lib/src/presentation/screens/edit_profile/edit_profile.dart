import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/color_constants.dart';
import '../../widgets/heading.dart';
import '../../widgets/text_button.dart';
import '../../widgets/text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  static const routeName = "/Edit-Profile-Screen";

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("tokenClient");
      final dio = Dio();
      final response = await dio.get(
        "https://canbridge.devarch-digital.com/api/customer/user",
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
      final data = response.data["data"];
      firstNameController.text = data["first_name"]?.toString() ?? "";
      lastNameController.text = data["last_name"]?.toString() ?? "";
      phoneController.text = data["phone_number"]?.toString() ?? "";
      emailController.text = data["email"]?.toString() ?? "";
    } catch (e) {
      debugPrint("Error loading user data: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: ColorConstants().white,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: ColorConstants().white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(responsivePadding20),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: EdgeInsets.all(responsivePadding10),
                        decoration: BoxDecoration(
                          color: ColorConstants().secondaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_back,
                          color: ColorConstants().white,
                        ),
                      ),
                    ),
                    HeadingWidget(
                      title: 'Edit Profile',
                      color: ColorConstants().secondaryColor,
                    ),
                    InkWell(
                      onTap: () {},
                      child: Container(
                        padding: EdgeInsets.all(responsivePadding10),
                        decoration: BoxDecoration(
                          color: ColorConstants().secondaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.support_agent_outlined,

                          color: Colors.white, // White icon color
                        ),
                      ),
                    )
                  ],
                ),
                const SizedBox(
                  height: 20,
                ),
                ClipOval(
                  child: SizedBox.fromSize(
                    size: const Size.fromRadius(60), // Image radius
                    child: Image.asset('assets/images/profile.jpg',
                        fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HeadingWidget(
                        title: 'First Name',
                        color: ColorConstants().secondaryColor,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      TextFieldWidget(
                        hintText: "First Name",
                        controller: firstNameController,
                        isPassword: false,
                        validationFunction: (value) {
                          if (value == null || value.isEmpty) {
                            return 'First name is required';
                          }
                          return null;
                        },
                        textInputType: TextInputType.emailAddress,
                        textFieldWidth: MediaQuery.of(context).size.width,
                        onValueChange: (value) {},
                        maxLines: 1,
                        borderCircular: 10,
                        icon: Icon(
                          Icons.person,
                          color: ColorConstants().secondaryColor,
                        ),
                        showIcon: true,
                        isEnabled: true,
                        filledColor: ColorConstants().thirdColor,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      HeadingWidget(
                        title: 'Last Name',
                        color: ColorConstants().secondaryColor,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      TextFieldWidget(
                        hintText: "Last Name",
                        controller: lastNameController,
                        isPassword: false,
                        validationFunction: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Last name is required';
                          }
                          return null;
                        },
                        textInputType: TextInputType.emailAddress,
                        textFieldWidth: MediaQuery.of(context).size.width,
                        onValueChange: (value) {},
                        maxLines: 1,
                        borderCircular: 10,
                        icon: Icon(
                          Icons.person,
                          color: ColorConstants().secondaryColor,
                        ),
                        showIcon: true,
                        isEnabled: true,
                        filledColor: ColorConstants().thirdColor,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      HeadingWidget(
                        title: 'Phone',
                        color: ColorConstants().secondaryColor,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      TextFieldWidget(
                        hintText: "Phone",
                        controller: phoneController,
                        isPassword: false,
                        validationFunction: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Phone is required';
                          }
                          return null;
                        },
                        textInputType: TextInputType.emailAddress,
                        textFieldWidth: MediaQuery.of(context).size.width,
                        onValueChange: (value) {},
                        maxLines: 1,
                        borderCircular: 10,
                        icon: Icon(
                          Icons.phone,
                          color: ColorConstants().secondaryColor,
                        ),
                        showIcon: true,
                        isEnabled: true,
                        filledColor: ColorConstants().thirdColor,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      HeadingWidget(
                        title: 'Email',
                        color: ColorConstants().secondaryColor,
                      ),
                      const SizedBox(
                        height: 10,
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
                        textFieldWidth: MediaQuery.of(context).size.width,
                        onValueChange: (value) {},
                        maxLines: 1,
                        borderCircular: 10,
                        icon: Icon(
                          Icons.email,
                          color: ColorConstants().secondaryColor,
                        ),
                        showIcon: true,
                        isEnabled: true,
                        filledColor: ColorConstants().thirdColor,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      HeadingWidget(
                        title: 'Location',
                        color: ColorConstants().secondaryColor,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      TextFieldWidget(
                        hintText: "Location",
                        controller: emailController,
                        isPassword: false,
                        validationFunction: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Location is required';
                          }
                          return null;
                        },
                        textInputType: TextInputType.emailAddress,
                        textFieldWidth: MediaQuery.of(context).size.width,
                        onValueChange: (value) {},
                        maxLines: 1,
                        borderCircular: 10,
                        icon: Icon(
                          Icons.location_on,
                          color: ColorConstants().secondaryColor,
                        ),
                        showIcon: true,
                        isEnabled: true,
                        filledColor: ColorConstants().thirdColor,
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 30,
                ),
                TextButtonWidget(
                  buttonWidth: MediaQuery.of(context).size.width,
                  onPressed: () async {
                    FocusScope.of(context).unfocus();

                    if (_formKey.currentState!.validate()) {
                      try {
                        final prefs = await SharedPreferences.getInstance();
                        final token = prefs.getString("tokenClient");

                        final dio = Dio();
                        final form = FormData.fromMap({
                          "_method": "PUT",
                          "first_name": firstNameController.text,
                          "last_name": lastNameController.text,
                          "phone_number": phoneController.text,
                        });

                        final response = await dio.post(
                          "https://canbridge.devarch-digital.com/api/customer/profile/update-profile",
                          data: form,
                          options: Options(headers: {
                            'Authorization': 'Bearer $token',
                            'Content-Type': 'multipart/form-data',
                            'Accept': 'application/json',
                          }),
                        );

                        if (response.statusCode == 200 || response.statusCode == 201) {
                          if (!context.mounted) return;
                          toastWidget(
                            isError: false,
                            message: "Profile updated successfully!",
                          );
                          Navigator.pop(context, true);
                        } else {
                          if (!context.mounted) return;
                          toastWidget(
                            isError: true,
                            message: "Failed to update profile",
                          );
                        }
                      } catch (e) {
                        if (!mounted) return;
                        toastWidget(
                          isError: true,
                          message: "Something went wrong. Please try again.",
                        );
                      }
                    }
                  },
                  text: 'Save',
                  fontSize: responsiveFontSize20,
                  padding: responsivePadding15,
                  hasShadow: false,
                  isFilled: true,
                  buttonColor: ColorConstants().primaryColor,
                ),
                const SizedBox(
                  height: 30,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
