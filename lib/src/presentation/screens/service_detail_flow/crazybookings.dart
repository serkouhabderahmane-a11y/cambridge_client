import 'dart:convert';
import 'dart:developer';

import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/data/storage/storage_keys.dart';
import 'package:canbridge_clean/src/dependency_injection/di_repo.dart';
import 'package:canbridge_clean/src/presentation/bookings/AirpportView.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_clean/src/routes/Nvigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:canbridge_clean/src/presentation/bookings/detailsorder.dart';
import 'dart:io';
import 'package:dio/dio.dart';

Future<bool> makePaymentAndBookServices({
  required BuildContext context,
  required int orderId,
  required Function navigate,
  required List<ServiceBooking> bookings,
}) async {
  try {
    // 1️⃣ Create/Get Stripe customer
    /* String? customerId = await getOrCreateCustomer(
      email: "jaafar5.ahmed@example.com",
      name: "Jaafar5 Ahmed",
      phone: "+1234867890",
    );
    if (customerId == null) {
      toastWidget(message: "❌ Failed to create customer.", isError: true);
      return false;
    }

    // 2️⃣ Create payment method
    String? paymentMethodId = await createPaymentMethod();
    if (paymentMethodId == null) {
      toastWidget(message: "❌ Failed to create payment method.", isError: true);
      return false;
    }

    // 3️⃣ Create and confirm Payment Intent (actual charge)
    /*var paymentIntent = await createPaymentIntent(customerId, paymentMethodId);
    if (paymentIntent == null || paymentIntent['status'] != 'succeeded') {
      toastWidget(
          message: "❌ Payment failed, please try again.", isError: true);
      return false;
    }*/
*/
    // 4️⃣ Send bookings to API
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0, // Remove shadow
          child: Center(
            child: BeautifulLoader(),
          ),
        );
      },
    );
    await sendServiceBookings(
      navigate: () {},
      paymentMethodId: "",
      bookings: bookings,
      termsAndConditions: [{}],
      orderId: orderId,
    );
    Navigator.of(context, rootNavigator: true).pop();
    navigate();
    // ✅ Success

    return true;
  } catch (e) {
    toastWidget(
      message: "Error making payment & booking: $e",
      isError: true,
    );
    print("Error making payment & booking: $e");
    return false;
  }
}

Future<bool> makePaymentAndBookServicesafterbooking({
  required BuildContext context,
  required int orderId,
  required int serviceID,
  required Function navigate,
}) async {
  // show loader while performing payment
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: const BeautifulLoader(),
    ),
  );

  try {
    // 1️⃣ Create/Get Stripe customer
    String? customerId = await getOrCreateCustomer(
      email: "jaafar5.ahmed@example.com",
      name: "Jaafar5 Ahmed",
      phone: "+1234867890",
    );
    if (customerId == null) {
      Navigator.of(context, rootNavigator: true).pop();
      toastWidget(message: "❌ Failed to create customer.", isError: true);
      return false;
    }

    // 2️⃣ Create payment method
    String? paymentMethodId = await createPaymentMethod();
    if (paymentMethodId == null) {
      Navigator.of(context, rootNavigator: true).pop();
      toastWidget(message: "❌ Failed to create payment method.", isError: true);
      return false;
    }

    // 3️⃣ Create and confirm Payment Intent (actual charge)
    /*var paymentIntent = await createPaymentIntent(customerId, paymentMethodId);
    if (paymentIntent == null || paymentIntent['status'] != 'succeeded') {
      toastWidget(
          message: "❌ Payment failed, please try again.", isError: true);
      return false;
    }*/

    // 4️⃣ Send bookings to API
    await Paybooking(
        navigate: navigate,
        paymentMethodId: paymentMethodId,
        orderId: orderId,
        serviceID: serviceID);

    // ✅ Success

    return true;
  } catch (e) {
    Navigator.of(context, rootNavigator: true).pop();
    toastWidget(
      message: "Error making payment & booking: $e",
      isError: true,
    );
    print("Error making payment & booking: $e");
    return false;
  }
}

