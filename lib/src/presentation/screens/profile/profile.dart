import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'; // <--- NEW IMPORT
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geocoding/geocoding.dart'; // For reverse geocoding

import '../../../data/models/user_model.dart';

import '/src/presentation/screens/profile/widgets/verification_item.dart';
import 'package:flutter/material.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/heading.dart';

import '../../widgets/text_button.dart';
import '../../widgets/text_field.dart';
import '../../controllers/auth_controller.dart';
import 'package:dio/dio.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const routeName = "/Profile-Screen";
  @override
  State<StatefulWidget> createState() {
    return _ProfileScreenState();
  }
}

class _ProfileScreenState extends State<ProfileScreen> {
  // --- STATE VARIABLES ---
  List<String> languages = [""];

  // Edit Toggles
  bool _isEditingFullName = false;
  bool _isEditingEmail = false;
  bool _isEditingPhone = false;

  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController lastnameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  // Location Data
  String? _address;
  String? _latitude;
  String? _longitude;

  // --- GOOGLE MAPS STATE ---
  final Completer<GoogleMapController> _mapController = Completer();
  Set<Marker> _markers = {};
  // Default position (e.g., Tangier, Morocco) - change as needed
  static const CameraPosition _defaultCamera = CameraPosition(
    target: LatLng(35.7595, -5.8340),
    zoom: 12,
  );

  List<TextEditingController> languageControllers = [TextEditingController()];

  UserModel? _user;
  bool isLoading = false;

