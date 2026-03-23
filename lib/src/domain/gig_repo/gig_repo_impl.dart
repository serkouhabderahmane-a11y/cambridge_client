import 'dart:convert';
import 'package:canbridge_clean/src/core/generic_response/failure.dart';
import 'package:canbridge_clean/src/data/models/add_service_response_model.dart';
import 'package:canbridge_clean/src/data/models/all_services_response_model.dart';
import 'package:canbridge_clean/src/data/network_repo/network_endpoints.dart';
import 'package:canbridge_clean/src/data/network_repo/network_repo.dart';
import 'package:canbridge_clean/src/data/storage/storage_repo.dart';
import 'package:canbridge_clean/src/domain/gig_repo/gig_repo.dart';
import 'package:dartz/dartz.dart';


class GigRepoImpl extends GigRepo {
  final NetworkHelper networkHelper;

  GigRepoImpl({
    required this.networkHelper,
    required this.storage,
  });

  NetworkEndPoints endPoints = NetworkEndPoints();
  final StorageRepo storage;

  @override
  Future<Either<AllServicesResponseModel, Failure>> getGigs() async {
    try {
      final response = await networkHelper.get(
        endPoints.getGigsEndPoint(),
      );
      return response.fold(
        (success) {
          return Left(
            AllServicesResponseModel.fromJson(
              jsonDecode(success),
            ),
          );
        },
        (error) {
          return Right(
            Failure(
              status: error.status,
              message: error.message,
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
  Future<Either<AllServicesResponseModel, Failure>> getGigsFiltred(
      Map<String, dynamic> parameters) async {
    try {
      // Filter out null values to prevent invalid queries
      final filteredParams = parameters
          .map((key, value) => MapEntry(key, value?.toString() ?? ''));

      // Construct the URI with query parameters
      final uri = Uri.parse(endPoints.getGigsEndPoint())
          .replace(queryParameters: filteredParams)
          .toString();

      // Make GET request
      final response = await networkHelper.get(uri);

      return response.fold(
        (success) => Left(
          AllServicesResponseModel.fromJson(jsonDecode(success)),
        ),
        (error) => Right(
          Failure(
            status: error.status,
            message: error.message,
          ),
        ),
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
  Future<Either<List<Category>, Failure>> getCategories() async {
    try {
      final response = await networkHelper.get(
        endPoints.getCategoriesEndPoint(), // Endpoint to fetch categories
      );
      print(response);
      return response.fold(
        (success) {
          // Assuming the success is a JSON list of categories
          List<Category> categories = (jsonDecode(success)['data'] as List)
              .map((data) => Category.fromJson(data))
              .toList();

          return Left(categories); // Return categories if successful
        },
        (error) {
          return Right(
            Failure(
              status: error.status,
              message: error.message,
            ),
          ); // Return failure if error occurs
        },
      );
    } catch (error) {
      return Right(
        Failure(
          status: false,
          message: "Something went wrong while fetching categories.",
        ),
      ); // Return failure if any exception occurs
    }
  }

  @override
  String? getString({
    required String key,
  }) {
    return storage.getString(
      key: key,
    );
  }
}