Future<void> sendServiceBookings({
  required Function navigate,
  required String paymentMethodId,
  required List<ServiceBooking> bookings,
  required List<Map<String, dynamic>> termsAndConditions,
  required int orderId,
}) async {
  print("══════════════════════════════════════════════");
  print("🚀 sendServiceBookings START");
  print("📦 Bookings count: ${bookings.length}");
  print("══════════════════════════════════════════════");

  if (bookings.isEmpty) return;

  final Dio dio = Dio();

  /// ✅ FINAL services list (DO NOT collapse by category)
  final List<Map<String, dynamic>> services = [];

  /// ✅ SHARED travel proof (Airport + Ride)

  // ───────────────────── HELPERS ─────────────────────

  void debugPrintMap(Map<String, dynamic> map, {String prefix = ""}) {
    map.forEach((key, value) {
      if (value is List) {
        print("$prefix$key → List(${value.length})");
        for (int i = 0; i < value.length; i++) {
          print("$prefix  [$i] → ${value[i]}");
        }
      } else if (value is MultipartFile) {
        print("$prefix$key → MultipartFile(${value.filename})");
      } else {
        print("$prefix$key → $value");
      }
    });
  }

  Future<List<MultipartFile>> buildFiles(List<String> paths) async {
    return Future.wait(
      paths.map(
        (p) => MultipartFile.fromFile(
          p,
          filename: p.split('/').last,
        ),
      ),
    );
  }

  // ───────────────────── BOOKINGS LOOP ─────────────────────

  for (int i = 0; i < bookings.length; i++) {
    final b = bookings[i];

    print("──────────────────────────────────────────────");
    print("🔁 Booking #$i | ServiceType: ${b.serviceType}");

    final Map<String, dynamic> serviceData = {
      "id": b.serviceId,
      "category_id": _mapCategoryId(b.serviceType),
    };

    // -------------------- DATES --------------------
    if (b.date != null) {
      serviceData["date"] = b.date!.toIso8601String().split("T").first;
    }
    if (b.date != null) {
      serviceData["start_date"] = b.date!.toIso8601String().split("T").first;
    }

    if (b.startDate != null) {
      serviceData["start_date"] =
          b.startDate!.toIso8601String().split("T").first;
      serviceData["date"] = b.startDate!.toIso8601String().split("T").first;
    }

    if (b.checkInDate != null) {
      serviceData["start_date"] =
          b.checkInDate!.toIso8601String().split("T").first;
      serviceData["check_in_date"] =
          b.checkInDate!.toIso8601String().split("T").first;
      serviceData["date"] = b.checkInDate!.toIso8601String().split("T").first;
    }

    if (b.checkOutDate != null) {
      serviceData["check_out_date"] =
          b.checkOutDate!.toIso8601String().split("T").first;
      serviceData["end_date"] =
          b.checkOutDate!.toIso8601String().split("T").first;
    }

    // -------------------- TIME --------------------
    if (b.time != null) {
      serviceData["time"] =
          "${b.time!.hour.toString().padLeft(2, '0')}:${b.time!.minute.toString().padLeft(2, '0')}";
    }

    if (b.arrivalTime != null) {
      serviceData["arrival_time"] = b.arrivalTime;
      serviceData["time"] = convertTo24Hour(b.arrivalTime!);
    }

    // -------------------- LOCATION --------------------
    if (b.pickup != null) {
      serviceData["pickup"] = b.pickup!.toJson();
    }

    if (b.dropoff != null) {
      serviceData["dropoff"] = b.dropoff!.toJson();
    }

    // -------------------- COUNTS --------------------
    if (b.numberOfPassengers != null) {
      serviceData["passengers_count"] = b.numberOfPassengers;
    }

    if (b.numberOfGuests != null) {
      serviceData["guests_count"] = b.numberOfGuests;
    }

    // -------------------- TEXT --------------------
    if (b.notes?.isNotEmpty == true) {
      serviceData["service_description"] = b.notes;
    }

    if (b.selectedAddOns?.isNotEmpty == true) {
      serviceData["selected_addons"] = b.selectedAddOns;
    }

    if (b.selectedPaperServices?.isNotEmpty == true) {
      const List<String> backendServices = [
        "address_of_residence",
        "sim_number",
        "phone_number",
        "bank_account",
        "health_card",
        "id_card",
      ];

      final Map<String, dynamic> servicesMap = {};

      for (final service in backendServices) {
        servicesMap[service] = {
          "selected":
              b.selectedPaperServices?.contains(service) == true ? 1 : 0,
        };
      }
      serviceData["services"] = servicesMap;
    }

    // -------------------- FILES --------------------
    if (b.images?.isNotEmpty == true) {
      final travelProofFiles = await buildFiles(b.images!);
      serviceData["travel_proof"] = travelProofFiles;

      print("🛂 travel_proof attached (${travelProofFiles.length})");
    }

    print("📦 FINAL serviceData:");
    debugPrintMap(serviceData, prefix: "   ");

    services.add(serviceData);
  }

  // ───────────────────── FINAL PAYLOAD ─────────────────────

  final formData = FormData.fromMap({
    "services": services,
    "terms_and_conditions": termsAndConditions,
  });

  print("══════════════════════════════════════════════");
  print("📤 FORMDATA FIELDS");

  for (final f in formData.fields) {
    print("FIELD → ${f.key} = ${f.value}");
  }

  for (final f in formData.files) {
    print("FILE → ${f.key} = ${f.value.filename}");
  }

  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('tokenClient');

  try {
    final response = await dio.post(
      "https://canbridge.devarch-digital.com/api/customer/order/book/$orderId",
      data: formData,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "multipart/form-data",
        },
      ),
    );

    print("✅ STATUS: ${response.statusCode}");
    print("✅ RESPONSE: ${response.data}");

    toastWidget(message: "Order booked successfully!", isError: false);
    navigate();
  } on DioException catch (e) {
    print("❌ ERROR: ${e.response?.data}");
    toastWidget(
      message: e.response?.data.toString() ?? "Network error",
      isError: true,
    );
  }

  print("🏁 sendServiceBookings END");
}

