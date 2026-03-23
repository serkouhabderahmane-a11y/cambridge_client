import 'dart:convert';
import 'dart:io';
import 'package:canbridge_clean/src/data/models/order_detail_response_model.dart';
import 'package:canbridge_clean/src/data/models/reviews_response_model.dart';
import 'package:canbridge_clean/src/data/storage/storage_keys.dart';
import 'package:canbridge_clean/src/dependency_injection/di_repo.dart';
import 'package:canbridge_clean/src/domain/orders_repo/orders_repo.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/models/add_service_response_model.dart';
import '../service_detail_flow/drop_location_details.dart';
import '../service_detail_flow/pickup_location_details.dart';

class OrderHistoryController extends GetxController {
  final OrdersRepo ordersRepo;

  OrderHistoryController({
    required this.ordersRepo,
  });
  var visibleCount = 1.obs;

  var serviceDetailsExpandedStates = <int, bool>{}.obs;
  Rx<DateTime?> selectedDate = Rx<DateTime?>(null);

  void updateSelectedDate(DateTime? date) {
    selectedDate.value = date;
  }

  final FocusNode pickUpFocusNode = FocusNode();
  final FocusNode dropOffFocusNode = FocusNode();
  final TextEditingController pickUpController = TextEditingController();
  final TextEditingController dropdownController = TextEditingController();
  Rx<TimeOfDay?> selectedTime = Rx<TimeOfDay?>(null);

  void updateSelectedTime(TimeOfDay time) {
    selectedTime.value = time;
  }

  final TextEditingController commentController = TextEditingController();
  Rx<String> rating = "".obs;
  Rx<ReviewsResponseModel> reviewsResponseModel = ReviewsResponseModel().obs;
  var expandedStates = <int, bool>{}.obs;
  Rx<bool> loading = false.obs;
  Rx<bool> addReviewLoading = false.obs;
  Rx<int> activeStep = 0.obs;
  var orderDetailsSelectedSubServices = <OrderDetailSubServices>[].obs;
  var orderDetailsSelectedSubServiceStates = <int, bool>{}.obs;
  RxList<TextEditingController> orderDetailTermsController =
      <TextEditingController>[
    TextEditingController(),
  ].obs;
  Rx<bool> isChecked = false.obs;
  Rx<File> selectedFile = Rx<File>(
    File(''),
  );
  RxString? fileName = ''.obs;
  Rx<bool> showDetails = false.obs;
  Rx<File> orderDetailSelectedFile = Rx<File>(
    File(''),
  );
/*  Rx<PickUpLocationDetails> pickUpLocationDetails = PickUpLocationDetails(
    description: "",
    latitude: "",
    longitude: "",
  ).obs;
  RxList<PickUpLocationDetails> pickUpLocationDetailsList =
      <PickUpLocationDetails>[].obs;
  RxList<DropLocationDetails> dropLocationDetailsList =
      <DropLocationDetails>[].obs;*/
  Rx<AddServiceResponseModel> addServiceResponseModel =
      AddServiceResponseModel().obs;
  RxMap<int, TextEditingController> pickUpControllers =
      <int, TextEditingController>{}.obs;
  RxMap<int, TextEditingController> dropdownControllers =
      <int, TextEditingController>{}.obs;
  /*Rx<DropLocationDetails> dropLocationDetails = DropLocationDetails(
    description: "",
    latitude: "",
    longitude: "",
  ).obs;*/
  Rx<String> startDate = DateFormat('yyyy-MM-dd')
      .format(
        DateTime.now(),
      )
      .obs;
  Rx<String> completeDate = DateFormat('yyyy-MM-dd')
      .format(
        DateTime.now(),
      )
      .obs;
  Rx<OrderDetailResponseModel> orderDetailResponseModel =
      OrderDetailResponseModel.empty().obs;
  RxList<TextEditingController> negotiatingTermsController =
      <TextEditingController>[].obs;

