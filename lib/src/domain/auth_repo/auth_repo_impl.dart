import 'dart:convert';
import 'dart:io';
import 'package:canbridge_clean/src/core/generic_response/failure.dart';
import 'package:canbridge_clean/src/core/generic_response/success.dart';
import 'package:canbridge_clean/src/data/models/login_response_model.dart';
import 'package:canbridge_clean/src/data/models/profile_response_model.dart';
import 'package:canbridge_clean/src/data/network_repo/network_endpoints.dart';
import 'package:canbridge_clean/src/data/network_repo/network_repo.dart';
import 'package:canbridge_clean/src/data/storage/storage_keys.dart';
import 'package:canbridge_clean/src/data/storage/storage_repo.dart';
import 'package:canbridge_clean/src/domain/auth_repo/auth_repo.dart';
import 'package:canbridge_clean/src/domain/services_repo/services_repo.dart';
import 'package:dartz/dartz.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../data/models/register_response_model.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart';

import '../service_details_repo/service_detail_repo_impl.dart';

class AuthRepoImpl extends AuthRepo {
  AuthRepoImpl({
    required this.storage,
    required this.servicesRepo,
    required this.networkHelper,
  });

  final NetworkHelper networkHelper;
  final ServicesRepo servicesRepo;
  final StorageRepo storage;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  NetworkEndPoints endPoints = NetworkEndPoints();

  @override
  Future<Either<LoginResponseModel, Failure>> login({
    required String email,
    required String password,
  }) async {
    print(
      endPoints.getLoginEndPoint(),
    );
    try {
      final response = await networkHelper.post(
        endPoints.getLoginEndPoint(),
        body: {
          "email": email,
          "password": password,
        },
      );

      if (response.isLeft()) {
        final success = (response as Left<String, Failure>).value;

        final loginResponseModel = LoginResponseModel.fromJson(
          jsonDecode(success),
        );

        await storage.saveString(
          key: StorageKeys.accessToken,
          value: loginResponseModel.token,
        );
        await storage.saveString(
          key: StorageKeys.firstName,
          value: loginResponseModel.user?.firstName ?? "",
        );
        await storage.saveString(
          key: StorageKeys.lastName,
          value: loginResponseModel.user?.lastName ?? "",
        );
        await storage.saveString(
          key: StorageKeys.email,
          value: loginResponseModel.user?.email ?? "",
        );
        // Save profile picture if provided by login response
        await storage.saveString(
          key: StorageKeys.profilePicture,
          value: loginResponseModel.user?.profilePicture ?? "",
        );
        storage.saveBool(
          key: StorageKeys.userLoggedIn,
          value: true,
        );

        return Left(loginResponseModel);
      } else {
        final failure = (response as Right<String, Failure>).value;
        return Right(failure);
      }
    } catch (e) {
      return Right(Failure(
        status: false,
        message: "Something went wrong: ${e.toString()}",
      ));
    }
  }

  @override
  Future<Either<RegisterResponseModel, Failure>> register({
    required String firstname,
    required String lastname,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String phoneNumber,
  }) async {
    try {
      final url = endPoints.getRegisterEndPoint();

      final body = {
        "first_name": firstname,
        "last_name": lastname,
        "email": email,
        "password": password,
        "password_confirmation": passwordConfirmation,
        "phone_number": phoneNumber,
      };

      // 🔹 PRINT REQUEST
      print("========== REGISTER REQUEST ==========");
      print("URL: $url");
      print("BODY: $body");

      final Either<String, Failure> response =
          await networkHelper.post(url, body: body);

      // 🔹 PRINT RESPONSE
      print("========== REGISTER RESPONSE ==========");

      if (response.isLeft()) {
        final successJson = response.fold((l) => l, (r) => null);

        print("SUCCESS RESPONSE:");
        print(successJson);

        final model = RegisterResponseModel.fromJson(jsonDecode(successJson!));

        // 🔹 SAVE DATA
        try {
          await storage.saveString(
            key: StorageKeys.accessToken,
            value: model.token ?? '',
          );
          await storage.saveString(
            key: StorageKeys.firstName,
            value: model.user?.firstName ?? '',
          );
          await storage.saveString(
            key: StorageKeys.lastName,
            value: model.user?.lastName ?? '',
          );
          await storage.saveString(
            key: StorageKeys.email,
            value: model.user?.email ?? '',
          );
          await storage.saveString(
            key: StorageKeys.profilePicture,
            value: model.user?.profilePicture ?? '',
          );
          storage.saveBool(
            key: StorageKeys.userLoggedIn,
            value: true,
          );
        } catch (e) {
          print("STORAGE ERROR: $e");
        }

        return Left(model);
      } else {
        final failure = response.fold((l) => null, (r) => r);

        print("ERROR RESPONSE:");
        print("STATUS: ${failure?.status}");
        print("MESSAGE: ${failure?.message}");

        return Right(
          Failure(
            status: failure?.status ?? false,
            message: failure?.message ?? "Unknown error",
          ),
        );
      }
    } catch (error, stack) {
      print("REGISTER EXCEPTION:");
      print(error);
      print(stack);

      return Right(
        Failure(
          status: false,
          message: "Something went wrong",
        ),
      );
    }
  }

  @override
  Future<Either<dynamic, Failure>> logout() async {
    try {
      final response = await networkHelper.post(
        endPoints.getLogoutEndPoint(),
      );
      return response.fold(
        (success) {
          storage.remove(
            StorageKeys.accessToken,
          );
          return Left(
            Success(),
          );
        },
        (r) {
          return Right(
            Failure(
              status: r.status,
              message: r.message,
            ),
          );
        },
      );
    } catch (error) {
      return Right(
        Failure(
          status: false,
          message: "Something went wrong",
        ),
      );
    }
  }

