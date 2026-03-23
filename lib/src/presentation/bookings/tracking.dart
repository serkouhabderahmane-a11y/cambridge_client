import 'dart:convert';
import 'dart:math';

import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/core/stars.dart';
import 'package:canbridge_clean/src/presentation/bookings/current.dart';
import 'package:canbridge_clean/src/presentation/bookings/detailsorder.dart';
import 'package:canbridge_clean/src/presentation/bookings/summary.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/history.dart';
import 'package:canbridge_clean/src/presentation/screens/review/review.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_clean/src/routes/Nvigation.dart';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:canbridge_clean/src/presentation/bookings/order_refresh.dart';

String? getCalculatedPrice(ServiceModel service) {
  if (service.price.isNotEmpty && service.price != '0' && service.price != 'null') {
    final price = double.tryParse(service.price);
    if (price != null && price > 0) {
      return '${price.toStringAsFixed(2)}';
    }
  }
  
  final distance = _calculateDistance(service.pickup, service.dropoff);
  if (distance == null) return null;
  
  final pricePerKm = double.tryParse(service.pricePerKm ?? '');
  if (pricePerKm == null || pricePerKm <= 0) return null;
  
  final calculatedPrice = distance * pricePerKm;
  return 'C\$ ${calculatedPrice.toStringAsFixed(2)}';
}

double? _calculateDistance(LocationModel? pickup, LocationModel? dropoff) {
  if (pickup == null || dropoff == null) return null;
  
  final pickupLat = pickup.latitude;
  final pickupLng = pickup.longitude;
  final dropoffLat = dropoff.latitude;
  final dropoffLng = dropoff.longitude;
  
  if (pickupLat == null || pickupLng == null || 
      dropoffLat == null || dropoffLng == null) return null;
  
  const earthRadius = 6371.0;
  
  final toRad = (double degree) => degree * pi / 180;
  
  final dLat = toRad(dropoffLat - pickupLat);
  final dLng = toRad(dropoffLng - pickupLng);
  
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(toRad(pickupLat)) * cos(toRad(dropoffLat)) * 
      sin(dLng / 2) * sin(dLng / 2);
  
  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  
  return earthRadius * c;
}

class OrderTrackingPage extends StatefulWidget {
  final int id;
  final ServiceModel service;
  const OrderTrackingPage({super.key, required this.service, required this.id});

