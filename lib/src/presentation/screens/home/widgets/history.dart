import 'dart:convert';

import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/presentation/bookings/current.dart';
import 'package:canbridge_clean/src/presentation/widgets/customappbar.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:canbridge_clean/src/presentation/bookings/order_refresh.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  String selectedTab = 'In progress';
  List<OrderModel> orders = [];
  bool isLoading = true;
  String? error;

  void toggleTab(String tab) {
    setState(() {
      selectedTab = tab;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchOrders();
    // Listen to global order refresh events
    OrderRefresh.instance.addListener(_onOrdersRefreshEvent);
  }

  void _onOrdersRefreshEvent() {
    // Re-fetch orders in background
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('tokenClient');
      final response = await http.get(
        Uri.parse('https://canbridge.devarch-digital.com/api/customer/order'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);

        final List data = body['data'];

        setState(() {
          orders = data.map((e) => OrderModel.fromJson(e)).toList();
          isLoading = false;
          error = null;
        });
        print("----------------------------");
        print(orders);
      } else {
        throw Exception('Failed to load orders');
      }
    } catch (e) {
      print('Error fetching orders: $e');
      setState(() {
        error = 'Something went wrong. Please try again.';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isInProgress = selectedTab == 'In progress';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F4F8),
      appBar: const CustomAppBar(title: "Orders"),
      body: Column(
        children: [
          _buildTabs(),
          _buildDateBar(),
          Expanded(
            child: Builder(
              builder: (_) {
                if (isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error, color: Colors.red, size: 48),
                        const SizedBox(height: 10),
                        Text(error!, style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              isLoading = true;
                              error = null;
                            });
                            fetchOrders();
                          },
                          child: const Text("Retry"),
                        )
                      ],
                    ),
                  );
                }

                final filteredOrders = orders.where((order) {
                  print(order);
                  final isOrderInProgress =
                      order.status.toLowerCase() != 'completed';
                  return (selectedTab == 'In progress' && isOrderInProgress) ||
                      (selectedTab == 'History' && !isOrderInProgress);
                }).toList();

                if (filteredOrders.isEmpty || selectedTab != 'In progress') {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox, size: 48, color: Colors.grey),
                        SizedBox(height: 10),
                        Text("No orders found.",
                            style: TextStyle(fontSize: 16)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredOrders.length,
                  itemBuilder: (context, index) {
                    final order = filteredOrders[index];
                    return BookingCardWidget(
                      showProgressButton: true,
                      data: BookingCardData(order: order),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    final isInProgress = selectedTab == 'In progress';
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _buildTab('In progress', isInProgress),
          _buildTab('History', !isInProgress),
        ],
      ),
    );
  }

  Widget _buildDateBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Text(
            'Today: ${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}',
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Expanded _buildTab(String label, bool isSelected) {
    return Expanded(
      child: GestureDetector(
        onTap: () => toggleTab(label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.black : Colors.grey.shade700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    OrderRefresh.instance.removeListener(_onOrdersRefreshEvent);
    super.dispose();
  }
}

class OrderModel {
  final int id;
  final String title;
  final String status;
  final bool rating;
  final DateTime startDate;
  final DateTime endDate;
  final String price;
  final String customerName;
  final String SellerID;
  final String Sellerpic;
  final List<ServiceModel> services;

  OrderModel({
    required this.id,
    required this.title,
    required this.rating,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.price,
    required this.customerName,
    required this.SellerID,
    required this.Sellerpic,
    required this.services,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final servicesList = (json['services'] as List?)
            ?.map((s) => ServiceModel.fromJson(s))
            .toList() ??
        [];

    DateTime start = DateTime.now();
    DateTime end = DateTime.now();

    if (servicesList.isNotEmpty) {
      start = servicesList.first.startDate?.date ?? DateTime.now();
      end = servicesList.first.endDate?.date ?? DateTime.now();
    }

    final priceValue = (json['price'] ??
            (servicesList.isNotEmpty ? servicesList.first.price : "null"))
        .toString();

    return OrderModel(
      id: json['id'] ?? 0,
      title: _safeStr(json['title']),
      status: _computeStatus(servicesList),
      startDate: start,
      rating: json['is_rated'] ?? true,
      endDate: end,
      price: priceValue.isEmpty ? "null" : priceValue,
      customerName: _safeStr(json['provider']?['full_name']),
      SellerID: _safeStr(json['provider']?['id']),
      Sellerpic: _safeStr(json['provider']?['profile_picture']),
      services: servicesList,
    );
  }
  double getSubServicesCompletionProgress() {
    if (services.isEmpty) return 0.0;

    final int total = services.length;

    final int completedCount = services
        .where(
          (service) => service.status.toLowerCase() == 'completed',
        )
        .length;

    return completedCount / total;
  }

  /// Compute order status based on services
  static String _computeStatus(List<ServiceModel> services) {
    if (services.isEmpty) return 'draft';
    if (services.any((s) => s.status == 'in_progress')) return 'in_progress';
    if (services.any((s) => s.status == 'booked')) return 'booked';
    if (services.any((s) => s.status == 'approved')) return 'approved';
    return 'draft';
  }

  /// Helper to safely convert any dynamic value to string
  static String _safeStr(dynamic value) =>
      (value == null || value.toString().trim().isEmpty)
          ? "null"
          : value.toString();

  /// Calculates total price from all services
  String getTotalServicesPrice() {
    double total = 0.0;

    for (final service in services) {
      final priceString = service.price;

      if (priceString.isEmpty) continue;

      final parsedPrice = double.tryParse(priceString);
      if (parsedPrice != null) {
        total += parsedPrice;
      }
    }

    // Remove .0 if not needed
    if (total % 1 == 0) {
      return total.toInt().toString();
    }

    return total.toStringAsFixed(2);
  }
}

class ServiceModel {
  final int id;
  final String title;
  final String description;
  String status;
  final String type;
  final String price;
  final String? pricePerKm;

  final String categoryName;

  // Dates
  final ApiDateModel? startDate;
  final ApiDateModel? endDate;
  final String? startTime;

  // Transportation
  final LocationModel? pickup;
  final LocationModel? dropoff;
  final int? passengersCount;
  final List<String> carPictures;
  final List<String> carRegistrations;

  // Accommodation
  final int? guestsCount;
  final String? servicePricePerNight;
  final List<String> roomPictures;

  // Paper services
  final Map<String, dynamic>? serviceOptions;

  // Ride service extras
  final bool? rideServiceIncluded;
  final String? rideServiceHourlyRate;

  ServiceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.type,
    required this.price,
    this.pricePerKm,
    required this.categoryName,
    this.startDate,
    this.endDate,
    this.startTime,
    this.pickup,
    this.dropoff,
    this.passengersCount,
    this.carPictures = const [],
    this.carRegistrations = const [],
    this.guestsCount,
    this.servicePricePerNight,
    this.roomPictures = const [],
    this.serviceOptions,
    this.rideServiceIncluded,
    this.rideServiceHourlyRate,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] ?? -1,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      type: json['type'] ?? '',
      price: json['price']?.toString() ?? '0',
      pricePerKm: json['price_per_km']?.toString(),
      categoryName: json['category']?['name'] ?? '',
      startDate: ApiDateModel.fromJson(json['start_date']),
      endDate: ApiDateModel.fromJson(json['end_date']),
      startTime: json['start_time'],
      pickup: LocationModel.fromJson(json['pickup']),
      dropoff: LocationModel.fromJson(json['dropoff']),
      passengersCount: json['passengers_count'],
      carPictures: List<String>.from(json['car_pictures'] ?? []),
      carRegistrations: List<String>.from(json['car_registration'] ?? []),
      guestsCount: json['guests_count'],
      servicePricePerNight: json['service_price_per_night']?.toString(),
      roomPictures: List<String>.from(json['room_pictures'] ?? []),
      serviceOptions: json['services'],
      rideServiceIncluded: json['ride_service_included'],
      rideServiceHourlyRate: json['ride_service_hourly_rate']?.toString(),
    );
  }
}

class ApiDateModel {
  final DateTime? date;
  final String? time;

  ApiDateModel({this.date, this.time});

  factory ApiDateModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return ApiDateModel();
    return ApiDateModel(
      date: json['date'] != null ? DateTime.tryParse(json['date']) : null,
      time: json['time'],
    );
  }
}

class LocationModel {
  final String? address;
  final double? latitude;
  final double? longitude;

  LocationModel({this.address, this.latitude, this.longitude});

  factory LocationModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return LocationModel();
    return LocationModel(
      address: json['address'],
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longitude: double.tryParse(json['longitude']?.toString() ?? ''),
    );
  }
}

class CustomerModel {
  final String fullName;
  final String? profilePicture;
  final String? publicPhoneNumber;

  CustomerModel({
    required this.fullName,
    this.profilePicture,
    this.publicPhoneNumber,
  });

  factory CustomerModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return CustomerModel(fullName: '');
    }

    return CustomerModel(
      fullName: json['full_name'] ?? '',
      profilePicture: json['profile_picture'],
      publicPhoneNumber: json['public_phone_number'],
    );
  }
}
