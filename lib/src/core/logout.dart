import 'package:canbridge_clean/src/presentation/screens/login/login.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<bool> handleUnauthorizedResponse({
  required int statusCode,
  required BuildContext context,
}) async {
  print("🔐 handleUnauthorizedResponse called → statusCode: $statusCode");

  // ✅ Only act on 401
  if (statusCode != 401) {
    print("ℹ️ Status is not 401 — no logout needed");
    return false;
  }

  print("❌ 401 Unauthorized — logging out user");

  final prefs = await SharedPreferences.getInstance();

  // 🧹 Clear stored auth/session data
  await prefs.clear();
  print("🧹 SharedPreferences cleared");

  if (!context.mounted) {
    print("⚠️ Context not mounted — abort navigation");
    return true;
  }

  // 🔁 Redirect to login & remove back stack
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (route) => false,
  );

  return true; // ⬅️ logout happened
}
