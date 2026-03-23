import 'dart:io';

import 'package:canbridge_clean/src/core/generic_response/failure.dart';
import 'package:canbridge_clean/src/data/models/profile_response_model.dart';
import 'package:canbridge_clean/src/data/models/register_response_model.dart';
import 'package:dartz/dartz.dart';

abstract class AuthRepo {
  Future<Either<dynamic, Failure>> login({
    required String email,
    required String password,
  });

  Future<Either<RegisterResponseModel, Failure>> register({
    required String firstname,
    required String lastname,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String phoneNumber,
  });

  Future<Either<dynamic, Failure>> logout();

  Future<Either<ProfileResponseModel, Failure>> profile();

  Future<Either<dynamic, Failure>> updateProfileImage({
    required File imagePath,
  });

  Future<Either<dynamic, Failure>> updateProfile({
    required dynamic body,
  });

  Future<Either<dynamic, Failure>> googleSignIp();
}
