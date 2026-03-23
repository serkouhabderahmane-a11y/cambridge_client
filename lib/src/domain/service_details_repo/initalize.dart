import 'package:canbridge_clean/src/data/storage/storage_keys.dart';
import 'package:canbridge_clean/src/dependency_injection/di_repo.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:permission_handler/permission_handler.dart';

class UserService {
  final String baseUrl =
      "https://canbridge.devarch-digital.com/api/customer"; // Replace with your API base URL

  Future<void> updateUserData() async {
    try {
      // Request location permission
      PermissionStatus locationStatus = await Permission.location.request();
      if (locationStatus.isDenied || locationStatus.isPermanentlyDenied) {
        print("Location permission not granted.");
        return;
      }

      // Request notification permission (important for iOS)
      PermissionStatus notificationStatus =
          await Permission.notification.request();
      if (notificationStatus.isDenied ||
          notificationStatus.isPermanentlyDenied) {
        print("Notification permission not granted.");
        return;
      }

      // Get FCM token
      String? fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        await sendFcmToken(fcmToken);
      }

      // Get current geolocation
     /* Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);*/
      // await sendGeolocation(position.latitude, position.longitude);
    } catch (e) {
      print("Error updating user data: $e");
    }
  }

  Future<void> sendFcmToken(String token) async {
    String tokens = 'Bearer ${storage.getString(key: StorageKeys.accessToken)}';
       print("$baseUrl/user/update/device-token");
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/user/update/device-token'),
        headers: {
          "Content-Type": "application/json",
          "Authorization": tokens,
          'Accept': 'application/json',
        },
        body: jsonEncode({"device_token": token, "_method": "PUT"}),
      );
      print("FCM Token Response: ${response.body}");
    } catch (e) {
      print("Error sending FCM token: $e");
    }
  }

  Future<void> sendGeolocation(double latitude, double longitude) async {
    String token = 'Bearer ${storage.getString(key: StorageKeys.accessToken)}';

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update/coordinates'),
        headers: {
          "Content-Type": "application/json",
          "Authorization": token,
          'Accept': 'application/json',
        },
        body: jsonEncode(
            {"latitude": latitude, "longitude": longitude, "_method": "PUT"}),
      );
      print("Geolocation Response: ${response.body}");
    } catch (e) {
      print("Error sending geolocation: $e");
    }
  }

  // Function that calls both sendFcmToken and sendGeolocation
  Future<void> updateFCMAndLocation() async {
    await updateUserData();
  }
}