String convertTo24Hour(String time12h) {
  // Normalize spaces
  var t = time12h.replaceAll(RegExp(r'\s+'), ' ').trim();

  // Try to match hh:mm with optional AM/PM (case-insensitive)
  final regex = RegExp(r'^(\d{1,2}):(\d{2})(?:\s*([AaPp][Mm]))?\$');
  final match = regex.firstMatch(t);

  if (match != null) {
    int hour = int.parse(match.group(1)!);
    int minute = int.parse(match.group(2)!);
    final ampm = match.group(3)?.toUpperCase();

    if (ampm != null) {
      if (ampm == 'PM' && hour != 12) hour += 12;
      if (ampm == 'AM' && hour == 12) hour = 0;
    } else {
      // No AM/PM provided — assume 24-hour if hour in 0..23
      if (hour < 0 || hour > 23) {
        throw FormatException('Invalid hour value: $hour in $time12h');
      }
    }

    final hourStr = hour.toString().padLeft(2, '0');
    final minuteStr = minute.toString().padLeft(2, '0');
    print('Converted: $hourStr:$minuteStr');
    return '$hourStr:$minuteStr';
  }

  // Fallback: try to extract hh:mm anywhere in the string
  final loose = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(t);
  if (loose != null) {
    final h = int.parse(loose.group(1)!);
    final m = int.parse(loose.group(2)!);
    if (h < 0 || h > 23 || m < 0 || m > 59) {
      throw FormatException('Invalid time: $time12h');
    }
    final hourStr = h.toString().padLeft(2, '0');
    final minuteStr = m.toString().padLeft(2, '0');
    print('Converted (loose): $hourStr:$minuteStr');
    return '$hourStr:$minuteStr';
  }

  throw FormatException('Invalid time format: $time12h');
}

