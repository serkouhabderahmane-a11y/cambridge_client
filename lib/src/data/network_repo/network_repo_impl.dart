import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/core/generic_response/failure.dart';
import 'package:canbridge_clean/src/data/storage/storage_keys.dart';
import 'package:canbridge_clean/src/dependency_injection/di_repo.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/messages.dart';
import '../../presentation/widgets/toast.dart';
import 'network_endpoints.dart';
import 'network_repo.dart';

class NetworkRepoImpl extends NetworkRepo {
  final Messages _messages = Messages();
  NetworkEndPoints endPoints = NetworkEndPoints();

  @override
  Future<Map<String, dynamic>?> get({
    required String url,
    required bool haveToken,
  }) async {
    var completeUrl = Uri.parse("");
    var requestHeader = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (haveToken) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      String token = prefs.getString('tokenClient').toString();

      requestHeader['Authorization'] = 'Bearer $token';
    }
    try {
      var response = await http.get(completeUrl, headers: requestHeader);
      final Map<String, dynamic> mapResponse = json.decode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return mapResponse;
      } else {
        toastWidget(
          message: mapResponse['message'],
          isError: true,
        );
        return null;
      }
    } catch (error) {
      log("$error", name: "error");
      toastWidget(
        message: _messages.errorMessage,
        isError: true,
      );
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>?> post({
    required String url,
    required dynamic body,
    required bool haveToken,
  }) async {
    var completeUrl = Uri.parse("");
    var jsonBody = jsonEncode(body);
    var requestHeader = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (haveToken) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      String token = prefs.getString('tokenClient').toString();

      requestHeader['Authorization'] = 'Bearer $token';
    }
    try {
      var response = await http.post(
        completeUrl,
        headers: requestHeader,
        body: jsonBody,
      );

      final Map<String, dynamic> mapResponse = json.decode(
        response.body,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return mapResponse;
      } else {
        toastWidget(
          message: mapResponse['message'],
          isError: true,
        );
        return null;
      }
    } catch (error) {
      toastWidget(
        message: _messages.errorMessage,
        isError: true,
      );
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>?> saveProfileImage({
    required String fileName,
  }) async {
    var url = Uri.parse("");
    try {
      final request = http.MultipartRequest('POST', url)
        ..headers['Accept'] = 'application/json'
        ..headers['Authorization'] = 'Bearer ${constants.token}';
      request.fields['_method'] = "PUT";
      final multipartFile =
          await imageFileToMultipartFile('profile_picture', fileName);

      request.files.add(multipartFile);

      log("${request.fields}", name: "request fields");
      log("${request.files}", name: "request files");
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final Map<String, dynamic>? mapResponse = json.decode(response.body);
      log("$mapResponse", name: "response");
      if (response.statusCode == 200 || response.statusCode == 201) {
        return mapResponse;
      }

      return null;
    } catch (error) {
      log("$error", name: "error");
      toastWidget(message: _messages.errorMessage, isError: true);
      return null;
    }
  }

  Future<http.MultipartFile> imageFileToMultipartFile(
      String elementName, String image) async {
    final mimeType = MediaType('image', '*');

    final multipartFile = http.MultipartFile.fromPath(
      elementName,
      image,
      contentType: mimeType,
    );

    return multipartFile;
  }
}

class NetworkHelperImpl extends NetworkHelper {
  final Messages _messages = Messages();
  
  NetworkHelperImpl();

  @override
  Future<Either<String, Failure>> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: appendHeader(headers: headers),
      );
      return handleResponse(response: response);
    } catch (e) {
      return Right(
        Failure(
          status: false,
          message: _messages.tryAgainMessage,
        ),
      );
    }
  }

  @override
  Future<Either<String, Failure>> post(
    String url, {
    Map<String, String>? headers,
    body,
    encoding,
    bool modifyHeader = true,
    bool encodeBody = true,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        body: encodeBody ? json.encode(body) : body,
        headers: modifyHeader ? appendHeader(headers: headers) : headers,
        encoding: encoding,
      );

      return handleResponse(
        response: response,
        requestBody: json.encode(body),
      );
    } catch (e) {
      return Right(
        Failure(
          status: false,
          message: _messages.tryAgainMessage,
        ),
      );
    }
  }

  @override
  Future<Either<String, Failure>> multipart(
    String url, {
    Map<String, String>? headers,
    body,
    files,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(url),
      );
      body != null
          ? body.forEach((key, value) => request.fields[key] = value)
          : () {};
      headers != null
          ? headers.forEach((key, value) => request.headers[key] = value)
          : () {};
      if (files != null) {
        // If `files` is a single file path (String)
        if (files is String) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'file', // Use appropriate key (like 'profile_picture')
              files,
            ),
          );
        }
        // If `files` is a Map (multiple files with keys)
        else if (files is Map<String, dynamic>) {
          for (final entry in files.entries) {
            final name = entry.key;
            final file = entry.value;

            if (file is String) {
              // Handle file paths
              request.files.add(
                await http.MultipartFile.fromPath(
                  name,
                  file,
                ),
              );
            } else if (file is XFile) {
              // Handle XFile (picked image)
              final bytes = await file.readAsBytes();
              request.files.add(
                http.MultipartFile.fromBytes(
                  name,
                  bytes,
                  filename: file.name,
                  contentType: MediaType('image', 'jpg'),
                ),
              );
            } else if (file is File) {
              // Handle File (direct file object)
              final mimeType = lookupMimeType(file.path);
              final mimeTypeData = mimeType?.split('/');
              request.files.add(
                await http.MultipartFile.fromPath(
                  name,
                  file.path,
                  contentType: MediaType(mimeTypeData![0], mimeTypeData[1]),
                ),
              );
            }
          }
        }
      } else {
        return Right(
          Failure(
            status: false,
            message: 'Unsupported file type',
          ),
        );
      }

      http.StreamedResponse response = await request.send();

      String responseText = await response.stream.bytesToString();

      final int statusCode = response.statusCode;

      if (statusCode >= 400) {
        //Map<String, String> errorJson = jsonDecode(responseText);

        return Right(
          Failure(
            status: false,
            message: 'Something went wrong',
          ),
        );
      } else {
        return Left(responseText);
      }
    } catch (e) {
      return Right(
        Failure(
          status: false,
          message: _messages.tryAgainMessage,
        ),
      );
    }
  }

  @override
  Future<Either<String, Failure>> delete(
    String url, {
    Map<String, String>? headers,
  }) async {
    return http
        .delete(Uri.parse(url), headers: appendHeader(headers: headers))
        .then((http.Response response) {
      return handleResponse(response: response);
    });
  }

  @override
  Future<Either<String, Failure>> put(
    String url, {
    Map<String, String>? headers,
    body,
    encoding,
  }) async {
    return http
        .put(
      Uri.parse(url),
      body: json.encode(body),
      headers: headers ?? appendHeader(headers: headers),
      encoding: encoding,
    )
        .then(
      (http.Response response) {
        return handleResponse(response: response);
      },
    );
  }

  @override
  Either<String, Failure> handleResponse({
    http.Response? response,
    String? requestBody,
  }) {
    final int statusCode = response!.statusCode;

    if (statusCode >= 400) {
      Map<String, dynamic> errorJson = {};
      String responseMessage = '';
      Map<String, dynamic>? validationErrors;

      try {
        errorJson = jsonDecode(response.body.toString());
        responseMessage = errorJson['message'] ?? '';
        validationErrors = errorJson['errors'] as Map<String, dynamic>?;
      } catch (e) {
        responseMessage = 'Something went wrong';
      }

      if (responseMessage.isEmpty) {
        responseMessage = _getMessageForStatusCode(statusCode);
      }

      return Right(
        Failure(
          status: false,
          message: responseMessage,
          errors: validationErrors,
          statusCode: statusCode,
        ),
      );
    } else {
      return Left(response.body.toString());
    }
  }

  String _getMessageForStatusCode(int statusCode) {
    switch (statusCode) {
      case 400:
        return _messages.status400ErrorMessage;
      case 401:
        return _messages.status401ErrorMessage;
      case 403:
        return _messages.status403ErrorMessage;
      case 404:
        return _messages.status404ErrorMessage;
      case 422:
        return 'Validation failed. Please check your input.';
      case 429:
        return 'Too many requests. Please try again later.';
      case 500:
      case 502:
      case 503:
      case 504:
        return _messages.status500ErrorMessage;
      default:
        return _messages.errorMessage;
    }
  }

  @override
  Map<String, String> appendHeader({
    Map<String, String>? headers,
    bool refresh = false,
  }) {
    try {
      headers ??= <String, String>{};
      headers["Authorization"] =
          'Bearer ${storage.getString(key: StorageKeys.accessToken)}';
      headers["Content-Type"] = "application/json";
      headers["Accept"] = "application/json";
    } catch (e) {
      debugPrint(e.toString());
    }

    return headers!;
  }
}