  @override
  void onClose() {
    // Dispose of the controllers and files
    commentController.dispose();
    for (var controller in orderDetailTermsController) {
      controller.dispose();
    }
    for (var controller in negotiatingTermsController) {
      controller.dispose();
    }
    selectedFile.value = File(''); // Delete the file if needed
    orderDetailSelectedFile.value =
        File(''); // Delete the selected file if needed

    // Perform any other necessary cleanup

    super.onClose();
  }

  void initializeLocationLists(int length) {
    /*  pickUpLocationDetailsList.value = List<PickUpLocationDetails>.generate(
      length,
      (_) => PickUpLocationDetails(),
    );
    dropLocationDetailsList.value = List<DropLocationDetails>.generate(
      length,
      (_) => DropLocationDetails(),
    );*/
  }

  TextEditingController getPickUpController(int index) {
    if (!pickUpControllers.containsKey(index)) {
      pickUpControllers[index] = TextEditingController();
    }
    return pickUpControllers[index]!;
  }

  TextEditingController getDropdownController(int index) {
    if (!dropdownControllers.containsKey(index)) {
      dropdownControllers[index] = TextEditingController();
    }
    return dropdownControllers[index]!;
  }

  Future getOrderDetails({
    required int id,
  }) async {
    loading.value = true;
    final response = await ordersRepo.getOrderDetails(
      id: id,
    );
    return response.fold(
      (success) {
        orderDetailResponseModel.value = success;
        initializeLocationLists(
            orderDetailResponseModel.value.subServices?.length ?? 0);

        loading.value = false;
      },
      (r) {
        loading.value = false;
        toastWidget(
          isError: r.status,
          message: r.message,
        );
      },
    );
  }

  Future getProviderReviews({
    required String id,
  }) async {
    addReviewLoading.value = true;
    final response = await ordersRepo.getReviews(
      id: id,
    );
    return response.fold(
      (success) {
        addReviewLoading.value = false;
        reviewsResponseModel.value = success;
      },
      (r) {
        addReviewLoading.value = false;
        toastWidget(
          isError: r.status,
          message: r.message,
        );
      },
    );
  }

  Future addOrderReview() async {
    addReviewLoading.value = true;
    final response = await ordersRepo.addOrderReview(
      id: orderDetailResponseModel.value.id.toString(),
      rating: rating.value,
      comment: commentController.text,
    );
    return response.fold(
      (success) {
        success;
        addReviewLoading.value = false;
        toastWidget(
          isError: false,
          message: "Your review has been submitted successfully",
        );
      },
      (r) {
        addReviewLoading.value = false;
        toastWidget(
          isError: r.status,
          message: r.message,
        );
      },
    );
  }

  void toggleSubServiceSelection(
      OrderDetailSubServices subService, bool isSelected) {
    if (isSelected) {
      orderDetailsSelectedSubServices.add(subService);
      orderDetailsSelectedSubServiceStates[subService.id ?? 0] = true;
    } else {
      orderDetailsSelectedSubServices.remove(subService);
      orderDetailsSelectedSubServiceStates[subService.id ?? 0] = false;
    }
  }

