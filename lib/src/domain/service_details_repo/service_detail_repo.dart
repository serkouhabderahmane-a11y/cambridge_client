import 'dart:io';

import 'package:canbridge_clean/src/core/generic_response/failure.dart';
import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';
import 'package:dartz/dartz.dart';

import '../../data/models/add_service_response_model.dart';

abstract class ServiceDetailRepo {
  Future<Either<AddServiceResponseModel, Failure>> bookService({
    required List<Map<String, dynamic>> termsAndCondition,
    required List<Map<String, dynamic>> selectedSubServicesData,
    required File proof,
    required String startDate,
    required String endDate,
    required int id,
    required String StripeID,
  });

  Future<Either<ServiceDetailsResponseModel, Failure>> getServiceDetails(
      {required int id});
}
