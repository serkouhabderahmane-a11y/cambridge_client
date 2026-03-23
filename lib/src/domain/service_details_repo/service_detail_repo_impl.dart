import 'dart:convert';
import 'dart:io';

import 'package:canbridge_clean/src/core/generic_response/failure.dart';
import 'package:canbridge_clean/src/data/models/add_service_response_model.dart';
import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';
import 'package:canbridge_clean/src/data/network_repo/network_endpoints.dart';
import 'package:canbridge_clean/src/data/network_repo/network_repo.dart';
import 'package:canbridge_clean/src/data/storage/storage_repo.dart';
import 'package:canbridge_clean/src/domain/service_details_repo/service_detail_repo.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as path;
import '../../data/storage/storage_keys.dart';

class ServiceDetailRepoImpl extends ServiceDetailRepo {
  ServiceDetailRepoImpl({
    required this.networkHelper,
    required this.storage,
  });

  final NetworkHelper networkHelper;
  final StorageRepo storage;
  NetworkEndPoints endPoints = NetworkEndPoints();

  @override
  Future<Either<AddServiceResponseModel, Failure>> bookService({
    required List<Map<String, dynamic>> termsAndCondition,
    required List<Map<String, dynamic>> selectedSubServicesData,
    required File proof,
    required String startDate,
    required String endDate,
    required int id,
    required String StripeID,
  }) async {
    print("********************************");
    try {
      Dio dio = Dio();
      late MultipartFile file;
      FormData formData = FormData();
      if (proof.path.isNotEmpty) {
        file = await MultipartFile.fromFile(proof.path);
      }
      // Add fixed data
      if (startDate.isNotEmpty) {
        formData.fields.add(
          MapEntry(
            "start_date",
            startDate,
          ),
        );
      }
      formData.fields.add(
        MapEntry(
          "payment_method_id",
          StripeID,
        ),
      );
      if (endDate.isNotEmpty) {
        formData.fields.add(
          MapEntry(
            "end_date",
            endDate,
          ),
        );
      }
      if (proof.path.isNotEmpty) {
        String fileName = path.basename(proof.path);
        formData.files.add(
          MapEntry(
            "proof",
            await MultipartFile.fromFile(
              proof.path,
              filename: fileName,
            ),
          ),
        );
      }

      // Loop through selectedSubServicesData and add fields only if they are not null or empty
      for (int i = 0; i < selectedSubServicesData.length; i++) {
        if (selectedSubServicesData[i]['id'] != null) {
          formData.fields.add(MapEntry(
            "sub_services[$i][id]",
            selectedSubServicesData[i]['id'].toString(),
          ));
        }

        if (selectedSubServicesData[i]['category_id'] != null &&
            selectedSubServicesData[i]['category_id'].toString().isNotEmpty) {
          formData.fields.add(MapEntry(
            "sub_services[$i][category_id]",
            selectedSubServicesData[i]['category_id'].toString(),
          ));
        }

        if (selectedSubServicesData[i]['pickup']?['address'] != null &&
            selectedSubServicesData[i]['pickup']['address'].isNotEmpty) {
          formData.fields.add(MapEntry(
            "sub_services[$i][pickup][address]",
            selectedSubServicesData[i]['pickup']['address'],
          ));
          formData.fields.add(MapEntry(
            "sub_services[$i][start_date]",
            selectedSubServicesData[i]['start_date'].toString(),
          ));
          formData.fields.add(MapEntry(
            "sub_services[$i][start_time]",
            selectedSubServicesData[i]['start_time'].toString(),
          ));
        }

        if (selectedSubServicesData[i]['pickup']?['latitude'] != null &&
            selectedSubServicesData[i]['pickup']['latitude'].isNotEmpty) {
          formData.fields.add(MapEntry(
            "sub_services[$i][pickup][latitude]",
            selectedSubServicesData[i]['pickup']['latitude'].toString(),
          ));
        }

        if (selectedSubServicesData[i]['pickup']?['longitude'] != null &&
            selectedSubServicesData[i]['pickup']['longitude'].isNotEmpty) {
          formData.fields.add(MapEntry(
            "sub_services[$i][pickup][longitude]",
            selectedSubServicesData[i]['pickup']['longitude'].toString(),
          ));
        }

        if (selectedSubServicesData[i]['dropoff']?['address'] != null &&
            selectedSubServicesData[i]['dropoff']['address'].isNotEmpty) {
          formData.fields.add(MapEntry(
            "sub_services[$i][dropoff][address]",
            selectedSubServicesData[i]['dropoff']['address'],
          ));
        }

        if (selectedSubServicesData[i]['dropoff']?['latitude'] != null &&
            selectedSubServicesData[i]['dropoff']['latitude'].isNotEmpty) {
          formData.fields.add(MapEntry(
            "sub_services[$i][dropoff][latitude]",
            selectedSubServicesData[i]['dropoff']['latitude'].toString(),
          ));
        }

        if (selectedSubServicesData[i]['dropoff']?['longitude'] != null &&
            selectedSubServicesData[i]['dropoff']['longitude'].isNotEmpty) {
          formData.fields.add(MapEntry(
            "sub_services[$i][dropoff][longitude]",
            selectedSubServicesData[i]['dropoff']['longitude'].toString(),
          ));
        }
      }

      // Loop through termsAndCondition and add only if description is not null or empty
      for (int i = 0; i < termsAndCondition.length; i++) {
        if (termsAndCondition[i]['description'] != null &&
            termsAndCondition[i]['description'].isNotEmpty) {
          formData.fields.add(MapEntry(
            "terms_and_conditions[$i][description]",
            termsAndCondition[i]['description'],
          ));
        }
      }
      for (int i = 0; i < termsAndCondition.length; i++) {
        if (termsAndCondition[i]['description'] != null &&
            termsAndCondition[i]['description'].isNotEmpty) {
          formData.fields.add(MapEntry(
            "terms_and_conditions[$i][description]",
            termsAndCondition[i]['description'],
          ));
        }
      }
      for (var field in formData.fields) {
        print("${field.key}: ${field.value}");
      }
      // Send the request
      final response = await dio.post(
        "https://canbridge.devarch-digital.com/api/customer/order/book/$id",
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
      print("****************************************************************");
      print(response.statusMessage);
      print(response.data);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return Left(
          AddServiceResponseModel.fromJson(response.data),
        );
      } else {
        // Only extract the errors
        String errorMessage = '';

        if (response.data['errors'] != null) {
          // Convert errors map to a string (joining all error messages)
          errorMessage = formatErrorMessages(response.data['errors']);
        }

        return Right(
          Failure(
            status: false,
            message: response.data.toString(),
          ),
        );
      }
    } catch (error) {
      print("****************************************************************");
      print("An error occurred: $error");

      String errorMessage = '';

      if (error is DioException) {
        print("DioError Type: ${error.type}");

        if (error.response != null) {
          print("DioError Status Code: ${error.response?.statusCode}");
          print("DioError Response Data: ${error.response?.data}");

          if (error.response?.data != null &&
              error.response?.data['errors'] != null) {
            errorMessage = formatErrorMessages(error.response?.data['errors']);
          }
        } else {
          print("DioError occurred but no response from the server.");
          errorMessage = error.message ?? 'Network error occurred';
        }
      } else {
        print("Non-Dio error occurred.");
        errorMessage = 'An unexpected error occurred';
      }

      return Right(
        Failure(
          status: false,
          message: "An error occurred: $error",
        ),
      );
    }
  }

  @override
  Future<Either<ServiceDetailsResponseModel, Failure>> getServiceDetails({
    required int id,
  }) async {
    final response = await networkHelper.get(
      "${endPoints.getGigsEndPoint()}/$id",
    );
    return response.fold(
      (success) {
        return Left(
          ServiceDetailsResponseModel.fromJson(
            jsonDecode(success),
          ),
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
  }

  static String formatErrorMessages(Map<String, dynamic> errors) {
    List<String> errorMessages = [];

    errors.forEach((key, value) {
      if (value is List) {
        // Combine all messages in the list
        errorMessages.addAll(value.map((msg) => msg.toString()));
      } else {
        // Just add the message if it's not a list
        errorMessages.add(value.toString());
      }
    });

    return errorMessages.join('\n'); // Join all messages with new lines
  }
}