  @override
  Future<Either<ProfileResponseModel, Failure>> profile() async {
    try {
      final response = await networkHelper.get(
        endPoints.getUserEndPoint(),
      );
      return response.fold(
        (success) async {
          ProfileResponseModel profileResponseModel =
              ProfileResponseModel.fromJson(
            jsonDecode(success),
          );
          await storage.saveString(
            key: StorageKeys.firstName,
            value: profileResponseModel.data?.firstName ?? "",
          );
          await storage.saveString(
            key: StorageKeys.lastName,
            value: profileResponseModel.data?.lastName ?? "",
          );
          await storage.saveString(
            key: StorageKeys.email,
            value: profileResponseModel.data?.email ?? "",
          );
          await storage.saveString(
            key: StorageKeys.profilePicture,
            value: profileResponseModel.data?.profilePicture,
          );
          return Left(
            profileResponseModel,
          );
        },
        (r) {
          return Right(
            Failure(
              status: r.status,
              message: r.message,
            ),
          );
        },
      );
    } catch (error) {
      return Right(
        Failure(
          status: false,
          message: "Something went wrong !",
        ),
      );
    }
  }

  @override
  Future<Either<dynamic, Failure>> updateProfileImage({
    required File imagePath,
  }) async {
    try {
      Dio dio = Dio();
      FormData formData = FormData();
      if (imagePath.path.isNotEmpty) {
        String fileName = basename(imagePath.path);
        formData.files.add(
          MapEntry(
            "profile_picture",
            await MultipartFile.fromFile(
              imagePath.path,
              filename: fileName,
            ),
          ),
        );
      }
      formData.fields.add(
        const MapEntry(
          "_method",
          "PUT",
        ),
      );
      final response = await dio.post(
        endPoints.getUpdateProfilePictureEndPoint(),
        data: formData,
        options: Options(
          headers: {
            "Accept": "application/json",
            "Content-Type": "application/json",
            "Authorization":
                'Bearer ${storage.getString(key: StorageKeys.accessToken)}',
          },
        ),
      );
      if (response.statusCode! >= 200) {
        // Try to persist new profile picture URL if API returned it
        try {
          final respData = response.data;
          String? newPic;
          if (respData is Map) {
            newPic = respData['data']?['profile_picture'] ??
                respData['profile_picture']?.toString();
          }
          if (newPic != null && newPic.isNotEmpty) {
            await storage.saveString(
              key: StorageKeys.profilePicture,
              value: newPic,
            );
          }
        } catch (_) {}
        return Left(
          response.data['message'],
        );
      } else {
        // Only extract the errors
        String errorMessage = '';

        if (response.data['errors'] != null) {
          // Convert errors map to a string (joining all error messages)
          errorMessage = ServiceDetailRepoImpl.formatErrorMessages(
              response.data['errors']);
        }

        return Right(
          Failure(
            status: false,
            message: errorMessage.isEmpty ? 'Unknown error 6' : errorMessage,
          ),
        );
      }
    } catch (error) {
      String errorMessage = '';

      // Handling DioError specifically
      if (error is DioException) {
        if (error.response != null && error.response?.data != null) {
          // Extract only the errors from the response data
          if (error.response?.data['errors'] != null) {
            // Combine all errors into one message
            errorMessage = ServiceDetailRepoImpl.formatErrorMessages(
                error.response?.data['errors']);
          }
        } else {
          // Handle cases where there is no response (network error, etc.)
          errorMessage = error.message ?? 'Network error occurred';
        }
      } else {
        // For any other exceptions
        errorMessage = 'An unexpected error occurred';
      }

      // Return the full error message (only the errors)
      return Right(
        Failure(
          status: false,
          message: errorMessage.isEmpty ? 'Unknown error 5' : errorMessage,
        ),
      );
    }
  }

  @override
  Future<Either<dynamic, Failure>> updateProfile({
    required dynamic body,
  }) async {
    try {
      var response = await networkHelper.put(
        endPoints.getUpdateProfileEndPoint(),
        body: body,
      );
      return response.fold(
        (success) {
          final decoded = jsonDecode(success);
          return Left(
            decoded["message"],
          );
        },
        (r) {
          return Right(
            Failure(
              status: r.status,
              message: r.message,
            ),
          );
        },
      );
    } catch (error) {
      return Right(
        Failure(
          status: false,
          message: "Something went wrong !",
        ),
      );
    }
  }

  @override
  Future<Either<dynamic, Failure>> googleSignIp() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.authenticate();
    try {
      if (googleUser != null) {
        await networkHelper.post(
          endPoints.getGoogleSignInEndPoint(),
        );
        // await storage.saveString(
        //   key: StorageKeys.accessToken,
        //   value: "${response['token']}",
        // );
        await servicesRepo.initialSetting();
        // toastWidget(message: _messages.successfulLogin, isError: false);
        return Left(
          Success(),
        );
      } else {
        return Right(
          Failure(
            message: "Something went wrong !",
            status: false,
          ),
        );
        // toastWidget(
        //     message: _messages.googleSignupCancelledMessage, isError: true);
        // log('User cancelled the sign-in process');
      }
    } catch (error) {
      return Right(
        Failure(
          message: "Something went wrong !",
          status: false,
        ),
      );
    }
  }
}
