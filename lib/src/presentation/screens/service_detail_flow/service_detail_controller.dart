import 'dart:convert';
import 'dart:io';
import 'package:canbridge_clean/src/data/storage/storage_keys.dart';
import 'package:canbridge_clean/src/dependency_injection/di_repo.dart';
import 'package:canbridge_clean/src/domain/service_details_repo/service_detail_repo.dart';
import 'package:canbridge_clean/src/presentation/screens/service_detail_flow/pickup_location_details.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/models/add_service_response_model.dart';
import '../../../data/models/service_details_response_model.dart';
import 'drop_location_details.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';

class ServiceDetailController extends GetxController {
  ServiceDetailController({
    required this.serviceDetailRepo,
  });
  //Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  RxList<DateTime?> selectedDate = <DateTime?>[null].obs;
  @override
  void onInit() {
    super.onInit();
    Stripe.instance.applySettings();
    print('Controller initialized');
  }

  void updateSelectedDate(DateTime? date, index) {
    selectedDate[index] = date;
  }

  final FocusNode pickUpFocusNode = FocusNode();
  final FocusNode dropOffFocusNode = FocusNode();
  RxList<TextEditingController> pickUpController = [
    TextEditingController(),
  ].obs;
  RxList<TextEditingController> dropdownController = [
    TextEditingController(),
  ].obs;
  //RxList<TimeOfDay?> selectedTime = Rx<TimeOfDay?>(null);
  //RxList<TimeOfDay?> selectedTime = [null].obs;
  RxList<TimeOfDay?> selectedTime = <TimeOfDay?>[null].obs;

  void updateSelectedTime(TimeOfDay time, int index) {
    selectedTime[index] = time;
  }

  final ServiceDetailRepo serviceDetailRepo;

  double calculateTotalPrice() {
    // Sum up the price of all selected options
    double totalSelectedOptionsPrice = selectedSubServices
        .where((option) => true) // Filter selected options
        .fold(0.0,
            (sum, option) => sum + (option.price ?? 0)); // Add their prices

    return totalSelectedOptionsPrice;
  }

  var currentTermIndex = 0.obs;
  var visibleCount = 1.obs;
  Rx<bool> isChecked = false.obs;
  Rx<bool> showDetails = false.obs;
  Rx<bool> serviceDetailsLoading = false.obs;
  Rx<bool> bookServiceLoading = false.obs;
  Rx<int> activeStep = 0.obs;
  Rx<int> currentServiceIndex = 0.obs;
  var serviceDetailsExpandedStates = <int, bool>{}.obs;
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
  var selectedSubServiceStates = <int, bool>{}.obs;
  RxList<TextEditingController> termsController = <TextEditingController>[
    TextEditingController(),
    TextEditingController(),
  ].obs;
  Rx<File> selectedFile = Rx<File>(
    File(''),
  );
  RxString? fileName = ''.obs;
  var selectedSubServices = <SubServices>[].obs;
  Rx<ServiceDetailsResponseModel> serviceDetailsResponseModel =
      ServiceDetailsResponseModel().obs;
  Rx<AddServiceResponseModel> addServiceResponseModel =
      AddServiceResponseModel().obs;

  void initializeLocationLists(int length) {
    selectedDate.value = List<DateTime?>.generate(
      length,
      (_) => null,
    );
    selectedTime.value = List<TimeOfDay?>.generate(
      length,
      (_) => null,
    );
  }

  bool hasCategoryOne() {
    return true;
    /* return selectedSubServices
        .any((subService) => subService.category?.id == 1);*/
  }

  Map<String, dynamic> getSelectedOptionsJson() {
    // Ensure the main object and options list are not null
    List<Map<String, dynamic>> selectedOptions = selectedSubServices
        .where((option) => true) // Filter selected options
        .map((option) => {
              "description": option.description,
              "price": option.price,
            })
        .toList();

    return {"selectedOptions": selectedOptions};
  }

