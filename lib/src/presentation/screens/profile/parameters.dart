import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/dependency_injection/di.dart';
import 'package:canbridge_clean/src/presentation/screens/profile/permissnspage.dart';
import 'package:canbridge_clean/src/presentation/screens/profile/profile.dart';
import 'package:canbridge_clean/src/presentation/screens/profile/profile_controller.dart';
import 'package:canbridge_clean/src/presentation/screens/settings/language_screen.dart';
import 'package:canbridge_clean/src/presentation/screens/settings/theme_settings_screen.dart';
import 'package:canbridge_clean/src/presentation/screens/settings/security_screen.dart';
import 'package:canbridge_clean/src/presentation/screens/settings/report_problem_screen.dart';
import 'package:canbridge_clean/src/presentation/screens/settings/support_screen.dart';
import 'package:canbridge_clean/src/presentation/screens/settings/faq_screen.dart';
import 'package:canbridge_clean/src/presentation/screens/settings/connect_screen.dart';
import 'package:canbridge_clean/src/presentation/widgets/customappbar.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/storage/storage_keys.dart';

class SettingsPage extends StatelessWidget {
  SettingsPage({super.key});

  final ProfileController _profileController = Get.put(
    ProfileController(authRepo: getIt()),
  );

  void _navigateTo(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  /// ✅ Load user data from SharedPreferences
  Future<Map<String, String?>> _loadUserDataFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'firstName': prefs.getString(StorageKeys.firstName),
      'profilePicture': prefs.getString(StorageKeys.profilePicture),
    };
  }

  /// ✅ EXACT avatar logic you requested
  ImageProvider _buildAvatar(String? profilePicture) {
    if (profilePicture != null && profilePicture.isNotEmpty) {
      return NetworkImage(profilePicture);
    }
    return const AssetImage('assets/images/profile.jpg');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F5FB),
      appBar: const CustomAppBar(title: "Settings"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// ================= PROFILE CARD =================
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: FutureBuilder<Map<String, String?>>(
                future: _loadUserDataFromPrefs(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final firstName = snapshot.data!['firstName'] ?? '';
                  final profilePicture = snapshot.data!['profilePicture'];

                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _navigateTo(context, const ProfileScreen()),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          const SizedBox(width: 16),

                          /// ✅ FIXED PROFILE AVATAR
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.grey.shade300,
                            backgroundImage: _buildAvatar(profilePicture),
                          ),

                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              firstName,
                              style: TextStyle(
                                fontSize: responsiveFontSize15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 16),
                          const SizedBox(width: 16),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            /// ================= FIRST GROUP =================
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _buildSettingsTile(context, Icons.language, 'Language',
                      const LanguageScreen()),
                  _buildDivider(),
                  _buildSettingsTile(context, Icons.lock_outline, 'Permissions',
                      const PermissionsPage()),
                  _buildDivider(),
                  _buildSettingsTile(context, Icons.brightness_6_outlined,
                      'Light/Dark Mode', const ThemeSettingsScreen()),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// ================= SECOND GROUP =================
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _buildSettingsTile(context, Icons.security,
                      'Security and Confidentiality', const SecurityScreen()),
                  _buildDivider(),
                  _buildSettingsTile(context, Icons.flag_outlined,
                      'Report a problem', const ReportProblemScreen()),
                  _buildDivider(),
                  _buildSettingsTile(context, Icons.headset_mic_outlined,
                      'Support', const SupportScreen()),
                  _buildDivider(),
                  _buildSettingsTile(context, Icons.question_answer_outlined,
                      'FAQ', const FaqScreen()),
                  _buildDivider(),
                  _buildSettingsTile(
                      context,
                      Icons.connect_without_contact_outlined,
                      "Let's connect",
                      const ConnectScreen()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= SETTINGS TILE =================
  Widget _buildSettingsTile(
    BuildContext context,
    IconData icon,
    String title,
    Widget page,
  ) {
    return GestureDetector(
      onTap: () => _navigateTo(context, page),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.only(left: 8, top: 6, bottom: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.black87),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: responsiveFontSize13,
                  color: Colors.black87,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 16, color: Colors.black87),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 70),
      child: Divider(
        height: 1,
        color: ColorConstants().borderColor,
      ),
    );
  }

  ImageProvider _resolveAvatar(String? profilePicture) {
    if (profilePicture != null && profilePicture.trim().isNotEmpty) {
      return NetworkImage(profilePicture);
    }
    return const AssetImage("assets/images/profile.jpg");
  }
}
