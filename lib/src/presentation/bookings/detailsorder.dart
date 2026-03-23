import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/core/stars.dart';
import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';
import 'package:canbridge_clean/src/presentation/bookings/current.dart';
import 'package:canbridge_clean/src/presentation/bookings/suiviorder.dart';
import 'package:canbridge_clean/src/presentation/bookings/summary.dart';
import 'package:canbridge_clean/src/presentation/bookings/tracking.dart';
import 'package:canbridge_clean/src/presentation/screens/chat/chat.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/history.dart';
import 'package:canbridge_clean/src/presentation/screens/review/review.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:canbridge_clean/src/presentation/bookings/order_refresh.dart';
import 'package:canbridge_clean/src/presentation/bookings/tracking.dart';

class OrderDetailsPage extends StatefulWidget {
  final String id;

  const OrderDetailsPage({super.key, required this.id});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  OrderDetails? order;
  bool _isExpanded = true;
  bool _isLoading = true; // 1. Add this

  @override
  void initState() {
    super.initState();
    fetchOrderDetails();
    // Listen for external refresh events (e.g. from tracking actions)
    OrderRefresh.instance.addListener(_onOrderRefreshEvent);
  }

  void _onOrderRefreshEvent() {
    // re-fetch details in background
    fetchOrderDetails();
  }

  Future<void> fetchOrderDetails() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('tokenClient');
    final String url =
        'https://canbridge.devarch-digital.com/api/customer/order/${widget.id}';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      print(response.body);
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final fetchedOrder = OrderDetails.fromJson(jsonData);