  // Documents & Files
  File? profilePictureFile;
  File? idFile;
  String? idExp;
  File? cvFile;
  String? cvExp;
  File? certificateFile;
  String? certificateExp;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    fetchProfileData();
  }

  // --- API LOGIC ---

  Future<void> fetchProfileData() async {
    try {
      setState(() => isLoading = true);

      final dio = Dio();
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("tokenClient");

      final response = await dio.get(
        "https://canbridge.devarch-digital.com/api/customer/user",
        options: Options(
          headers: {"Authorization": "Bearer $token"},
        ),
      );

      final data = response.data["data"];
      print(data);
      nameController.text = data["first_name"]?.toString() ?? "";
      lastnameController.text = data["last_name"]?.toString() ?? "";
      emailController.text = data["email"]?.toString() ?? "";
      phoneNumberController.text = data["phone_number"]?.toString() ?? "";
      _locationController.text = data["address"]?.toString() ?? "";
      nameController.text = "${nameController.text} ${lastnameController.text}".trim();
      setState(() {
        _user = UserModel.fromJson(data);
      });

      setState(() => isLoading = false);
    } catch (e) {
      print("FETCH PROFILE ERROR: $e");
      setState(() => isLoading = false);
    }
  }

  // --- MAP HELPER LOGIC ---
  Future<void> _updateMapPosition(double lat, double lng) async {
    final GoogleMapController controller = await _mapController.future;

    // 1. Move Camera
    controller.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: LatLng(lat, lng), zoom: 15),
    ));

    // 2. Add/Update Marker
    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId("selected-location"),
          position: LatLng(lat, lng),
        )
      };
    });
  }

  // --- FILE PICKING LOGIC ---

  Future<File?> pickDocument() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result != null && result.files.single.path != null) {
      return File(result.files.single.path!);
    }
    return null;
  }

  Future<String?> pickExpirationDate() async {
    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null) {
      return "${selected.year}-${selected.month.toString().padLeft(2, '0')}-${selected.day.toString().padLeft(2, '0')}";
    }
    return null;
  }

  void openDocumentPicker({
    required String title,
    required Function(File file) onDocumentSelected,
    required Function(String expDate) onExpirationSelected,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.upload_file, size: 28),
                title: const Text("Choose Document"),
                onTap: () async {
                  final picked = await pickDocument();
                  if (picked != null) onDocumentSelected(picked);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.calendar_month, size: 28),
                title: const Text("Select Expiration Date"),
                onTap: () async {
                  final date = await pickExpirationDate();
                  if (date != null) onExpirationSelected(date);
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Future<bool> uploadProfilePictureIfNeeded() async {
    print("=== uploadProfilePictureIfNeeded() START ===");

    if (profilePictureFile == null) {
      print("NO FILE → returning TRUE");
      return true;
    }

    try {
      print("Preparing upload...");

      setState(() => isLoading = true);

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("tokenClient") ?? constants.token;

      print("Using token: $token");

      final dio = Dio();

      print("Creating FormData...");
      final form = FormData.fromMap({
        '_method': 'PUT',
        'profile_picture': await MultipartFile.fromFile(
          profilePictureFile!.path,
          filename: profilePictureFile!.path.split('/').last,
        ),
      });

      print("Sending request to upload picture...");
      final resp = await dio.post(
        "https://canbridge.devarch-digital.com/api/customer/profile/update-profile-picture",
        data: form,
        options: Options(headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'multipart/form-data',
        }),
      );

      print("=== SERVER RESPONSE ===");
      print("Status code: ${resp.statusCode}");
      print("Response data: ${resp.data}");
      print("=======================");

      setState(() => isLoading = false);

      final isSuccess = resp.statusCode == 200 || resp.statusCode == 201;
      print("Returning isSuccess: $isSuccess");
      return isSuccess;
    } catch (e, s) {
      print("=== ERROR CAUGHT ===");
      print("Exception: $e");
      print("Stacktrace: $s");
      print("====================");

      setState(() => isLoading = false);
      return false;
    }
  }

  Future<bool> updateProfileInfo() async {
    print("========== updateProfileInfo() START ==========");

    try {
      setState(() => isLoading = true);

      print("Getting SharedPreferences...");
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("tokenClient") ?? constants.token;
      print("Token used: $token");

      final dio = Dio();

      print("Current languages list raw: $languages");

      List<String> languagesList = [];
      try {
        languagesList = languages[0]
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      } catch (e) {
        print("ERROR parsing languages: $e");
      }

      print("Parsed languagesList: $languagesList");

      print("Building formMap...");
final fullName = nameController.text.trim();
final parts = fullName.split(' ');

final firstName = parts.first;
final lastName =
    parts.length > 1 ? fullName.substring(firstName.length + 1) : ' ';
      final Map<String, dynamic> formMap = {
        "_method": "PUT",
        "first_name":firstName,
        "last_name": lastName,
        /* "email": emailController.text,*/
        "phone_number": phoneNumberController.text,
      };

      print("Form map BEFORE FormData:");
      formMap.forEach((k, v) => print("  $k: $v"));

      final form = FormData.fromMap(formMap);
      print("FormData created.");

      print("Sending POST request to update profile...");

      final response = await dio.post(
        "https://canbridge.devarch-digital.com/api/customer/profile/update-profile",
        data: form,
        options: Options(headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'multipart/form-data',
          'Accept': 'application/json',
        }),
      );

      print("========== SERVER RAW RESPONSE ==========");
      print("Status code: ${response.statusCode}");
      print("Headers: ${response.headers}");
      print("Response.data: ${response.data}");

      // Print full raw response body
      print("Full response as string: ${response.toString()}");
      print("=========================================");

      setState(() => isLoading = false);

      final success = response.statusCode == 200 || response.statusCode == 201;
      print("Returning success: $success");

      return success;
    } catch (e, s) {
      print("========== ERROR CAUGHT ==========");

      if (e is DioException) {
        print("DioException caught!");

        print("Status code: ${e.response?.statusCode}");
        print("Headers: ${e.response?.headers}");
        print("Response data (server error body): ${e.response?.data}");
        print("Full response: ${e.response}");

        print("Dio error message: ${e.message}");
      } else {
        print("Non-Dio exception: $e");
      }

      print("Stacktrace: $s");
      print("==================================");

      setState(() => isLoading = false);
      return false;
    }
  }

  Future<void> saveAllChanges() async {
    try {
      setState(() => isLoading = true);
      
      // 1. Picture
      if (profilePictureFile != null) {
        final ok = await uploadProfilePictureIfNeeded();
        if (!ok) {
          setState(() => isLoading = false);
          toastWidget(
              message: "Failed to upload profile picture", isError: true);
          return;
        }
      }
      
      // 2. Profile Info
      final profileOk = await updateProfileInfo();
      if (!profileOk) {
        setState(() => isLoading = false);
        toastWidget(message: "Failed to update profile", isError: true);
        return;
      }
      
      // 3. Success
      await fetchProfileData();
      setState(() => isLoading = false);
      toastWidget(message: "Profile updated successfully!", isError: false);
      
    } catch (e) {
      setState(() => isLoading = false);
      toastWidget(message: "Something went wrong. Please try again.", isError: true);
    }
  }

  // --- BUILD METHOD ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text("Settings", style: TextStyle(color: Colors.black)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildProfileHeader(),
                  const SizedBox(height: 25),

                  // 1. PERSONAL INFORMATION
                  _buildSectionHeader("Personal Information"),
                  const SizedBox(height: 10),
                  _buildSettingCard(children: [
                    _EditableTile(
                      label: "Full Name",
                      icon: Icons.person_outline,
                      controller: nameController,
                      isEditing: _isEditingFullName,
                      onToggle: () => setState(
                          () => _isEditingFullName = !_isEditingFullName),
                    ),
                    const _CustomDivider(),
                    _EditableTile(
                      label: "Email",
                      icon: Icons.email_outlined,
                      controller: emailController,
                      isEditing: _isEditingEmail,
                      onToggle: () =>
                          setState(() => _isEditingEmail = !_isEditingEmail),
                    ),
                    const _CustomDivider(),
                    _EditableTile(
                      label: "Phone Number",
                      icon: Icons.phone_outlined,
                      controller: phoneNumberController,
                      isEditing: _isEditingPhone,
                      onToggle: () =>
                          setState(() => _isEditingPhone = !_isEditingPhone),
                    ),
                    const _CustomDivider(),
                    _EditableTile(
                      label: "Password",
                      icon: Icons.lock_outline,
                      controller: TextEditingController(text: "••••••••••••"),
                      isEditing: false,
                      onToggle: () {
                        // Navigation logic here
                      },
                      hideEditIcon: true,
                    ),
                  ]),

                  const SizedBox(height: 25),

                  // SAVE BUTTON
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.55,
                    child: TextButtonWidget(
                      hasShadow: false,
                      buttonWidth: MediaQuery.of(context).size.width * 0.55,
                      onPressed: () async {
                        await saveAllChanges();
                        FocusScope.of(context).unfocus();
                      },
                      text: 'Save',
                      isFilled: true,
                      buttonColor: ColorConstants().primaryColor,
                      fontSize: 16,
                      padding: 10,
                    ),
                  ),
                  const SizedBox(height: 15),
                  
                  // LOGOUT BUTTON
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.55,
                    child: TextButtonWidget(
                      hasShadow: false,
                      buttonWidth: MediaQuery.of(context).size.width * 0.55,
                      onPressed: () async {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text("Logout"),
                            content: const Text("Are you sure you want to logout?"),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text("Cancel"),
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(context);
                                  final authController = GetIt.I<AuthController>();
                                  await authController.handleLogout();
                                },
                                child: Text(
                                  "Logout",
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      text: 'Logout',
                      isFilled: false,
                      buttonColor: Colors.red,
                      fontSize: 16,
                      padding: 10,
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  // --- WIDGETS ---

  Widget _buildProfileHeader() {
    ImageProvider avatar;
    if (profilePictureFile != null) {
      avatar = FileImage(profilePictureFile!);
    } else if (_user?.profilePicture != null &&
        _user!.profilePicture!.isNotEmpty) {
      avatar = NetworkImage(_user!.profilePicture!);
    } else {
      avatar = const AssetImage("assets/images/profile.jpg");
    }

    return Column(
      children: [
        Center(
          child: GestureDetector(
            onTap: () async {
              final picked = await pickDocument();
              if (picked != null) {
                setState(() => profilePictureFile = picked);
                await uploadProfilePictureIfNeeded();
              }
            },
            child: Stack(
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: ColorConstants().primaryColor, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    image: DecorationImage(image: avatar, fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: ColorConstants().primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt,
                        color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 15),
        Text(
          nameController.text,
          style: const TextStyle(
              fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        Text(
          emailController.text,
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _verifyTile(String label, bool verified) {
    return ListTile(
      title: Text(label,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: verified ? Colors.green : Colors.orange,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          verified ? "Verified" : "Verify now",
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      ),
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16),
      child: Divider(
          height: 1, thickness: 0.8, color: Colors.grey.withOpacity(0.25)),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey[500],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(children: children),
    );
  }
}

// --- HELPER CLASSES ---

class _CustomDivider extends StatelessWidget {
  const _CustomDivider();
  @override
  Widget build(BuildContext context) {
    return Divider(
        height: 1,
        thickness: 1,
        color: Colors.grey[100],
        indent: 60,
        endIndent: 20);
  }
}

class _EditableTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool isEditing;
  final VoidCallback onToggle;
  final bool hideEditIcon;

  const _EditableTile({
    required this.label,
    required this.icon,
    required this.controller,
    required this.isEditing,
    required this.onToggle,
    this.hideEditIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ColorConstants().primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 22, color: ColorConstants().primaryColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[500]),
                ),
                SizedBox(
                  height: 35,
                  child: TextField(
                    controller: controller,
                    enabled: isEditing,
                    autofocus: true,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 0, vertical: 8),
                      border: isEditing
                          ? UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: ColorConstants().primaryColor))
                          : InputBorder.none,
                      enabledBorder: isEditing
                          ? UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: ColorConstants().primaryColor))
                          : InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!hideEditIcon)
            IconButton(
              onPressed: onToggle,
              icon: Icon(
                isEditing
                    ? Icons.check_circle
                    : Icons.mode_edit_outline_outlined,
                color: isEditing
                    ? ColorConstants().primaryColor
                    : Colors.grey[400],
                size: 22,
              ),
              splashRadius: 20,
            ),
        ],
      ),
    );
  }
}
