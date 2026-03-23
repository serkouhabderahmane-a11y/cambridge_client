import 'package:canbridge_clean/src/data/models/login_response_model.dart';
import 'package:canbridge_clean/src/data/models/register_response_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/storage/storage_keys.dart';

class SharedPreferencesHelper {
  Future<void> saveLoginResponseToSharedPreferences(
      LoginResponseModel loginResponse) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // Save message
    if (loginResponse.message != null) {
      await prefs.setString('message', loginResponse.message!);
    }

    // Save token
    if (loginResponse.token != null) {
      await prefs.setString('tokenClient', loginResponse.token!);
      // also save under new storage key
      await prefs.setString(StorageKeys.accessToken, loginResponse.token!);
    }

    // Save user details separately
    if (loginResponse.user != null) {
      final user = loginResponse.user!;
      await prefs.setInt('user_idCustumer', user.id ?? 0);
      await prefs.setString('user_first_name', user.firstName ?? '');
      await prefs.setString(StorageKeys.firstName, user.firstName ?? '');
      await prefs.setString('user_last_name', user.lastName ?? '');
      await prefs.setString(StorageKeys.lastName, user.lastName ?? '');
      await prefs.setString('user_email', user.email ?? '');
      await prefs.setString(StorageKeys.email, user.email ?? '');
      await prefs.setString('user_phone_number', user.phoneNumber ?? '');
      await prefs.setString('user_customer_verification_phase',
          user.customerVerificationPhase ?? '');
      await prefs.setString('user_profile_picture', user.profilePicture ?? '');
      await prefs.setString(
          StorageKeys.profilePicture, user.profilePicture ?? '');
      await prefs.setBool('user_email_verified', user.emailVerified ?? false);
      await prefs.setBool(
          'user_phone_number_verified', user.phoneNumberVerified ?? false);
    }
    printSavedData();
  }

  Future<void> saveRegisterResponseToSharedPreferences(
      RegisterResponseModel loginResponse) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // Save message
    if (loginResponse.message != null) {
      await prefs.setString('message', loginResponse.message!);
    }

    // Save token
    if (loginResponse.token != null) {
      await prefs.setString('tokenClient', loginResponse.token!);
      await prefs.setString(StorageKeys.accessToken, loginResponse.token!);
    }

    // Save user details separately
    if (loginResponse.user != null) {
      final user = loginResponse.user!;
      await prefs.setInt('user_idCustumer', user.id ?? 0);
      await prefs.setString('user_first_name', user.firstName ?? '');
      await prefs.setString(StorageKeys.firstName, user.firstName ?? '');
      await prefs.setString('user_last_name', user.lastName ?? '');
      await prefs.setString(StorageKeys.lastName, user.lastName ?? '');
      await prefs.setString('user_email', user.email ?? '');
      await prefs.setString(StorageKeys.email, user.email ?? '');
      await prefs.setString('user_phone_number', user.phoneNumber ?? '');
      await prefs.setString('user_customer_verification_phase',
          user.customerVerificationPhase ?? '');
      await prefs.setString('user_profile_picture', user.profilePicture ?? '');
      await prefs.setString(
          StorageKeys.profilePicture, user.profilePicture ?? '');
      await prefs.setBool('user_email_verified', user.emailVerified ?? false);
      await prefs.setBool(
          'user_phone_number_verified', user.phoneNumberVerified ?? false);
    }
    printSavedData();
  }

  Future<void> printSavedData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // Print message
    String? message = prefs.getString('message');
    print('Message: $message');

    // Print token
    String? token = prefs.getString('tokenClient');
    print('Token: $token');

    // Print user details
    int? userId = prefs.getInt('user_idCustumer');
    String? firstName = prefs.getString('user_first_name');
    String? lastName = prefs.getString('user_last_name');
    String? phoneNumber = prefs.getString('user_phone_number');
    String? email = prefs.getString('user_email');
    String? address = prefs.getString('user_address');
    bool? isVerifiedAsProvider = prefs.getBool('user_is_verified_as_provider');
    bool? isVerifiedAsCustomer = prefs.getBool('user_is_verified_as_customer');
    String? createdAt = prefs.getString('user_created_at');
    String? updatedAt = prefs.getString('user_updated_at');

    // Print each user detail
    print('User ID: $userId');
    print('First Name: $firstName');
    print('Last Name: $lastName');
    print('Phone Number: $phoneNumber');
    print('Email: $email');
    print('Address: $address');
    print('Is Verified as Provider: $isVerifiedAsProvider');
    print('Is Verified as Customer: $isVerifiedAsCustomer');
    print('Created At: $createdAt');
    print('Updated At: $updatedAt');
  }

  Future<String?> getMessage() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('message');
  }

  Future<String?> getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('tokenClient');
  }

  Future<int?> getUserId() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_idCustumer');
  }

  Future<String?> getUserFirstName() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_first_name');
  }

  Future<String?> getUserLastName() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_last_name');
  }

  Future<String?> getUserPhoneNumber() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_phone_number');
  }

  Future<String?> getUserEmail() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_email');
  }

  Future<String?> getUserAddress() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_address');
  }

  Future<bool?> getUserIsVerifiedAsProvider() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool('user_is_verified_as_provider');
  }

  Future<bool?> getUserIsVerifiedAsCustomer() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool('user_is_verified_as_customer');
  }

  Future<String?> getUserCreatedAt() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_created_at');
  }

  Future<String?> getUserUpdatedAt() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_updated_at');
  }
}