        setState(() {
          order = fetchedOrder;
          _isLoading = false; // 2. Stop loading once done
        });
      } else {
        print('❌ Error: ${response.statusCode} - ${response.body}');
        setState(() => _isLoading = false); // Avoid infinite loading
      }
    } catch (e) {
      print('⚠️ Exception: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Order details",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading // 3. Show loader or content
          ? BeautifulLoader()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildProfileCard(),
                  const SizedBox(height: 24),

// Title section
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.miscellaneous_services_outlined,
                        color: ColorConstants().primaryColor,
                        size: 22,
                      ),
                      SizedBox(width: 8),
                      Text(
                        "Services Selected",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

// Services list
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: order!.services.map((service) {
                      return _buildServiceWidget(service);
                    }).toList(),
                  ),

                  const SizedBox(height: 16),
                  Padding(
                    padding:
                        const EdgeInsets.only(left: 16, bottom: 16, right: 16),
                    child: ElevatedButton(
                      onPressed: canReview && !(order?.rating ?? false)
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ReviewScreen(
                                    orderId: order!.id,
                                    onReviewSubmitted: () {
                                      // This will be called after the review is submitted
                                      fetchOrderDetails(); // Refresh order details
                                      setState(
                                          () {}); // Optional, if needed for UI updates
                                    },
                                  ),
                                ),
                              );
                            }
                          : null, // disables if already reviewed
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(36),
                        backgroundColor:
                            (canReview && !(order?.rating ?? false))
                                ? ColorConstants().primaryColor
                                : Colors.grey.shade400,
                        disabledBackgroundColor: Colors.grey.shade400,
                        elevation:
                            (canReview && !(order?.rating ?? false)) ? 3 : 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.rate_review_rounded,
                            size: 20,
                            color: (canReview && !(order?.rating ?? false))
                                ? Colors.white
                                : Colors.grey.shade700,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            order?.rating == true
                                ? "Already reviewed"
                                : "Give a review",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: (canReview && !(order?.rating ?? false))
                                  ? Colors.white
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }

  bool get canReview {
    if (order == null) return false;

    final status = order!.status.toLowerCase();
    return status == 'completed' ||
        status == 'finished' ||
        status == 'service_completed';
  }

  @override
  void dispose() {
    OrderRefresh.instance.removeListener(_onOrderRefreshEvent);
    super.dispose();
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        children: [
          Row(
            children: [
                ClipOval(
  child: Image.network(
    (order?.provider.profilePicture != null
           )
        ? order!.provider!.profilePicture!
        : "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
    width: 50,
    height: 50,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) {
      return Image.network(
        "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
        width: 50,
        height: 50,
        fit: BoxFit.cover,
      );
    },
  ),
),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order?.provider.fullName ?? "",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    RatingStars(
                      rating: 0,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 12,
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(
                      provider: convertToServiceProvider(order!.provider!)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(36),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: const Text("Contact"),
          ),
          const SizedBox(
            height: 12,
          ),
          _buildPayNowBar(),
        ],
      ),
    );
  }

  List<ServiceModel> _getApprovedServices() {
    if (order == null) return [];

    return order!.services.where((s) {
      final status = s.status.toLowerCase();
      return status == 'provider_approved' || status == 'seller_approved';
    }).toList();
  }

  String _calculateApprovedTotal(List<ServiceModel> services) {
    double total = 0;
    for (final s in services) {
      total += double.tryParse(s.price) ?? 0;
    }
    return total.toStringAsFixed(2);
  }

  Widget _buildPayNowBar() {
    final approvedServices = _getApprovedServices();
    final bool canPay = approvedServices.isNotEmpty;

    final totalPrice =
        canPay ? _calculateApprovedTotal(approvedServices) : "0.00";
  if (!canPay) return const SizedBox.shrink();

    return SafeArea(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor:
              canPay ? ColorConstants().primaryColor : Colors.grey.shade400,
          disabledBackgroundColor: Colors.grey.shade400,
          minimumSize: const Size.fromHeight(40),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),

        // 👇 Disable tap when no approved services
        onPressed: canPay
            ? () {
                final filteredOrder = OrderDetails(
                  rating: order!.rating,
                  id: order!.id,
                  title: order!.title,
                  description: order!.description,
                  status: order!.status,
                  totalPrice: totalPrice,
                  startDate: order!.startDate,
                  endDate: order!.endDate,
                  termsAndConditions: order!.termsAndConditions,
                  provider: order!.provider,
                  services: approvedServices,
                  proof: order!.proof,
                );

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderSummaryPage(order: filteredOrder),
                  ),
                );
              }
            : null, // 👈 null = disabled

        child: Text(
          canPay ? "Pay now • C\$ $totalPrice" : "Pay now",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: canPay ? Colors.white : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  ServiceProvider convertToServiceProvider(Provider provider) {
    return ServiceProvider(
      id: provider.id,
      fullName: provider.fullName,
      profilePicture: provider.profilePicture,
      feedbackAvgRating: 0, // Mặc định nếu không có dữ liệu
      feedbacks: [], // Mặc định rỗng
      languages: [], // Mặc định rỗng
    );
  }

  Widget _buildServiceWidget(
    ServiceModel service,
  ) {
    return CollapsibleServiceWidget(
      service: service,
      order: order!,
      orderId: widget.id.toString(),
      fetchOrderDetails: () {},
    );
    Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ColorConstants().borderColor,
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Image.asset(
                  Constants().getIconForService(service.categoryName),
                  width: 28,
                  height: 28,
                  color: ColorConstants().primaryColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Constants().getDisplayName(service.title),
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      // RatingStars(rating: 3)
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: ColorConstants().primaryColor),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    formatStatus(service.status),
                    style: TextStyle(color: ColorConstants().primaryColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Service-specific content
            _buildServiceDetails(service, order!), // ← YOUR EXISTING METHOD

            const SizedBox(height: 12),
            Divider(color: Colors.grey.shade300, thickness: 1),

            // Shared widget
            AddOnsProgressWidget(
              progress: order!.calculateServiceProgress(service),
              status: service.status,
              categoryName: service.categoryName,
              onConfirm: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => OrderTrackingPage(
                            id: int.tryParse(widget.id.toString()) ?? -1,
                            service: service,
                          )),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceDetails(ServiceModel service, OrderDetails order) {
    final category = service.categoryName.toLowerCase();

    /// 🚗 TRANSPORT SERVICES (Airport / Ride)
    if (category.contains("airport") || category.contains("ride")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.startDate?.date != null)
            _rowIfValid(
              Icons.calendar_today,
              "Date",
              _formatDate(service.startDate!.date),
            ),
          _rowIfValid(Icons.access_time, "Time", service.startTime),
          _rowIfValid(Icons.location_on, "Pickup", service.pickup?.address),
          _rowIfValid(Icons.flag, "Dropoff", service.dropoff?.address),
          _rowIfValid(
              Icons.people, "Passengers", service.passengersCount?.toString()),
          _rowIfValid(Icons.speed, "Price / km",
              service.pricePerKm != null ? "${service.pricePerKm} C\$" : null),
         _rowIfValid(Icons.attach_money, "Base Price", "${getCalculatedPrice(service)} C\$"),
        ],
      );
    }

    /// 📄 PAPER / VISA / DOCUMENT SERVICES
    if (category.contains("visa") ||
        category.contains("paper") ||
        category.contains("document")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.startDate?.date != null)
            _rowIfValid(
              Icons.calendar_today,
              "Start Date",
              _formatDate(service.startDate!.date),
            ),
          if (service.endDate?.date != null)
            _rowIfValid(
              Icons.event,
              "End Date",
              _formatDate(service.endDate!.date),
            ),
          _rowIfValid(Icons.location_on, "Location", service.pickup?.address),
          _rowIfValid(Icons.attach_money, "Price", "${service.price} C\$"),
          if (service.serviceOptions != null)
            ...service.serviceOptions!.entries.map((entry) {
              return _rowIfValid(
                Icons.check_circle,
                entry.key
      .replaceAll('_', ' ')
      .replaceAll('sim', 'sin')
      .replaceFirstMapped(
        RegExp(r'^.'),
        (match) => match.group(0)!.toUpperCase(),
      ),
                "${entry.value['price']} C\$",
              );
            }),
        ],
      );
    }

    /// 🏨 ACCOMMODATION SERVICES
    if (category.contains("accommodation")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _rowIfValid(Icons.category, "Category", service.categoryName),
          _rowIfValid(Icons.people, "Guests", service.guestsCount?.toString()),
          _rowIfValid(
              Icons.nightlight,
              "Price / Night",
              service.servicePricePerNight != null
                  ? "${service.servicePricePerNight} C\$"
                  : null),
          if (service.startDate?.date != null)
            _rowIfValid(
              Icons.calendar_today,
              "From",
              _formatDate(service.startDate!.date),
            ),
          if (service.endDate?.date != null)
            _rowIfValid(
              Icons.event,
              "To",
              _formatDate(service.endDate!.date),
            ),
          _rowIfValid(
              Icons.attach_money, "Total Price", "${service.price} C\$"),
        ],
      );
    }

    /// 🧩 FALLBACK — SHOW EVERYTHING AVAILABLE
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (service.startDate?.date != null)
          _rowIfValid(
            Icons.calendar_today,
            "Date",
            _formatDate(service.startDate!.date),
          ),
        if (service.endDate?.date != null)
          _rowIfValid(
            Icons.event,
            "End Date",
            _formatDate(service.endDate!.date),
          ),
        _rowIfValid(Icons.location_on, "Pickup", service.pickup?.address),
        _rowIfValid(Icons.flag, "Dropoff", service.dropoff?.address),
        _rowIfValid(Icons.attach_money, "Price", "${service.price} C\$"),
      ],
    );
  }

  Widget _rowIfValid(IconData icon, String label, String? value) {
    if (value == null ||
        value.trim().isEmpty ||
        value.toLowerCase() == 'null') {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _infoRow(icon, "$label: $value"),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return "${date.day}-${date.month}-${date.year}";
  }

  Widget _infoRow(
    IconData icon,
    String label, {
    String? trailing,
  }) {
    final bool isPrice = icon == Icons.attach_money;

    if (isPrice) {
      // 💰 SUBTLE PRICE ROW
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              Icons.attach_money,
              size: 16,
              color: Colors.green.shade700,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
          ],
        ),
      );
    }

    // ℹ️ NORMAL INFO ROW (unchanged, slightly cleaner spacing)
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                  if (trailing != null)
                    TextSpan(
                      text: trailing,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAirportPickupCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom:
                      BorderSide(color: ColorConstants().borderColor, width: 1),
                ),
                borderRadius: BorderRadius.circular(0),
              ),
              child: Container(
                  padding: const EdgeInsets.only(left: 16, right: 16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/fD4ZHR.png',
                              width: 28,
                              height: 28,
                              color: ColorConstants().primaryColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Title ",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  RatingStars(rating: 3)
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _isExpanded = !_isExpanded;
                                });
                              },
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: ColorConstants().primaryColor),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      "Approved",
                                      style: TextStyle(
                                          color: ColorConstants().primaryColor),
                                    ),
                                  ),
                                  Icon(
                                    _isExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: ColorConstants().primaryColor,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Expanded section
                        if (_isExpanded)
                          Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              _infoRow(
                                  Icons.directions_car, "Black Opel Corsa"),
                              _infoRow(Icons.confirmation_number, "№ 036-AVK"),
                              _infoRow(Icons.people, "2 Passengers"),
                              _infoRow(Icons.attach_money,
                                  "Price starting from: 200 C\$"),
                            ], // Use the passed widgets here
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(
                              color: Colors.grey.shade300,
                              thickness: 1,
                            ),
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          const ArrivalDetailsWidget(
                            dateTime: '14-04-2025 at 08:00 am',
                            airportName: 'Toronto International Airport',
                            destination: 'North York',
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(
                              color: Colors.grey.shade300,
                              thickness: 1,
                            ),
                          ),
                        /*   if (_isExpanded)
                          AddOnsConfirmationWidget(
                            addOns: "",
                            progress: order!.getSubServicesCompletionProgress(),
                            showProgressButton: true, // ✅ passed down
                            onConfirm: () => {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => OrderTrackingPage(
                                          id: int.tryParse(
                                                  widget.id.toString()) ??
                                              -1,
                                          service: order!.services[0],
                                        )),
                              )
                            },
                          )*/
                      ]))),
          Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom:
                      BorderSide(color: ColorConstants().borderColor, width: 1),
                ),
                borderRadius: BorderRadius.circular(0),
              ),
              child: Container(
                  padding: const EdgeInsets.only(left: 16, right: 16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              Constants().getIconForService("ride"),
                              width: 28,
                              height: 28,
                              color: ColorConstants().primaryColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "service title",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  RatingStars(rating: 3)
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _isExpanded = !_isExpanded;
                                });
                              },
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: ColorConstants().primaryColor),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      "in progress",
                                      style: TextStyle(
                                          color: ColorConstants().primaryColor),
                                    ),
                                  ),
                                  Icon(
                                    _isExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: ColorConstants().primaryColor,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        // Expanded section
                        if (_isExpanded)
                          Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              _infoRow(
                                  Icons.directions_car, "Black Opel Corsa"),
                              _infoRow(Icons.confirmation_number, "№ 036-AVK"),
                              _infoRow(Icons.people, "2 Passengers"),
                              _infoRow(Icons.attach_money,
                                  "Price starting from: 200 C\$"),
                            ], // Use the passed widgets here
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(
                              color: Colors.grey.shade300,
                              thickness: 1,
                            ),
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          const ArrivalDetailsWidget(
                            dateTime: '14-04-2025 at 08:00 am',
                            airportName: 'Toronto International Airport',
                            destination: 'North York',
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(
                              color: Colors.grey.shade300,
                              thickness: 1,
                            ),
                          ),
                        /* if (_isExpanded)
                          AddOnsConfirmationWidget(
                            addOns: "",
                            progress: order!.getSubServicesCompletionProgress(),
                            showProgressButton: true, // ✅ passed down
                            onConfirm: () => {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => OrderTrackingPage(
                                          id: int.tryParse(
                                                  widget.id.toString()) ??
                                              -1,
                                          service: order!.services[0],
                                        )),
                              )
                            },
                          )*/
                      ]))),
          const Padding(
            padding: EdgeInsets.only(left: 16, bottom: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "Total package price starting from: ",
                      style: TextStyle(fontWeight: FontWeight.normal),
                    ),
                    TextSpan(
                      text: "900 C\$",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class OrderDetails {
  final int id;
  final String title;
  final String description;
  final bool rating;

  final String status;
  final String totalPrice;
  final DateTime? startDate;
  final DateTime? endDate;
  final List<TermAndCondition> termsAndConditions;
  final Provider provider;
  final List<ServiceModel> services;
  final String? proof;

  OrderDetails({
    required this.id,
    required this.title,
    required this.description,
    required this.rating,
    required this.status,
    required this.totalPrice,
    this.startDate,
    this.endDate,
    required this.termsAndConditions,
    required this.provider,
    required this.services,
    this.proof,
  });
  double calculateOrderProgressBySteps() {
    print('══════════════════════════════════════');
    print('📊 calculateOrderProgressBySteps START');
    print('🧾 Services count: ${services.length}');
    print('══════════════════════════════════════');

    if (services.isEmpty) {
      print('⚠️ No services → progress = 0.0');
      return 0.0;
    }

    double totalProgress = 0.0;

    for (int i = 0; i < services.length; i++) {
      final service = services[i];

      print('──────────────────────────────────────');
      print('🔹 Service #$i');
      print('   ▸ ID: ${service.id}');
      print('   ▸ Name: ${service.title}');
      print('   ▸ Raw status: ${service.status}');
      print('   ▸ Category name: ${service.categoryName}');

      final String statusRaw = service.status.toLowerCase();
      final String category = (service.categoryName ?? '').toLowerCase();

      /// 1️⃣ Detect ride service
      final bool isRideService =
          category.contains('ride') || category.contains('airport');

      print('   🚗 Is ride service: $isRideService');

      /// 2️⃣ Resolve OrderStatus
      late OrderStatus status;

      switch (statusRaw) {
        case 'draft':
          status = OrderStatus.draft;
          break;
        case 'seller_approved':
        case 'approved':
          status = OrderStatus.sellerApproved;
          break;
        case 'client_paid':
        case 'booked':
          status = OrderStatus.clientPaid;
          break;
        case 'seller_on_the_way':
          status = OrderStatus.sellerOnTheWay;
          break;
        case 'seller_on_spot':
          status = OrderStatus.sellerOnSpot;
          break;
        case 'service_completed':
        case 'finished_service':
          status = OrderStatus.serviceCompleted;
          break;
        case 'finished':
        case 'completed':
          status = OrderStatus.finished;
          break;
        default:
          print('   ⚠️ Unknown status "$statusRaw" → defaulting to draft');
          status = OrderStatus.draft;
      }

      print('   🔁 Mapped OrderStatus: $status');

      /// 3️⃣ Get current step index
      int currentStep;

      if (isRideService) {
        print('   📍 Using RIDE service step flow');
        switch (status) {
          case OrderStatus.draft:
            currentStep = 0;
            break;
          case OrderStatus.sellerApproved:
            currentStep = 1;
            break;
          case OrderStatus.clientPaid:
            currentStep = 2;
            break;
          case OrderStatus.sellerOnTheWay:
            currentStep = 3;
            break;
          case OrderStatus.sellerOnSpot:
            currentStep = 4;
            break;
          case OrderStatus.serviceCompleted:
            currentStep = 5;
            break;
          case OrderStatus.finished:
            currentStep = 6;
            break;
        }
      } else {
        print('   📦 Using NON-RIDE service step flow');
        switch (status) {
          case OrderStatus.draft:
            currentStep = 0;
            break;
          case OrderStatus.sellerApproved:
            currentStep = 1;
            break;
          case OrderStatus.clientPaid:
            currentStep = 2;
            break;
          case OrderStatus.serviceCompleted:
            currentStep = 3;
            break;
          case OrderStatus.finished:
            currentStep = 4;
            break;
          default:
            print('   ⚠️ Unexpected status in non-ride → step 0');
            currentStep = 0;
        }
      }

      print('   🪜 Current step index: $currentStep');

      /// 4️⃣ Total steps
      final int totalSteps = isRideService ? 7 : 5;
      print('   🔢 Total steps: $totalSteps');

      /// 5️⃣ Progress for this service
      final double serviceProgress = (currentStep + 1) / totalSteps;

      print(
          '   📈 Service progress: ${(serviceProgress * 100).toStringAsFixed(1)}%');

      totalProgress += serviceProgress;
    }

    /// 6️⃣ Average progress
    final double averageProgress = totalProgress / services.length;

    print('══════════════════════════════════════');
    print(
        '✅ FINAL ORDER PROGRESS: ${(averageProgress * 100).toStringAsFixed(1)}%');
    print('══════════════════════════════════════');

    return averageProgress;
  }

  double calculateServiceProgress(ServiceModel service) {
    final String statusRaw = service.status.toLowerCase();
    final String category = (service.categoryName ?? '').toLowerCase();

    print('🧮 Calculating progress for service ID=${service.id}');

    /// Detect ride service
    final bool isRideService =
        category.contains('ride') || category.contains('airport');

    print('🚗 Is ride service: $isRideService');

    /// Resolve OrderStatus
    late OrderStatus status;

    switch (statusRaw) {
      case 'draft':
        status = OrderStatus.draft;
        break;
      case 'seller_approved':
      case 'approved':
        status = OrderStatus.sellerApproved;
        break;
      case 'client_paid':
      case 'booked':
        status = OrderStatus.clientPaid;
        break;
      case 'seller_on_the_way':
        status = OrderStatus.sellerOnTheWay;
        break;
      case 'seller_on_spot':
        status = OrderStatus.sellerOnSpot;
        break;
      case 'service_completed':
      case 'finished_service':
        status = OrderStatus.serviceCompleted;
        break;
      case 'finished':
      case 'completed':
        status = OrderStatus.finished;
        break;
      default:
        status = OrderStatus.draft;
    }

    print('🔁 Mapped status: $status');

    /// Step index
    int currentStep = 0;

    if (isRideService) {
      print('📍 Using RIDE flow');
      switch (status) {
        case OrderStatus.draft:
          currentStep = 0;
          break;
        case OrderStatus.sellerApproved:
          currentStep = 1;
          break;
        case OrderStatus.clientPaid:
          currentStep = 2;
          break;
        case OrderStatus.sellerOnTheWay:
          currentStep = 3;
          break;
        case OrderStatus.sellerOnSpot:
          currentStep = 4;
          break;
        case OrderStatus.serviceCompleted:
          currentStep = 5;
          break;
        case OrderStatus.finished:
          currentStep = 6;
          break;
      }
    } else {
      print('📦 Using NON-RIDE flow');
      switch (status) {
        case OrderStatus.draft:
          currentStep = 0;
          break;
        case OrderStatus.sellerApproved:
          currentStep = 1;
          break;
        case OrderStatus.clientPaid:
          currentStep = 2;
          break;
        case OrderStatus.serviceCompleted:
          currentStep = 3;
          break;
        case OrderStatus.finished:
          currentStep = 4;
          break;
        default:
          currentStep = 0;
      }
    }

    final int totalSteps = isRideService ? 7 : 5;
    final double progress = (currentStep + 1) / totalSteps;

    print('🪜 Step: $currentStep / $totalSteps');
    print('📈 Progress: ${(progress * 100).toStringAsFixed(1)}%');
    print('────────────────────────────');

    return progress;
  }

  factory OrderDetails.fromJson(Map<String, dynamic> json) {
    return OrderDetails(
      id: json['id'] ?? 0,
      rating: json['is_rated'] ?? true,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      totalPrice: json['total_price']?.toString() ?? '0',
      startDate: json['start_date'] != null
          ? DateTime.tryParse(json['start_date'])
          : null,
      endDate:
          json['end_date'] != null ? DateTime.tryParse(json['end_date']) : null,
      termsAndConditions: (json['terms_and_conditions'] as List? ?? [])
          .map((x) => TermAndCondition.fromJson(x))
          .toList(),
      provider: Provider.fromJson(json['provider'] ?? {}),
      services: (json['services'] as List? ?? [])
          .map((x) => ServiceModel.fromJson(x))
          .toList(),
      proof: json['proof'],
    );
  }
}

class TermAndCondition {
  final int id;
  final String description;
  final int isAccepted;
  final String createdAt;

  TermAndCondition({
    required this.id,
    required this.description,
    required this.isAccepted,
    required this.createdAt,
  });

  factory TermAndCondition.fromJson(Map<String, dynamic> json) {
    return TermAndCondition(
      id: json['id'] ?? 0,
      description: json['description'] ?? '',
      isAccepted: json['is_accepted'] ?? 0,
      createdAt: json['created_at'] ?? '',
    );
  }
}

class Provider {
  final int id;
  final String fullName;
  final String? profilePicture;
  final String? publicPhoneNumber;

  Provider({
    required this.id,
    required this.fullName,
    this.profilePicture,
    this.publicPhoneNumber,
  });

  factory Provider.fromJson(Map<String, dynamic> json) {
    return Provider(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? '',
      profilePicture: json['profile_picture'],
      publicPhoneNumber: json['public_phone_number'],
    );
  }
}

class BeautifulLoader extends StatefulWidget {
  const BeautifulLoader({super.key});

  @override
  State<BeautifulLoader> createState() => _BeautifulLoaderState();
}

class _BeautifulLoaderState extends State<BeautifulLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _iconController;
  late Animation<double> _rotationAnimation;

  int _dotCount = 0;
  String _loadingText = "Chargement";
  Timer? _dotTimer;

  @override
  void initState() {
    super.initState();

    // Flip animation for the icon
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    _rotationAnimation =
        Tween<double>(begin: 0, end: pi * 2).animate(_iconController);

    // Dot animation logic
    _dotTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      setState(() {
        _dotCount = (_dotCount + 1) % 4;
      });
    });
  }

  @override
  void dispose() {
    _iconController.dispose();
    _dotTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String dots = "." * _dotCount;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _rotationAnimation,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotationAnimation.value,
                child: Icon(
                  Icons.autorenew,
                  size: 48,
                  color: ColorConstants().primaryColor,
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Text(
            "$_loadingText$dots",
            style: const TextStyle(
              fontSize: 18,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class CollapsibleServiceWidget extends StatefulWidget {
  final ServiceModel service;
  final OrderDetails order;
  final String orderId;
  final VoidCallback fetchOrderDetails;

  const CollapsibleServiceWidget({
    Key? key,
    required this.service,
    required this.order,
    required this.orderId,
    required this.fetchOrderDetails,
  }) : super(key: key);

  @override
  State<CollapsibleServiceWidget> createState() =>
      _CollapsibleServiceWidgetState();
}

class _CollapsibleServiceWidgetState extends State<CollapsibleServiceWidget>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;

  /// Optional: smooth arrow rotation
  late final AnimationController _controller;
  late final Animation<double> _arrowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _arrowAnimation = Tween<double>(begin: 0, end: 0.5).animate(_controller);
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ColorConstants().borderColor,
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// HEADER
            InkWell(
              onTap: _toggleExpanded,
              child: Row(
                children: [
                  Image.asset(
                    Constants().getIconForService(service.categoryName),
                    width: 28,
                    height: 28,
                    color: ColorConstants().primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      Constants().getDisplayName(service.title),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: ColorConstants().primaryColor),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      formatStatus(service.status),
                      style: TextStyle(color: ColorConstants().primaryColor),
                    ),
                  ),
                  const SizedBox(width: 8),
                  RotationTransition(
                    turns: _arrowAnimation,
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: ColorConstants().primaryColor,
                    ),
                  ),
                ],
              ),
            ),

            /// ANIMATED EXPANDABLE CONTENT
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: ConstrainedBox(
                constraints: _isExpanded
                    ? const BoxConstraints()
                    : const BoxConstraints(maxHeight: 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    _buildServiceDetails(service), // ← YOUR EXISTING METHOD
                    const SizedBox(height: 16),
                    AddOnsProgressWidget(
                      progress: widget.order!.calculateServiceProgress(service),
                      status: service.status,
                      categoryName: service.categoryName,
                      onConfirm: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => OrderTrackingPage(
                                    id: int.tryParse(
                                            widget.order.id.toString()) ??
                                        -1,
                                    service: service,
                                  )),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceDetails(ServiceModel service) {
    final category = service.categoryName.toLowerCase();

    final List<Widget> details = [];

    if (category.contains("airport") || category.contains("ride")) {
      if (service.carPictures.isNotEmpty) {
        details.add(_buildImageCarousel(service.carPictures, 'Vehicle'));
      }
      if (service.carRegistrations.isNotEmpty) {
        details.add(_buildImageCarousel(service.carRegistrations, 'Registration'));
      }
      if (service.startDate?.date != null)
        details.add(_rowIfValid(
          Icons.calendar_today,
          "Date",
          _formatDate(service.startDate!.date),
        ));
      details.add(_rowIfValid(Icons.access_time, "Time", service.startTime));
      details.add(_rowIfValid(Icons.location_on, "Pickup", service.pickup?.address));
      details.add(_rowIfValid(Icons.flag, "Dropoff", service.dropoff?.address));
      details.add(_rowIfValid(
          Icons.people, "Passengers", service.passengersCount?.toString()));
      details.add(_rowIfValid(Icons.speed, "Price / km",
          service.pricePerKm != null ? "${service.pricePerKm} C\$" : null));
      details.add(_rowIfValid(Icons.attach_money, "Base Price", "${ getCalculatedPrice(service)} C\$"));
    } else if (category.contains("accommodation")) {
      if (service.roomPictures.isNotEmpty) {
        details.add(_buildImageCarousel(service.roomPictures, 'Room'));
      }
      details.add(_rowIfValid(Icons.people, "Guests", service.guestsCount?.toString()));
      details.add(_rowIfValid(
          Icons.nightlight,
          "Price / Night",
          service.servicePricePerNight != null
              ? "${service.servicePricePerNight} C\$"
              : null));
      if (service.startDate?.date != null)
        details.add(_rowIfValid(
          Icons.calendar_today,
          "From",
          _formatDate(service.startDate!.date),
        ));
      if (service.endDate?.date != null)
        details.add(_rowIfValid(
          Icons.event,
          "To",
          _formatDate(service.endDate!.date),
        ));
      details.add(_rowIfValid(
          Icons.attach_money, "Total Price", "${service.price} C\$"));
    } else if (category.contains("visa") ||
        category.contains("paper") ||
        category.contains("document")) {
      if (service.startDate?.date != null)
        details.add(_rowIfValid(
          Icons.calendar_today,
          "Start Date",
          _formatDate(service.startDate!.date),
        ));
      if (service.endDate?.date != null)
        details.add(_rowIfValid(
          Icons.event,
          "End Date",
          _formatDate(service.endDate!.date),
        ));
      details.add(_rowIfValid(Icons.location_on, "Location", service.pickup?.address));
      details.add(_rowIfValid(Icons.attach_money, "Price", "${service.price} C\$"));
      if (service.serviceOptions != null)
        details.addAll(service.serviceOptions!.entries.map((entry) {
          return _rowIfValid(
            Icons.check_circle,
            entry.key
                .replaceAll('_', ' ')
                .replaceAll('sim', 'sin')
                .replaceFirstMapped(
                  RegExp(r'^.'),
                  (match) => match.group(0)!.toUpperCase(),
                ),
            "${entry.value['price']} C\$",
          );
        }));
    } else {
      if (service.carPictures.isNotEmpty) {
        details.add(_buildImageCarousel(service.carPictures, 'Images'));
      }
      if (service.startDate?.date != null)
        details.add(_rowIfValid(
          Icons.calendar_today,
          "Date",
          _formatDate(service.startDate!.date),
        ));
      if (service.endDate?.date != null)
        details.add(_rowIfValid(
          Icons.event,
          "End Date",
          _formatDate(service.endDate!.date),
        ));
      details.add(_rowIfValid(Icons.location_on, "Pickup", service.pickup?.address));
      details.add(_rowIfValid(Icons.flag, "Dropoff", service.dropoff?.address));
      details.add(_rowIfValid(Icons.attach_money, "Price", "${service.price} C\$"));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: details,
    );
  }

  Widget _buildImageCarousel(List<String> images, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Icon(Icons.image, size: 16, color: ColorConstants().primaryColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ColorConstants().primaryColor,
                ),
              ),
            ],
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 150,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.only(right: index < images.length - 1 ? 8 : 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      images[index],
                      height: 150,
                      width: 200,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 150,
                          width: 200,
                          color: Colors.grey[200],
                          child: const Icon(
                            Icons.broken_image,
                            color: Colors.grey,
                            size: 40,
                          ),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 150,
                          width: 200,
                          color: Colors.grey[200],
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                              strokeWidth: 2,
                              color: ColorConstants().primaryColor,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _rowIfValid(IconData icon, String label, String? value) {
    if (value == null ||
        value.trim().isEmpty ||
        value.toLowerCase() == 'null') {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _infoRow(icon, "$label: $value"),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return "${date.day}-${date.month}-${date.year}";
  }

  Widget _infoRow(
    IconData icon,
    String label, {
    String? trailing,
  }) {
    final bool isPrice = icon == Icons.attach_money;

    if (isPrice) {
      // 💰 SUBTLE PRICE ROW
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              Icons.attach_money,
              size: 16,
              color: Colors.green.shade700,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
          ],
        ),
      );
    }

    // ℹ️ NORMAL INFO ROW (unchanged, slightly cleaner spacing)
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                  if (trailing != null)
                    TextSpan(
                      text: trailing,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
