import 'dart:io';

import 'package:canbridge_clean/src/core/generic_response/failure.dart';
import 'package:canbridge_clean/src/core/generic_response/success.dart';
import 'package:canbridge_clean/src/data/models/all_orders_response_model.dart';
import 'package:canbridge_clean/src/data/models/order_detail_response_model.dart';
import 'package:canbridge_clean/src/data/models/reviews_response_model.dart';
import 'package:dartz/dartz.dart';

abstract class OrdersRepo {
  Future<Either<AllOrdersResponseModel, Failure>> getAllOrders();

  Future<Either<OrderDetailResponseModel, Failure>> getOrderDetails({
    required int id,
  });

  Future<Either<Success, Failure>> addOrderReview({
    required String id,
    required String rating,
    required String comment,
  });

  Future<Either<ReviewsResponseModel, Failure>> getReviews({
    required String id,
  });

  Future<Either<dynamic, Failure>> bookOrder({
    required String id,
    required List<Map<String, dynamic>> termsAndCondition,
    required List<Map<String, dynamic>> selectedSubServicesData,
    required File proof,
    required String startDate,
    required String endDate,
    required bool update,
  });
}
