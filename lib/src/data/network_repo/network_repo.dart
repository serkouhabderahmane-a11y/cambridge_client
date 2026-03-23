import 'package:canbridge_clean/src/core/generic_response/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;

abstract class NetworkRepo {
  Future<Map<String, dynamic>?> get({
    required String url,
    required bool haveToken,
  });

  Future<Map<String, dynamic>?> post({
    required String url,
    required dynamic body,
    required bool haveToken,
  });

  Future<Map<String, dynamic>?> saveProfileImage({
    required String fileName,
  });
}

abstract class NetworkHelper {
  Future<Either<String, Failure>> get(
    String url, {
    Map<String, String>? headers,
  });

  Future<Either<String, Failure>> post(
    String url, {
    Map<String, String>? headers,
    body,
    encoding,
    bool modifyHeader = true,
    bool encodeBody = true,
  });

  Future<Either<String, Failure>> multipart(
    String url, {
    Map<String, String>? headers,
    body,
    files,
  });

  Future<Either<String, Failure>> delete(
    String url, {
    Map<String, String>? headers,
  });

  Future<Either<String, Failure>> put(
    String url, {
    Map<String, String>? headers,
    body,
    encoding,
  });

  Map<String, String> appendHeader({
    Map<String, String>? headers,
  });

  Either<String, Failure> handleResponse({
    http.Response response,
  });
}