  @override
  _OrderTrackingPageState createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends State<OrderTrackingPage> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(
            color: Colors.black), // Makes the back button and icons black
        title: const Text(
          'Order tracking',
          style: TextStyle(color: Colors.black), // Makes the title text black
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              _showCancelPopup(context);
            },
          )
        ],
        elevation: 1, // Optional: slight shadow for separation
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _orderCard(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            TrackingTimeline(
              id: widget.id,
              service: widget.service,
            )
          ],
        ),
      ),
    );
  }

  Widget _orderCard() {
    ServiceModel service = widget.service;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ColorConstants().borderColor,
          width: 1,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.only(bottom: 12, top: 24),
        child: Container(
          padding: const EdgeInsets.only(left: 16, right: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                        /// 🔹 Service title from model
                        Text(
                          service.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        //   RatingStars(rating: 3)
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
                            formatStatus(service.status),
                            style: TextStyle(
                              color: ColorConstants().primaryColor,
                            ),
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
              if (_isExpanded) _buildServiceDetails(service),

              /*  if (_isExpanded)
                AddOnsConfirmationWidget(
                  addOns: "",
                  progress: 0,
                  showProgressButton: true, // ✅ passed down
                  onConfirm: () => {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OrderTrackingPage(
                          service: widget.service,
                          id: widget.id,
                        ),
                      ),
                    )
                  },
                )*/
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceDetails(ServiceModel service) {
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
          _rowIfValid(Icons.attach_money, "Base Price", getCalculatedPrice(service)),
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

  Widget _timelineWidget(String status) {
    // default steps
    String step1 = "Order\nplaced";
    String step2 = "Approval\npending";
    String step3 = "Seller\napproved";

    Icon step1Icon = const Icon(Icons.check_circle, color: Colors.blue);
    Icon step2Icon = const Icon(Icons.check_circle, color: Colors.orange);
    Icon step3Icon =
        const Icon(Icons.radio_button_unchecked, color: Colors.grey);

    Color step1Color = Colors.blue;
    Color step2Color = Colors.grey;
    Color step3Color = Colors.grey;

    // 🔹 Handle status = draft
    if (status == "draft") {
      step1 = "Payment\nbooked";
      step2 = "Seller\napproval";
      step3 = "Client\npayment";

      step1Icon = const Icon(Icons.check_circle, color: Colors.blue);
      step2Icon = const Icon(Icons.hourglass_empty, color: Colors.orange);
      step3Icon = const Icon(Icons.radio_button_unchecked, color: Colors.grey);

      step1Color = Colors.blue;
      step2Color = Colors.orange;
      step3Color = Colors.grey;
    }

    return Row(
      children: [
        // Step 1
        Column(
          children: [
            step1Icon,
            Text(
              step1,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: step1Color),
            )
          ],
        ),

        Expanded(
          child: Divider(thickness: 2, color: step2Color),
        ),

        // Step 2
        Column(
          children: [
            step2Icon,
            Text(
              step2,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: step2Color),
            )
          ],
        ),

        Expanded(
          child: Divider(thickness: 2, color: step3Color),
        ),

        // Step 3
        Column(
          children: [
            step3Icon,
            Text(
              step3,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: step3Color),
            )
          ],
        ),
      ],
    );
  }

  void _showCancelPopup(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(context); // close first popup
                  _showCancelForm(context); // open second
                },
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text(
                  "Request order cancelation",
                  style: TextStyle(color: Colors.red),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCancelForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, controller) {
            return Container(
                decoration: const BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  image: DecorationImage(
                    image: AssetImage('assets/images/Rectangle 226.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    // Background image with top gradient

                    Positioned(
                      right: 20,
                      top: 20,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () =>
                            Navigator.of(context, rootNavigator: true).pop(),
                      ),
                    ),
                    // Foreground white content container
                    Container(
                      decoration: const BoxDecoration(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      padding: EdgeInsets.only(
                        left: 20,
                        right: 20,
                        top: 30,
                        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                      ),
                      child: ListView(
                        controller: controller,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Cancel order form",
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: Colors.grey), // Grey border
                            ),
                            child: const TextField(
                              decoration: InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                                hintText: "Cancelation reason",
                                hintStyle:
                                    TextStyle(color: Colors.grey), // Grey hint
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: Colors.grey), // Grey border
                            ),
                            child: const TextField(
                              maxLines: 6,
                              decoration: InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                                hintText: "Explanation",
                                hintStyle:
                                    TextStyle(color: Colors.grey), // Grey hint
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4A90E2),
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(50),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              // Handle submit
                            },
                            child: Text(
                              "Submit",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Center(
                            child: Text(
                              "Our team will review your request and\nbe back to you as soon as possible",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ));
          },
        );
      },
    );
  }
}

enum OrderStatus {
  draft,
  sellerApproved,
  clientPaid,
  sellerOnTheWay,
  sellerOnSpot,
  serviceCompleted,
  finished,
}

int getCurrentStepIndex(OrderStatus status) {
  switch (status) {
    case OrderStatus.draft:
      return 0;
    case OrderStatus.sellerApproved:
      return 1;
    case OrderStatus.clientPaid:
      return 2;
    case OrderStatus.sellerOnTheWay:
      return 3;
    case OrderStatus.sellerOnSpot:
      return 4;
    case OrderStatus.serviceCompleted:
      return 5;
    case OrderStatus.finished:
      return 6;
  }
}

OrderStatus getOrderStatusFromString(String status) {
  switch (status.toLowerCase()) {
    case 'draft':
      return OrderStatus.draft;

    case 'provider_approved':
      return OrderStatus.sellerApproved;

    case 'booked':
      return OrderStatus.clientPaid;

    case 'driver_arrived':
      return OrderStatus.sellerOnTheWay;

    case 'in_progress':
      return OrderStatus.sellerOnSpot;

    case 'driver_arrived_dest':
      return OrderStatus.serviceCompleted;

    case 'customer_approved':
    case 'completed':
      return OrderStatus.finished;

    default:
      return OrderStatus.draft; // fallback to avoid crash
  }
}

class TrackingTimeline extends StatefulWidget {
  final int id;
  final ServiceModel service;
  const TrackingTimeline({super.key, required this.service, required this.id});