  Future bookOrder({
    required String id,
    required bool update,
  }) async {
    loading.value = true;
    List<Map<String, dynamic>> selectedSubServicesData =
        orderDetailsSelectedSubServices.map((subService) {
      int index = orderDetailsSelectedSubServices.indexOf(subService);
      return {
        "id": subService.category?.id.toString() ?? "",
        // Assuming sub-service has an 'id' field
        "category_id": subService.category?.id.toString() ?? "",
        // Assuming sub-service has 'category_id'
        /* "pickup": {
          "address": (pickUpLocationDetailsList.isEmpty ||
                  index >= pickUpLocationDetailsList.length || // Add this check
                  pickUpLocationDetailsList[index].description == null)
              ? getPickUpController(index).text ?? ""
              : pickUpLocationDetailsList[index].description,
          "latitude": index < pickUpLocationDetailsList.length
              ? pickUpLocationDetailsList[index].latitude
              : null,
          "longitude": index < pickUpLocationDetailsList.length
              ? pickUpLocationDetailsList[index].longitude
              : null,
        },
        "dropoff": {
          "address": (dropLocationDetailsList.isEmpty ||
                  index >= dropLocationDetailsList.length || // Add this check
                  dropLocationDetailsList[index].description == null)
              ? getDropdownController(index).text ?? ""
              : dropLocationDetailsList[index].description,
          "latitude": index < dropLocationDetailsList.length
              ? dropLocationDetailsList[index].latitude
              : null, // Add null check if index is out of bounds
          "longitude": index < dropLocationDetailsList.length
              ? dropLocationDetailsList[index].longitude
              : null, // Add null check if index is out of bounds
        }*/
      };
    }).toList();

    // 2. Prepare terms_and_conditions data
    List<Map<String, dynamic>> termsAndConditionsData =
        negotiatingTermsController.map((controller) {
      return {
        "description": controller.text,
      };
    }).toList();
    // File selectedProof =
    //     (selectedFile.value.path.isEmpty || !selectedFile.value.existsSync())
    //         ? (orderDetailResponseModel.value.proof != null &&
    //                 orderDetailResponseModel.value.proof?.isNotEmpty == true
    //             ? File(orderDetailResponseModel.value.proof ??
    //                 "") // Convert proof string to File
    //             : File('')) // Fallback in case proof is null or empty
    //         : selectedFile.value;
    final response = await ordersRepo.bookOrder(
      endDate: DateFormat('yyyy-MM-dd').format(
        DateTime.tryParse(
              completeDate.value,
            ) ??
            DateTime.now(),
      ),
      proof: selectedFile.value,
      startDate: DateFormat('yyyy-MM-dd').format(
        DateTime.tryParse(
              startDate.value,
            ) ??
            DateTime.now(),
      ),
      selectedSubServicesData: selectedSubServicesData,
      termsAndCondition: termsAndConditionsData,
      id: id,
      update: update,
    );
    return response.fold(
      (success) {
        activeStep.value++;
        addServiceResponseModel.value = AddServiceResponseModel();
        addServiceResponseModel.value = success;

        loading.value = false;
      },
      (r) {
        loading.value = false;
        toastWidget(
          isError: r.status,
          message: r.message,
        );
      },
    );
  }

  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.any,
    );

    if (result != null) {
      selectedFile.value = File(result.files.single.path!);
      // Extract the file name
      fileName?.value = basename(selectedFile.value.path);
    }
  }

  Map<String, dynamic>? paymentIntent;

  Future<String?> getOrCreateCustomer({
    required String email,
    required String name,
    required String phone,
  }) async {
    try {
      print("00");
      var existingCustomerId = await getStoredCustomerId(email);
      if (existingCustomerId != null) return existingCustomerId;
      print("000");
      /* if (!dotenv.isInitialized) {
        await dotenv.load();
      }*/
      // Create a new customer
      var response = await http.post(
        Uri.parse('https://api.stripe.com/v1/customers'),
        headers: {
          'Authorization': 'Bearer ${dotenv.env['STRIPE_SECRET']}',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'email': email,
          'name': name,
          'phone': phone,
        },
      );
      print(response.body);
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        await storeCustomerId(email, data['id']); // Store for future use
        return data['id'];
      }
    } catch (e) {
      print("Error retrieving/creating customer: $e");
    }
    return null;
  }

  Future<String?> createPaymentMethod() async {
    try {
      CardDetails(
        number: "4242424242424242",
        expirationMonth: 12,
        expirationYear: 2025,
        cvc: "123",
      );
      final paymentMethod = await Stripe.instance.createPaymentMethod(
        params: const PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(
            billingDetails: BillingDetails(
              name: "Jaafar2 Ahmed",
              email: "jaafar2.ahmed@example.com",
              phone: "+1234767890",
            ),
          ),
        ),
      );

      print("Payment Method ID: ${paymentMethod.id}");
      return paymentMethod.id;
    } catch (e) {
      toastWidget(
        message: "Error creating payment method: $e",
        isError: true,
      );
      print("Error creating payment method: $e");
      return null;
    }
  }

  Future<bool> attachPaymentMethodToCustomer(
      String customerId, String paymentMethodId) async {
    try {
      // Fetch payment method details
      var response = await http.get(
        Uri.parse('https://api.stripe.com/v1/payment_methods/$paymentMethodId'),
        headers: {
          'Authorization': 'Bearer ${dotenv.env['STRIPE_SECRET']}',
        },
      );
      print(response.body);
      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        // Check if the payment method is already attached to a customer
        if (data['customer'] != null) {
          if (data['customer'] == customerId) {
            print("Payment Method is already attached to this customer.");
            return true; // No need to attach again
          } else {
            print("Payment Method is already attached to another customer.");
            return false; // Cannot attach it to a different customer
          }
        }
      }

      // Attach the payment method if not already linked
      var attachResponse = await http.post(
        Uri.parse(
            'https://api.stripe.com/v1/payment_methods/$paymentMethodId/attach'),
        headers: {
          'Authorization': 'Bearer ${dotenv.env['STRIPE_SECRET']}',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'customer': customerId,
        },
      );

      if (attachResponse.statusCode == 200) {
        print("Payment Method successfully attached to Customer.");
        return true;
      } else {
        print("Error attaching payment method: ${attachResponse.body}");
        return false;
      }
    } catch (e) {
      print("Exception attaching payment method: $e");
      return false;
    }
  }