  Future getServiceDetails({
    required int id,
  }) async {
    serviceDetailsLoading.value = true;
    final response = await serviceDetailRepo.getServiceDetails(
      id: id,
    );
    return response.fold(
      (success) async {
        serviceDetailsResponseModel.value = success;
        initializeLocationLists(
          serviceDetailsResponseModel.value.data?.subServices?.length ?? 0,
        );
        serviceDetailsLoading.value = false;
      },
      (error) {
        serviceDetailsLoading.value = false;
        toastWidget(
          isError: error.status,
          message: error.message,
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

  void toggleSubServiceSelection(SubServices subService, bool isSelected) {
    if (isSelected) {
      selectedSubServices.add(subService);
      selectedSubServiceStates[subService.id ?? 0] = true;
    } else {
      selectedSubServices.remove(subService);
      selectedSubServiceStates[subService.id ?? 0] = false;
    }
  }

  Future bookService({
    required int id,
    required String StripeID,
  }) async {
    //  bookServiceLoading.value = true;
    List<Map<String, dynamic>> selectedSubServicesData =
        selectedSubServices.map((subService) {
      int index = selectedSubServices.indexOf(subService);
      return {
        "id": subService.id,
        // Assuming sub-service has an 'id' field
        // "category_id": subService.category?.id ?? "",
        "start_time":
            "${selectedTime[index]?.hour.toString().padLeft(2, '0') ?? ""}:${selectedTime[index]?.minute.toString().padLeft(2, '0') ?? ""}",

        "start_date": selectedDate[index].toString(),
      };
    }).toList();

    // 2. Prepare terms_and_conditions data
    List<Map<String, dynamic>> termsAndConditionsData =
        termsController.map((controller) {
      return {
        "description": controller.text,
      };
    }).toList();
    final response = await serviceDetailRepo.bookService(
      StripeID: StripeID,
      endDate: "2029-12-29",
      proof: selectedFile.value,
      startDate: "2024-12-29",
      selectedSubServicesData: selectedSubServicesData,
      termsAndCondition: termsAndConditionsData,
      id: id,
    );
    return response.fold(
      (success) {
        addServiceResponseModel.value = success;
        /* activeStep.value++;
      

        dropLocationDetailsList.clear();
        pickUpLocationDetailsList.clear();
        bookServiceLoading.value = false;*/
      },
      (r) {
        print(r.message);
        bookServiceLoading.value = false;
        toastWidget(
          isError: r.status,
          message: r.message,
        );
      },
    );
  }

  @override
  void dispose() {
    for (var controller in termsController) {
      controller.dispose();
    }
    super.dispose();
  }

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
      toastWidget(
        message: "Error retrieving/creating customer: $e",
        isError: true,
      );
      print("Error retrieving/creating customer: $e");
    }
    return null;
  }

  Future<String?> createPaymentMethod() async {
    try {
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
        toastWidget(
          message: "Error attaching payment method: ${attachResponse.body}",
          isError: true,
        );
        print("Error attaching payment method: ${attachResponse.body}");
        return false;
      }
    } catch (e) {
      toastWidget(
        message: "Exception attaching payment method: $e",
        isError: true,
      );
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
      toastWidget(
        message: "Error creating payment intent: $err",
        isError: true,
      );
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

      /*  bool attached =
          await attachPaymentMethodToCustomer(customerId, paymentMethodId);
      if (!attached) return false;*/

      /* Map<String, dynamic>? paymentIntent =
          await createPaymentIntent(customerId, paymentMethodId);
      if (paymentIntent == null) return false;

      print("Payment Successful!");*/
      await bookService(id: id, StripeID: paymentMethodId);
      return true;
    } catch (e) {
      toastWidget(
        message: "Error making payment: $e",
        isError: true,
      );
      print("Error making payment: $e");
      return false;
    }
  }

  RxList<double> prices = <double>[].obs; // Store fetched prices
  Future<void> storeCustomerId(String email, String customerId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("stripe_customer_$email", customerId);
  }

  Future<String?> getStoredCustomerId(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("stripe_customer_$email");
  }

  Future<void> fetchAllPrices() async {
    prices.clear(); // Reset prices before fetching
    final Dio dio = Dio();

    // Filtering services where category id is 1
    var filteredServices = selectedSubServices
        /* .where((service) => service.category?.id == 1)
        .toList()*/
        ;

    // Log filtered services
    print("Filtered services: ${filteredServices.length} services found.");

    for (int i = 0; i < filteredServices.length; i++) {
      var service = filteredServices[i];

      // Log the pickup and dropoff values

      try {
        // Preparing the request body based on pickup/dropoff and service id
        var body = {
          "service_id": service.id, // Service id for each service
        };

        // Log the body being sent to the API
        print("Request body for Service ID ${service.id}: $body");

        // API request to fetch the pricing
        final response = await dio.post(
          "https://canbridge.devarch-digital.com/api/customer/service/${service.id}/distance/pricing",
          data: body,
          options: Options(
            headers: {
              "Accept": "application/json",
              "Content-Type": "application/json",
              "Authorization":
                  'Bearer ${storage.getString(key: StorageKeys.accessToken)}',
            },
          ),
        );

        // Log the API response
        print("API response for Service ID ${service.id}: ${response.data}");

        if (response.statusCode == 200) {
          // Log success and price
          double price =
              double.tryParse(response.data["price"].toString()) ?? 0.0;
          prices.add(price);
          print("Price fetched for Service ID ${service.id}: $price");
        } else {
          // Log error in response status code
          print(
              "Error fetching price for Service ID ${service.id}: Status code ${response.statusCode}");
        }
      } catch (e) {
        // Log the exception and the body
        print(
            "Exception occurred while fetching price for Service ID ${service.id}: $e");
      }
    }

    // Log the final prices list after processing
    print("Final prices: $prices");
  }
}