  @override
  State<TrackingTimeline> createState() => _TrackingTimelineState();
}

class _TrackingTimelineState extends State<TrackingTimeline> {
  late OrderStatus status;

  @override
  void initState() {
    super.initState();
    status = getOrderStatusFromString(widget.service.status);
  }

  @override
  void didUpdateWidget(TrackingTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update status when service status changes (e.g., after payment)
    if (oldWidget.service.status != widget.service.status) {
      setState(() {
        status = getOrderStatusFromString(widget.service.status);
      });
    }
  }

  // Generate service-specific timeline steps
  List<TimelineStep> _getTimelineStepsForService(ServiceModel service) {
    final categoryName = service.categoryName.toLowerCase();
    final isRideService = categoryName == 'ride' || categoryName == 'airport pickup';
    final isAccommodation = categoryName == 'accommodation assistance';
    final isPaperService = categoryName == 'paper service';
    
    // Get appropriate terminology
    String providerName;
    if (isRideService) {
      providerName = 'Driver';
    } else if (isAccommodation) {
      providerName = 'Host';
    } else if (isPaperService) {
      providerName = 'Agent';
    } else {
      providerName = 'Seller';
    }
    
    final steps = [
      TimelineStep("Waiting $providerName approval", Icons.hourglass_empty),
      TimelineStep("$providerName approved – Pay now", Icons.payment),
      TimelineStep("Payment confirmed", Icons.check_circle_outline),
    ];
    
    // Add route steps only for ride services
    if (isRideService) {
      steps.addAll([
        TimelineStep("$providerName on the way", Icons.directions_car),
        TimelineStep("$providerName arrived", Icons.location_on),
      ]);
    } else if (isAccommodation) {
      steps.addAll([
        TimelineStep("Preparing accommodation", Icons.home_work),
        TimelineStep("Ready for check-in", Icons.key),
      ]);
    } else if (isPaperService) {
      steps.addAll([
        TimelineStep("Processing documents", Icons.description),
        TimelineStep("Documents ready", Icons.assignment_turned_in),
      ]);
    } else {
      // Default for other services
      steps.addAll([
        TimelineStep("$providerName preparing", Icons.build_circle),
        TimelineStep("Service in progress", Icons.work),
      ]);
    }
    
    // Add completion steps
    steps.addAll([
      TimelineStep("Service completed", Icons.task_alt),
      TimelineStep("Finished", Icons.flag),
    ]);
    
    return steps;
  }

