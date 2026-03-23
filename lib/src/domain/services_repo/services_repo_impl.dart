import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/data/network_repo/network_endpoints.dart';
import 'package:canbridge_clean/src/data/network_repo/network_repo.dart';
import 'package:canbridge_clean/src/data/storage/storage_keys.dart';
import 'package:canbridge_clean/src/data/storage/storage_repo.dart';
import 'package:canbridge_clean/src/domain/services_repo/services_repo.dart';
import 'package:canbridge_clean/src/presentation/screens/home/home.dart';
import 'package:canbridge_clean/src/presentation/screens/login/login.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:geolocator/geolocator.dart';

class ServicesRepoImpl extends ServicesRepo {
  final NetworkHelper networkHelper;

  ServicesRepoImpl({
    required this.networkHelper,
    required this.storage,
  });

  NetworkEndPoints endPoints = NetworkEndPoints();
  final StorageRepo storage;

  @override
  Future initialSetting() async {
    try {
      bool? hasToken = storage.contains(StorageKeys.accessToken);
      if (hasToken == true) {
        String? token = storage.getString(
          key: StorageKeys.accessToken,
        );
        if (/*token != null && token.isNotEmpty && token != ""*/ false) {
          navigatorKey.currentState?.pushReplacementNamed(HomeScreen.routeName);
        } else {
          navigatorKey.currentState
              ?.pushReplacementNamed(LoginScreen.routeName);
        }
      } else {
        navigatorKey.currentState?.pushReplacementNamed(LoginScreen.routeName);
      }
    } catch (error) {
      toastWidget(message: error.toString(), isError: true);
    }
  }

  @override
  Future<geo.Position> getCurrentPosition() async {
    bool serviceEnabled;
    geo.LocationPermission permission;
    serviceEnabled = await geo.Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      toastWidget(
          isError: true, message: "_messages.locationServicesDisabledMessage");
    }

    permission = await geo.Geolocator.checkPermission();
    if (permission == geo.LocationPermission.denied) {
      permission = await geo.Geolocator.requestPermission();
      if (permission == geo.LocationPermission.denied) {
        toastWidget(
            isError: true,
            message: "_messages.locationPermissionDeniedMessage");
      }
    }

    if (permission == geo.LocationPermission.deniedForever) {
      toastWidget(isError: true, message: "Location services are disabled.");
      toastWidget(
          isError: true, message: "_messages.locationDeniedForeverMessage");
    }

    return await geo.Geolocator.getCurrentPosition();
  }

  @override
  Future<String> getLocationName() async {
    try {
      Position position = await getCurrentPosition();
      List<Placemark> placeMarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      Placemark place = placeMarks[0];
      return "${place.locality}, ${place.country}";
    } catch (e) {
      return "Error: $e";
    }
  }
}