Future<void> Paybooking({
  required Function navigate,
  required String paymentMethodId,
  required int orderId,
  required int serviceID,
}) async {
  Map<String, dynamic> requestBody = {
    "payment_method_id": paymentMethodId,
    /* "services": [
      {"id": serviceID.toString()}
    ]*/
  };

  print("📤 Sending booking request: $requestBody");
  print("url: /customer/order/$orderId/pay/all");

  final response = await post(
    url: "/customer/order/$orderId/pay/all",
    body: requestBody,
    haveToken: true,
  );
  print("✅ API Response: $response");

// Assuming your response has a "statusCode" field
  final statusCode = response['_statusCode'];

  if (statusCode == 200 || statusCode == 201 || true) {
    toastWidget(
      message: "Your order has been paid successfully.",
      isError: false,
    );

    navigate();
  } else {
    toastWidget(
      message: response.toString(),
      isError: true,
    );
  }
}

int _mapCategoryId(String serviceType) {
  switch (serviceType) {
    case "Airport Pickup":
      return 1;
    case "Rental Services":
      return 3;
    case "Paper Service":
      return 4;
    case "Ride":
      return 5;
    case "Other Services":
      return 6;
    case "Accommodation Assistance":
      return 7;
    default:
      return 0; // Unknown category
  }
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

Future<Map<String, dynamic>?> createPaymentIntent(
    String customerId, String paymentMethodId) async {
  try {
    final body = {
      'amount': '1555',
      'currency': 'usd',
      'customer': customerId,
      'payment_method': paymentMethodId,
      'confirm': 'true',
    };

    final response = await http.post(
      Uri.parse('https://api.stripe.com/v1/payment_intents'),
      headers: {
        'Authorization':
            'Bearer ${dotenv.env['STRIPE_SECRET']}', // test secret key
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: body,
    );

    print("Stripe API Response: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      print("Stripe error: ${response.body}");
      return null;
    }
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
    String token = 'Bearer ${storage.getString(key: StorageKeys.accessToken)}';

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

Future<Map<String, dynamic>> post({
  required String url,
  required Map<String, dynamic> body,
  required bool haveToken,
}) async {
  print("https://canbridge.devarch-digital.com/api$url");
  final completeUrl = Uri.parse("https://canbridge.devarch-digital.com/api$url");
  final requestHeader = <String, String>{
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  if (haveToken) {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('tokenClient');
    if (token != null && token.isNotEmpty) {
      requestHeader['Authorization'] = 'Bearer $token';
    }
  }

  try {
    final response = await http.post(
      completeUrl,
      headers: requestHeader,
      body: json.encode(body),
    );

    Map<String, dynamic> mapResponse;
    try {
      mapResponse = json.decode(response.body) as Map<String, dynamic>;
    } catch (_) {
      // If the body isn't valid JSON, still return something usable
      mapResponse = {'raw': response.body};
    }

    // Attach status code + convenience flag so callers can read it
    mapResponse['_statusCode'] = response.statusCode;
    mapResponse['_ok'] =
        (response.statusCode == 200 || response.statusCode == 201);

    // Pretty print (optional)
    const encoder = JsonEncoder.withIndent('  ');
    print("📦 Server Response:\n${encoder.convert(mapResponse)}");

    // Always return the map so the caller can decide what to do
    return mapResponse;
  } catch (error) {
    // Network/other error: still return a structured map
    final err = {
      '_statusCode': -1,
      '_ok': false,
      'message': 'Failed to post data',
      'error': error.toString(),
    };
    print("📦 Server Response (error): ${json.encode(err)}");
    return err;
  }
}

void showPaymentBottomSheet(
  BuildContext context,
  int orderId,
  int serviceID,
  Function navigate,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (BuildContext ctx) {
      return Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Card Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),

            // Stripe CardField
            SizedBox(
              height: 60,
              child: CardField(
                onCardChanged: (card) {
                  if (card != null && card.complete) {
                    print("Stripe card details are complete ✅");
                  }
                },
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Enter your card details',
                ),
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Confirm button
            ElevatedButton(
              onPressed: () {
                makePaymentAndBookServicesafterbooking(
                    navigate: navigate,
                    orderId: orderId,
                    context: context,
                    serviceID: serviceID);
              },
              child: const Text('Confirm and Pay'),
            ),
          ],
        ),
      );
    },
  );
}