  @override
  Widget build(BuildContext context) {
    final categoryName = widget.service.categoryName?.toLowerCase() ?? '';
    final isRideService = categoryName == 'ride' || categoryName == 'airport pickup';
    
    // Generate service-specific timeline steps
    final displayedSteps = _getTimelineStepsForService(widget.service);

    // Map the current OrderStatus to the corresponding step title, then find its index
    String stepTitleForStatus(OrderStatus st) {
      final terminology = _getServiceTerminology(widget.service.categoryName);
      
      switch (st) {
        case OrderStatus.draft:
          return "Waiting ${terminology.providerTitle} approval";
        case OrderStatus.sellerApproved:
          return "${terminology.providerTitle} approved – Pay now";
        case OrderStatus.clientPaid:
          return "Payment confirmed";
        case OrderStatus.sellerOnTheWay:
          return isRideService ? terminology.providerActionTitle : "Preparing service";
        case OrderStatus.sellerOnSpot:
          return isRideService ? terminology.providerArrivedTitle : "Service in progress";
        case OrderStatus.serviceCompleted:
          return "Service completed";
        case OrderStatus.finished:
          return "Finished";
      }
    }

    final currentTitle = stepTitleForStatus(status);
    int currentIndex =
        displayedSteps.indexWhere((s) => s.title == currentTitle);
    if (currentIndex == -1) {
      // If the current status maps to a step that's been filtered out, clamp to nearest
      final fallback =
          displayedSteps.indexWhere((s) => s.title == 'Payment confirmed');
      currentIndex = fallback >= 0 ? fallback : 0;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Order Progress",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          _buildInteractionCard(context, status, widget.service),
          const SizedBox(height: 24),
          Column(
            children: List.generate(displayedSteps.length, (index) {
              final step = displayedSteps[index];

              return _TimelineRow(
                step: step,
                isDone: index < currentIndex,
                isCurrent: index == currentIndex,
                isLast: index == displayedSteps.length - 1,
                onTap: null,
              );
            }),
          ),
        ],
      ),
    );
  }

  void _goToNextStep() {
    final currentIndex = getCurrentStepIndex(status);

    if (currentIndex < OrderStatus.values.length - 1) {
      final nextStatus = OrderStatus.values[currentIndex + 1];

      setState(() {
        status = nextStatus;
      });

      // 🔔 Show friendly notification with service-specific message
      toastWidget(
        isError: false,
        message: getStepNotificationMessage(nextStatus, widget.service),
      );
    }
  }

  String getStepNotificationMessage(OrderStatus status, ServiceModel service) {
    final terminology = _getServiceTerminology(service.categoryName);
    final category = service.categoryName.toLowerCase();
    final isRideService = category == 'ride' || category == 'airport pickup';
    
    switch (status) {
      case OrderStatus.draft:
        return "Your order has been created and is waiting for ${terminology.providerTitle.toLowerCase()} approval.";

      case OrderStatus.sellerApproved:
        return "✅ The ${terminology.providerTitle.toLowerCase()} approved your request. You can now proceed with payment.";

      case OrderStatus.clientPaid:
        if (isRideService) {
          return "💳 Payment received. Your driver is preparing for pickup.";
        } else if (category == 'accommodation assistance') {
          return "💳 Payment confirmed. Your host is preparing the accommodation.";
        } else if (category == 'paper service') {
          return "💳 Payment received. Your agent is preparing your documents.";
        }
        return "💳 Payment received successfully. The ${terminology.providerTitle.toLowerCase()} is preparing for the service.";

      case OrderStatus.sellerOnTheWay:
        if (isRideService) {
          return "🚗 Your driver is on the way to your location.";
        }
        return "🚀 The service preparation is underway.";

      case OrderStatus.sellerOnSpot:
        if (isRideService) {
          return "📍 Your driver has arrived at the pickup location.";
        } else if (category == 'accommodation assistance') {
          return "🏠 Your accommodation is ready for check-in.";
        } else if (category == 'paper service') {
          return "📋 Your documents are ready for review/pickup.";
        }
        return "📍 The ${terminology.providerTitle.toLowerCase()} has arrived at the service location.";

      case OrderStatus.serviceCompleted:
        return "✨ The service has been completed successfully!";

      case OrderStatus.finished:
        return "🏁 Order finished. Thank you for using our platform!";
    }
  }

  final demoTerms = [
    TermAndCondition(
      id: 1,
      description:
          "Cancellation is allowed up to 24 hours before the service start time.",
      isAccepted: 1,
      createdAt: DateTime.now().toIso8601String(),
    ),
    TermAndCondition(
      id: 2,
      description: "Full payment is required before the service begins.",
      isAccepted: 1,
      createdAt: DateTime.now().toIso8601String(),
    ),
  ];

  // Helper method to get service-specific terminology
  ServiceTerminology _getServiceTerminology(String categoryName) {
    final category = categoryName.toLowerCase();
    
    switch (category) {
      case 'ride':
      case 'airport pickup':
        return ServiceTerminology(
          providerTitle: 'Driver',
          providerActionTitle: 'Driver on the way',
          providerArrivedTitle: 'Driver has arrived',
          preparingMessage: 'Your driver is preparing and will head to your location on time.',
          onTheWayMessage: 'Good news! Your driver is currently on the way to your location.',
          arrivedMessage: 'Your driver has arrived at the pickup location.',
        );
      case 'accommodation assistance':
        return ServiceTerminology(
          providerTitle: 'Host',
          providerActionTitle: 'Host preparing',
          providerArrivedTitle: 'Ready for check-in',
          preparingMessage: 'Your host is preparing the accommodation for your arrival.',
          onTheWayMessage: 'Your accommodation is being prepared for your stay.',
          arrivedMessage: 'Your accommodation is ready for check-in.',
        );
      case 'paper service':
        return ServiceTerminology(
          providerTitle: 'Agent',
          providerActionTitle: 'Processing documents',
          providerArrivedTitle: 'Documents ready',
          preparingMessage: 'Your agent is preparing your documents for processing.',
          onTheWayMessage: 'Your documents are being processed.',
          arrivedMessage: 'Your documents are ready for review/pickup.',
        );
      default:
        return ServiceTerminology(
          providerTitle: 'Seller',
          providerActionTitle: 'Seller on the way',
          providerArrivedTitle: 'Seller has arrived',
          preparingMessage: 'The seller is preparing and will head to your location on time.',
          onTheWayMessage: 'Good news! The seller is currently on the way to your location.',
          arrivedMessage: 'The seller is now at the location. The service will start shortly.',
        );
    }
  }

  StepInteraction getStepInteraction(
    BuildContext context,
    OrderStatus status,
    ServiceModel service,
  ) {
    final terminology = _getServiceTerminology(service.categoryName);
    final isRideService = service.categoryName.toLowerCase() == 'ride' || 
                          service.categoryName.toLowerCase() == 'airport pickup';
    
    switch (status) {
      case OrderStatus.draft:
        return StepInteraction(
          title: "Waiting for ${terminology.providerTitle.toLowerCase()} approval",
          message:
              "The ${terminology.providerTitle.toLowerCase()} has received your request and will review it shortly. "
              "You'll be notified as soon as they approve.",
        );

      case OrderStatus.sellerApproved:
        return StepInteraction(
          title: "Payment required",
          message:
              "The ${terminology.providerTitle.toLowerCase()} has approved your request. Please complete the payment "
              "to confirm your booking.",
          action: ElevatedButton.icon(
            icon: const Icon(Icons.payment),
            label: const Text("Pay now"),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              backgroundColor: ColorConstants().primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OrderSummaryPage(
                    order: OrderDetails(
                      rating: false,
                      id: widget.id,
                      title: service.title,
                      description: service.description ?? '',
                      status: "seller_approved",
                      totalPrice: service.price,
                      startDate: service.startDate?.date ?? DateTime.now().add(const Duration(days: 3)),
                      endDate: service.endDate?.date ?? DateTime.now().add(const Duration(days: 3, hours: 6)),
                      termsAndConditions: demoTerms,
                      provider: demoProvider,
                      services: [service],
                      proof: null,
                    ),
                  ),
                ),
              );
            },
          ),
        );

      case OrderStatus.clientPaid:
        return StepInteraction(
          title: "Payment confirmed",
          message: "Your payment was successful. ${terminology.preparingMessage}",
        );

      case OrderStatus.sellerOnTheWay:
        return StepInteraction(
          title: terminology.providerActionTitle,
          message: terminology.onTheWayMessage,
        );

      case OrderStatus.sellerOnSpot:
        return StepInteraction(
          title: terminology.providerArrivedTitle,
          message: terminology.arrivedMessage,
        );

      case OrderStatus.serviceCompleted:
        final actionButton = isRideService 
          ? ElevatedButton.icon(
              icon: const Icon(Icons.check_circle),
              label: const Text("Confirm arrival"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: ColorConstants().primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                markOrderAsArrived(
                  orderId: widget.id,
                  providerId: service.id,
                );
              },
            )
          : OutlinedButton.icon(
              icon: const Icon(Icons.star),
              label: const Text("Leave a review"),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReviewScreen(
                      orderId: widget.id,
                    ),
                  ),
                );
              },
            );
            
        return StepInteraction(
          title: "Service completed",
          message: isRideService 
            ? "Your ride has been completed. Please confirm your arrival to finish the order."
            : "Thank you for using our platform. You can now leave a review.",
          action: actionButton,
        );

      case OrderStatus.finished:
        return StepInteraction(
          title: "Order finished",
          message:
              "The service has been completed successfully. We hope you enjoyed it!",
        );
    }
  }

  Future<void> markOrderAsArrived({
    required int orderId,
    required int providerId,
  }) async {
    print('🚀 markOrderAsArrived() called');
    print('📦 orderId: $orderId');
    print('👤 providerId: $providerId');
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    String? token = prefs.getString('tokenClient');
    print('Token: $token');
    final String url =
        'https://canbridge.devarch-digital.com/api/customer/order/$orderId/$providerId/finish';

    print('🌐 URL: $url');

    _showLoadingDialog();

    try {
      print('📡 Sending POST request... $token');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('📥 Response received');
      print('📊 Status Code: ${response.statusCode}');
      print('📄 Raw Body: ${response.body}');

      _hideLoadingDialog();

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('🎉 Order marked as arrived');

        final Map<String, dynamic> jsonData = json.decode(response.body);
        print('🧩 Decoded JSON: $jsonData');
        setState(() {
          status = OrderStatus.finished;
        });

        // Notify other parts of the app (orders list, order details) to refresh
        try {
          OrderRefresh.instance.notify();
        } catch (_) {}

        /*  Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ReviewScreen(), // 1 = OrdersPage
          ),
        );*/
        print('🟢 Order status changed to: OrderStatus.arrived');
      } else {
        print('❌ API Error: ${response.statusCode}');
        print('❌ Body: ${response.body}');
      }
    } catch (e, stackTrace) {
      _hideLoadingDialog();
      print('🔥 Exception: $e');
      print('📚 StackTrace: $stackTrace');
    }
  }

  // Show loading dialog
  void _showLoadingDialog() {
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
  }

  // Hide loading dialog
  void _hideLoadingDialog() {
    Navigator.of(context, rootNavigator: true).pop();
  }

  final demoProvider = Provider(
    id: 1,
    fullName: "John Catering Services",
    profilePicture: "https://i.pravatar.cc/150?img=12", // demo avatar
    publicPhoneNumber: "+212 600 123 456",
  );

  Widget _buildInteractionCard(
    BuildContext context,
    OrderStatus status,
    ServiceModel service,
  ) {
    final interaction = getStepInteraction(context, status, service);

    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  interaction.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            interaction.message,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          if (interaction.action != null) ...[
            const SizedBox(height: 16),
            interaction.action!,
          ]
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final TimelineStep step;
  final bool isDone;
  final bool isCurrent;
  final bool isLast;
  final VoidCallback? onTap;

  const _TimelineRow({
    required this.step,
    required this.isDone,
    required this.isCurrent,
    required this.isLast,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color mainColor = isDone
        ? Colors.green
        : isCurrent
            ? Colors.blue
            : Colors.grey;

    return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                _StatusIcon(
                  icon: step.icon,
                  isDone: isDone,
                  isCurrent: isCurrent,
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 42,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: mainColor.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isCurrent ? FontWeight.bold : FontWeight.w500,
                        color: mainColor,
                      ),
                    ),
                    if (isCurrent)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          "In progress",
                          style: TextStyle(fontSize: 12, color: Colors.blue),
                        ),
                      ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ));
  }
}