// Function to create a Payment Intent
  Future<Map<String, dynamic>?> createPaymentIntent(
      String customerId, String paymentMethodId) async {
    try {
      Map<String, dynamic> body = {
        'amount': "1555",
        'currency': 'USD',
        'customer': customerId, // Use the customer ID
        'payment_method': paymentMethodId,
        'confirm': 'true', // Automatically confirm the payment
      };

      var response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        headers: {
          'Authorization': 'Bearer ${dotenv.env['STRIPE_SECRET']}',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );

      print("Stripe API Response: ${response.body}");
      return json.decode(response.body);
    } catch (err) {
      print("Error creating payment intent: $err");
      return null;
    }
  }

// Function to make the payment
  Future<bool> makePayment({required int id}) async {
    try {
      String? customerId = await getOrCreateCustomer(
          email: "jaafar5.ahmed@example.com",
          name: "Jaafar5 Ahmed",
          phone: "+1234867890");
      if (customerId == null) return false;

      String? paymentMethodId = await createPaymentMethod();
      if (paymentMethodId == null) return false;
      final String url =
          "https://canbridge.devarch-digital.com/api/customer/order/$id/pay-remaining";
      String token =
          'Bearer ${storage.getString(key: StorageKeys.accessToken)}';

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": token,
          'Accept': 'application/json',
        },
        body: jsonEncode({"payment_method_id": paymentMethodId}),
      );

      if (response.statusCode == 200) {
        print("Payment successful: ${response.body}");
      } else {
        print("Error: ${response.statusCode}, ${response.body}");
      }
      return true;
    } catch (e) {
      print("Error making payment: $e");
      return false;
    }
  }

  Future<void> storeCustomerId(String email, String customerId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("stripe_customer_$email", customerId);
  }

  Future<String?> getStoredCustomerId(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("stripe_customer_$email");
  }

  void showPaymentSnackBar(String message, IconData icon, Color color) {
    /* Get.snackbar(
      '',
      message,
      icon: Icon(icon, color: color, size: 30.0),
      snackPosition: SnackPosition.TOP, // You can also use SnackPosition.BOTTOM
      backgroundColor: Colors.black.withOpacity(0.8),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );*/
    print(message);
  }
}
