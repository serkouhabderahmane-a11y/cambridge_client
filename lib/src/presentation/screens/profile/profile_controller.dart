import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:get/get.dart';

import '../../../data/models/profile_response_model.dart';
import '../../../domain/auth_repo/auth_repo.dart';
import '../../widgets/toast.dart';
import 'package:path/path.dart';

class ProfileController extends GetxController {
  final AuthRepo authRepo;

  ProfileController({
    required this.authRepo,
  });

  Rx<bool> profileLoading = false.obs;
  Rx<ProfileResponseModel> profileResponseModel = ProfileResponseModel().obs;

  // Text controllers for profile fields
  final Rx<TextEditingController> firstNameController =
      TextEditingController().obs;
  final Rx<TextEditingController> lastNameController =
      TextEditingController().obs;
  final Rx<TextEditingController> emailController = TextEditingController().obs;
  final Rx<TextEditingController> phoneNumberController =
      TextEditingController().obs;
  final Rx<TextEditingController> addressController =
      TextEditingController().obs;

  // Fixed URLs
  RxString url1 = ''.obs;
  RxString url2 = ''.obs;
  RxString url3 = ''.obs;
  RxString url4 = ''.obs;

  // Additional fields
  RxList<String> languages = <String>[].obs;

  Rx<bool> isFirstNameEdit = false.obs;
  Rx<bool> isLastNameEdit = false.obs;
  Rx<bool> isEmailEdit = false.obs;
  Rx<bool> isPhoneNumberEdit = false.obs;
  Rx<bool> isAddressEdit = false.obs;

  Rx<File> selectedImage = Rx<File>(File(""));
  RxString? fileName = ''.obs;

  @override
  Future<void> onInit() async {
    super.onInit();
    handleProfile();
  }

  Future handleProfile() async {
    profileLoading.value = true;
    final response = await authRepo.profile();
    return response.fold(
      (success) {
        profileResponseModel.value = success;

        // Populate profile fields
        firstNameController.value.text =
            profileResponseModel.value.data?.firstName ?? "";
        lastNameController.value.text =
            profileResponseModel.value.data?.lastName ?? "";
        emailController.value.text =
            profileResponseModel.value.data?.email ?? "";
        phoneNumberController.value.text =
            profileResponseModel.value.data?.phoneNumber ?? "";
        addressController.value.text =
            profileResponseModel.value.data?.adress ?? "";

        // Populate additional fields
        languages.assignAll(profileResponseModel.value.data?.languages ?? []);
        url1.value =
            profileResponseModel.value.data?.documents?.certificate ?? "";
        url2.value = profileResponseModel.value.data?.documents?.cv ?? "";
        url3.value = profileResponseModel.value.data?.documents?.id ?? "";
        url4.value = "";

        profileLoading.value = false;
      },
      (r) {
        profileLoading.value = false;
        toastWidget(
          isError: r.status,
          message: r.message,
        );
      },
    );
  }

  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result != null) {
      selectedImage.value = File(result.files.single.path!);
      fileName?.value = basename(selectedImage.value.path);
    }
  }

  Future handleUpdateProfile({
    required dynamic body,
  }) async {
    profileLoading.value = true;
    final response = await authRepo.updateProfile(body: body);
    return response.fold(
      (success) {
        isFirstNameEdit.value = false;
        isLastNameEdit.value = false;
        isEmailEdit.value = false;
        isPhoneNumberEdit.value = false;
        isAddressEdit.value = false;
        handleProfile();
        profileLoading.value = false;
        toastWidget(
          isError: false,
          message: success,
        );
      },
      (r) {
        profileLoading.value = false;
        toastWidget(
          isError: r.status,
          message: r.message,
        );
      },
    );
  }

  Future handleUpdateProfileImage() async {
    profileLoading.value = true;
    final response = await authRepo.updateProfileImage(
      imagePath: selectedImage.value,
    );
    return response.fold(
      (success) {
        profileLoading.value = false;
        toastWidget(
          isError: false,
          message: success,
        );
      },
      (r) {
        profileLoading.value = false;
        toastWidget(
          isError: true,
          message: r.message,
        );
      },
    );
  }
}
