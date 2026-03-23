import 'package:canbridge_clean/src/data/models/add_service_response_model.dart';
import 'package:canbridge_clean/src/data/models/all_services_response_model.dart';
import 'package:canbridge_clean/src/domain/gig_repo/gig_repo.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:get/get.dart';

class HomeController extends GetxController {
  final GigRepo gigRepo;

  HomeController({
    required this.gigRepo,
  });
  final TextEditingController searchController = TextEditingController();
  Rx<String> searchQuery = ''.obs;
  Rx<AllServicesResponseModel> allServicesResponseModel =
      AllServicesResponseModel().obs;
  Rx<bool> servicesLoading = false.obs;

  RxList<Category> categories = <Category>[].obs;
  Rx<bool> categoriesLoading = false.obs;
  void onSearchTextChanged(String query) {
    searchQuery.value = query; // Update reactive variable
  }

  @override
  Future<void> onInit() async {
    super.onInit();
    handleGetGigs();
    handleGetCategories();
    searchController.addListener(() {
      onSearchTextChanged(searchController.text);
    });
  }

  String? getString({
    required String key,
  }) {
    return gigRepo.getString(
      key: key,
    );
  }

  Future handleGetGigs() async {
    servicesLoading.value = true;
    final response = await gigRepo.getGigs();
    print("getting gigs");
    return response.fold(
      (success) {
        allServicesResponseModel.value = success;
        servicesLoading.value = false;
      },
      (error) {
        servicesLoading.value = false;
        /*toastWidget(
          isError: error.status,
          message: error.message,
        );*/
      },
    );
  }

  Future handleGetGigsFiltred(Map<String, dynamic> map) async {
    print("////////////////////////////////////");
    print(map);
    servicesLoading.value = true;
    allServicesResponseModel.value = AllServicesResponseModel();
    final response = await gigRepo.getGigsFiltred(map);
    return response.fold(
      (success) {
        allServicesResponseModel.value = success;
        servicesLoading.value = false;
      },
      (error) {
        servicesLoading.value = false;
        toastWidget(
          isError: error.status,
          message: error.message,
        );
      },
    );
  }

  Future handleGetCategories() async {
    categoriesLoading.value = true;
    final response = await gigRepo.getCategories();
    return response.fold(
      (categoriesList) {
        // categoriesList is now a List<Category> from the Left response
        categories.value = categoriesList; // Directly assign it to your Rx list
        categoriesLoading.value = false;
        print(categories); // Print to confirm the categories
      },
      (error) {
        categoriesLoading.value = false;
        toastWidget(
          isError: error.status,
          message: error.message,
        );
      },
    );
  }
}