class _StatusIcon extends StatelessWidget {
  final IconData icon;
  final bool isDone;
  final bool isCurrent;

  const _StatusIcon({
    required this.icon,
    required this.isDone,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isCurrent
            ? const LinearGradient(
                colors: [Colors.blue, Colors.lightBlueAccent],
              )
            : null,
        color: isDone ? Colors.green : Colors.grey.shade300,
        border: Border.all(
          color: isCurrent ? Colors.blue : Colors.transparent,
          width: 2,
        ),
      ),
      child: Icon(
        isDone ? Icons.check : icon,
        size: 18,
        color: isCurrent || isDone ? Colors.white : Colors.grey.shade600,
      ),
    );
  }
}

class TimelineStep {
  final String title;
  final IconData icon;

  TimelineStep(this.title, this.icon);
}

// Note: timeline steps are now generated dynamically by _getTimelineStepsForService()
// based on service type to provide service-specific terminology

class InteractiveStep {
  final String title;
  final String subtitle;
  final IconData icon;
  final Gradient gradient;
  final StepStateType state;
  final Widget? action;
  final String? info;

  InteractiveStep({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.state,
    this.action,
    this.info,
  });
}

enum StepStateType { done, current, upcoming }

class StepInteraction {
  final String title;
  final String message;
  final Widget? action;

  StepInteraction({
    required this.title,
    required this.message,
    this.action,
  });
}

// Helper class for service-specific terminology
class ServiceTerminology {
  final String providerTitle;
  final String providerActionTitle;
  final String providerArrivedTitle;
  final String preparingMessage;
  final String onTheWayMessage;
  final String arrivedMessage;

  ServiceTerminology({
    required this.providerTitle,
    required this.providerActionTitle,
    required this.providerArrivedTitle,
    required this.preparingMessage,
    required this.onTheWayMessage,
    required this.arrivedMessage,
  });
}
