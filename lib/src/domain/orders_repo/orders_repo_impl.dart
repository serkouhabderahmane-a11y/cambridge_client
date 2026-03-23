import 'dart:convert';
import 'dart:io';

import 'package:canbridge_clean/src/core/generic_response/failure.dart';
import 'package:canbridge_clean/src/data/models/all_orders_response_model.dart';
import 'package:canbridge_clean/src/data/models/order_detail_response_model.dart';
import 'package:canbridge_clean/src/data/models/reviews_response_model.dart';
import 'package:canbridge_clean/src/data/network_repo/network_endpoints.dart';
import 'package:canbridge_clean/src/data/network_repo/network_repo.dart';
import 'package:canbridge_clean/src/data/storage/storage_repo.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as path;
import '../../core/generic_response/success.dart';
import '../../data/models/add_service_response_model.dart';
import '../../data/storage/storage_keys.dart';
import '../service_details_repo/service_detail_repo_impl.dart';
import 'orders_repo.dart';

class OrdersRepoImpl extends OrdersRepo {
  final NetworkHelper networkHelper;

  OrdersRepoImpl({
    required this.networkHelper,
    required this.storage,
  });

  NetworkEndPoints endPoints = NetworkEndPoints();
  final StorageRepo storage;

  @override
  Future<Either<AllOrdersResponseModel, Failure>> getAllOrders() async {
    try {
      final response = await networkHelper.get(
        endPoints.getAllOrdersEndPoint(),
      );
      return response.fold(
        (success) {
          return Left(
            AllOrdersResponseModel.fromJson(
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
    } catch (e) {
      return Right(
        Failure(
          status: false,
          message: "Something went wrong",
        ),
      );
    }
  }

  @override
  Future<Either<OrderDetailResponseModel, Failure>> getOrderDetails({
    required int id,
  }) async {
    print(id);
    try {
      final response = await networkHelper.get(
        "${endPoints.getOrderDetailsEndPoint()}$id",
      );
      return response.fold(
        (success) {
          return Left(
            OrderDetailResponseModel.fromJson(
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
    } catch (e) {
      return Right(
        Failure(
          status: false,
          message: "Something went wrong",
        ),
      );
    }
  }

  @override
  Future<Either<Success, Failure>> addOrderReview({
    required String id,
    required String rating,
    required String comment,
  }) async {
    try {
      final response = await networkHelper.post(
        endPoints.getOrderReview(),
        body: {
          "order_id": id,
          "rating": rating,
          "content": comment,
        },
      );
      return response.fold(
        (success) {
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
    } catch (e) {
      return Right(
        Failure(
          status: false,
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<dynamic, Failure>> bookOrder({
    required String id,
    required List<Map<String, dynamic>> termsAndCondition,
    required List<Map<String, dynamic>> selectedSubServicesData,
    required File proof,
    required String startDate,
    required String endDate,
    required bool update,
  }) async {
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
          formData.fields.add(
            MapEntry(
              "sub_services[$i][dropoff][longitude]",
              selectedSubServicesData[i]['dropoff']['longitude'].toString(),
            ),
          );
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
      for (var field in formData.fields) {
        print("${field.key}: ${field.value}");
      }
      formData.fields.add(
        const MapEntry(
          "_method",
          "PUT",
        ),
      );
      // Send the request
      final response = await dio.post(
        "https://canbridge.devarch-digital.com/api/customer/order/$id",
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
      if (response.statusCode == 200) {
        return Left(
          AddServiceResponseModel.fromJson(
            response.data,
          ),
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
            message: errorMessage.isEmpty ? 'Unknown error 4' : errorMessage,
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
          message: errorMessage.isEmpty ? 'Unknown error 3' : errorMessage,
        ),
      );
    }
  }

  @override
  Future<Either<ReviewsResponseModel, Failure>> getReviews({
    required String id,
  }) async {
    final response = await networkHelper.get(
      endPoints.getProviderReview(
        id: id,
      ),
    );
    return response.fold(
      (success) {
        return Left(
          ReviewsResponseModel.fromJson(
            jsonDecode(
              success,
            ),
          ),
        );
      },
      (r) {
        return Right(
          Failure(
            message: r.message,
            status: r.status,
          ),
        );
      },
    );
  }
}
