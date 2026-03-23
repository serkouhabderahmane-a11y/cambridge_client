import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/core/stars.dart';
import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';
import 'package:canbridge_clean/src/presentation/bookings/AirpportView.dart';
import 'package:canbridge_clean/src/presentation/bookings/colocation.dart';
import 'package:canbridge_clean/src/presentation/bookings/papaerservice.dart';
import 'package:canbridge_clean/src/presentation/bookings/rideView.dart';
import 'package:canbridge_clean/src/presentation/bookings/other_service.dart';
import 'package:canbridge_clean/src/presentation/bookings/booking_tabs.dart';
import 'package:canbridge_clean/src/presentation/bookings/tracking.dart';
import 'package:canbridge_clean/src/presentation/screens/chat/chat.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

class ProfileServicesScreen extends StatefulWidget {
  final ServicesData servicesData;
  final int packageId;
  const ProfileServicesScreen({
    super.key,
    required this.packageId,
    required this.servicesData,
  });

  static const routeName = "/Book-service";

  @override
  State<ProfileServicesScreen> createState() => _ProfileServicesScreenState();
}

class _ProfileServicesScreenState extends State<ProfileServicesScreen> {
  List<SubServices>? subServices;
  final List<bool> selected = [false, false, false, false];
  bool _isExpanded = false;
  final int _maxAboutLength = 100;
  int selectedCount = 0;
  
  // Track which service cards are expanded
  final Set<int> _expandedServiceIds = {};

  double totalSelectedPrice = 0;
/*
  Widget getServiceScreen(String title) {
    final key = title.toLowerCase().trim();
    switch (key) {
      case 'airport pickup':
      case 'airportpickup':
        return AirportPickupScreen(
          packageId: widget.packageId,
          servicesdata: [],
          selectedServices: selectedSubServices,
        );
      case 'ride':
        return RideScreen(
          packageId: widget.packageId,
          servicesdata: [],
          selectedServices: selectedSubServices,
        );
      case 'rental services':
      case 'accommodation assistance':
        return CoLocationScreen(
          packageId: widget.packageId,
          servicesdata: [],
          selectedServices: selectedSubServices,
          pageTitle: title,
        );
      case 'paper service':
        return PaperServiceScreen(
          packageId: widget.packageId,
          servicesdata: [],
          selectedServices: selectedSubServices,
        );
      case 'other services':
      case 'other service':
      case 'other':
        return OtherServicesScreen(
          packageId: widget.packageId,
          servicesdata: [],
          selectedServices: selectedSubServices,
        );
      default:
        return CoLocationScreen(
          packageId: widget.packageId,
          pageTitle: title,
          servicesdata: [],
          selectedServices: selectedSubServices,
        );
    }
  }
*/ /*
  void navigateToHighestPriorityService(BuildContext context) {
    if (selectedSubServices.isEmpty) return;

    // Priority order defined manually
    final priorityOrder = [
      'airport pickup',
      'ride',
      'accommodation assistance',
      'rental services',
      'paper service',
      'other services',
    ];

    String? matchedTitle;

    // Find the first matching service title in the selected list
    for (String priority in priorityOrder) {
      if (selectedSubServices.any((service) =>
          (service.title ?? '').toLowerCase().trim() == priority)) {
        final matchedService = selectedSubServices.firstWhere(
          (service) => (service.title ?? '').toLowerCase().trim() == priority,
        );
        print(matchedService.title);
        matchedTitle = matchedService.title;
        break;
      }
    }

    // If none match, pick the first from the list
    matchedTitle ??= selectedSubServices.first.title;

    // Navigate based on the normalized matched title
    final matchedKey = (matchedTitle ?? '').toLowerCase().trim();
    switch (matchedKey) {
      case 'airport pickup':
      case 'airportpickup':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AirportPickupScreen(
              packageId: widget.packageId,
              servicesdata: [],
              selectedServices: selectedSubServices,
            ),
          ),
        );
        break;

      case 'ride':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RideScreen(
              packageId: widget.packageId,
              servicesdata: [],
              selectedServices: selectedSubServices,
            ),
          ),
        );
        break;

      case 'accommodation assistance':
      case 'rental services':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CoLocationScreen(
              packageId: widget.packageId,
              pageTitle: matchedTitle ?? "",
              servicesdata: [],
              selectedServices: selectedSubServices,
            ),
          ),
        );
        break;

      case 'paper service':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaperServiceScreen(
              packageId: widget.packageId,
              servicesdata: [],
              selectedServices: selectedSubServices,
            ),
          ),
        );
        break;

      case 'other services':
      case 'other service':
      case 'other':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OtherServicesScreen(
              packageId: widget.packageId,
              servicesdata: [],
              selectedServices: selectedSubServices,
            ),
          ),
        );
        break;

      default:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CoLocationScreen(
              packageId: widget.packageId,
              pageTitle: matchedTitle ?? "",
              servicesdata: [],
              selectedServices: selectedSubServices,
            ),
          ),
        );
        break;
    }
  }*/

  @override
  void initState() {
    super.initState();

    // 🔍 Debug print full ServicesData
    debugPrintServicesData(widget.servicesData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: 16), // 16 margin on left and right
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: selectedCount == 0
                ? null
                : () {
                    // Open booking tabs and try to open the highest-priority selected service
                    final priorityOrder = [
                      'airport pickup',
                      'ride',
                      'accommodation assistance',
                      'rental services',
                      'paper service',
                      'other services',
                    ];

                    int initialIdx = 0;
                    for (final priority in priorityOrder) {
                      final found = selectedSubServices.indexWhere((s) =>
                          (s.title ?? s.category?.name ?? '')
                              .toLowerCase()
                              .trim() ==
                          priority);
                      if (found != -1) {
                        initialIdx = found;
                        break;
                      }
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookingTabsScreen(
                          selectedServices: selectedSubServices,
                          servicesdata: [],
                          packageId: widget.packageId,
                          initialIndex: initialIdx,
                        ),
                      ),
                    );
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: selectedCount == 0
                  ? Colors.grey
                  : ColorConstants().primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              elevation: 8,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  selectedCount == 0
                      ? Icons.remove_shopping_cart
                      : Icons.book_online,
                  size: 20,
                  color: Colors.white,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    selectedCount == 0
                        ? "No service selected"
                        : "$selectedCount service${selectedCount > 1 ? 's' : ''} selected",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: responsiveFontSize15,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (selectedCount > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${totalSelectedPrice.toStringAsFixed(2)} C\$',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      appBar: AppBar(
        title: const Text('Package details',
            style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 1,
        leading: const BackButton(color: Colors.black),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      backgroundColor: const Color(0xFFF3F3F8),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildProfileCard(),
            const SizedBox(height: 16),
            ...List.generate(
              widget.servicesData.subServices?.length ?? 0,
              (index) {
                final subService = widget.servicesData.subServices![index];
                return Column(
                  children: [
                    _buildServiceCard(
                      index: index,
                      subService: subService,
                    ),
                    const SizedBox(height: 12),
                  ],
                );
              },
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    final provider = widget.servicesData.provider;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundImage: provider?.profilePicture != null
                    ? NetworkImage(provider!.profilePicture!)
                    : const NetworkImage("https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png")
                        as ImageProvider,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          provider?.fullName ?? "Unknown",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: responsiveFontSize15,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.verified,
                            size: 18, color: Colors.blue),
                      ],
                    ),
                    const SizedBox(height: 4),
                    RatingStars(
                      rating: (provider?.feedbackAvgRating ?? 0).toDouble(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildAboutText(
            "I will be available on site. When I’m not on site you can contact me.",
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: "Languages: ",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
             TextSpan(
  text: provider?.languages
          ?.map((e) =>
              e.isNotEmpty
                  ? e[0].toUpperCase() + e.substring(1)
                  : e)
          .join(' - ') ??
      '',
),

              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: "Response rate: ",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: "100%",
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: "Response time: ",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: "Within an hour",
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChatScreen(provider: provider),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConstants().primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: Text("Contact",
                  style: TextStyle(
                    fontSize: responsiveFontSize15,
                  )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutText(String aboutText) {
    final bool isLong = aboutText.length > _maxAboutLength;
    final String displayText = !_isExpanded && isLong
        ? aboutText.substring(0, _maxAboutLength) + "..."
        : aboutText;

    return RichText(
      text: TextSpan(
        style: const TextStyle(color: Colors.black, fontSize: 14),
        children: [
          const TextSpan(
            text: "About: ",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(
            text: displayText,
          ),
          if (isLong)
            TextSpan(
              text: _isExpanded ? " Show less" : " Read more",
              style: const TextStyle(
                decoration: TextDecoration.underline,
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
            ),
        ],
      ),
    );
  }

  List<SubServices> selectedSubServices = [];

  Widget _buildServiceCard({
    required int index,
    required SubServices subService,
  }) {
    final isSelected = selectedSubServices.contains(subService);
    final isExpanded = _expandedServiceIds.contains(subService.id);

    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            selectedSubServices.remove(subService);
          } else {
            selectedSubServices.add(subService);
          }
        });
        print("Selected services:");
        for (var service in selectedSubServices) {
          print("- ${service.title}");
        }
        selectedCount = selectedSubServices.length;

        // Met à jour le prix total
        totalSelectedPrice = selectedSubServices.fold<double>(
          0.0,
          (sum, service) {
            double price = service.price ?? 0;
            return sum + price;
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.shade200,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  Constants()
                      .getIconForService(subService.category?.name ?? ""),
                  width: 20,
                  height: 20,
                  color: Colors.blue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Constants().getDisplayName(subService.title),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: responsiveFontSize14,
                        ),
                      ),
                      const SizedBox(height: 2),
                    ],
                  ),
                ),
                Icon(
                  isSelected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: isSelected ? Colors.blue : Colors.grey.shade300,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                if (subService.price != null)
                  _infoRow(Icons.attach_money, getPriceText(subService)),
                if (subService.category != null)
                  _infoRow(
                      Icons.category, "Category: ${Constants().getDisplayName(subService.category?.name)}"),
              ],
            ),
            // Collapsible Details Section
            const SizedBox(height: 12),
            InkWell(
              onTap: () {
                setState(() {
                  if (isExpanded) {
                    _expandedServiceIds.remove(subService.id);
                  } else {
                    _expandedServiceIds.add(subService.id ?? 0);
                  }
                });
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isExpanded ? "Hide Details" : "Show Details",
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: responsiveFontSize12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.blue,
                    size: 18,
                  ),
                ],
              ),
            ),
            if (isExpanded) ...[
              const SizedBox(height: 12),
              const Divider(height: 1, color: Colors.grey),
              const SizedBox(height: 12),
              _buildSubServiceDetails(subService),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSubServiceDetails(SubServices service) {
    final category = service.category?.name?.toLowerCase() ?? "";

    /// TRANSPORT SERVICES (Airport / Ride)
    if (category.contains("airport") || category.contains("ride")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.startDate != null && service.startDate!.isNotEmpty)
            _detailRow(Icons.calendar_today, "Date", _formatDate(service.startDate)),
          _detailRow(Icons.access_time, "Time", service.startTime),
          _detailRow(Icons.location_on, "Pickup", service.pickup?.address),
          _detailRow(Icons.flag, "Dropoff", service.dropoff?.address),
          _detailRow(Icons.people, "Passengers", service.passengersCount?.toString()),
          _detailRow(Icons.speed, "Price / km",
              service.pricePerKm != null && service.pricePerKm != "0" ? "${service.pricePerKm} C\$" : null),
         // _detailRow(Icons.attach_money, "Base Price", "${getCalculatedPrice(service)} C\$"),
          
        ],
      );
    }

    /// PAPER / VISA / DOCUMENT SERVICES
    if (category.contains("visa") ||
        category.contains("paper") ||
        category.contains("document")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.startDate != null && service.startDate!.isNotEmpty)
            _detailRow(Icons.calendar_today, "Start Date", _formatDate(service.startDate)),
          if (service.endDate != null && service.endDate!.isNotEmpty)
            _detailRow(Icons.event, "End Date", _formatDate(service.endDate)),
          _detailRow(Icons.location_on, "Location", service.pickup?.address),
          _detailRow(Icons.attach_money, "Price", "${service.price} C\$"),
          if (service.services != null && service.services!.isNotEmpty)
            ...service.services!.entries.map((entry) {
            String formattedKey = entry.key
    .replaceAll('_', ' ')
    .replaceAll(RegExp(r'\bsim\b', caseSensitive: false), 'sin');

if (formattedKey.isNotEmpty) {
  formattedKey =
      formattedKey[0].toUpperCase() + formattedKey.substring(1);
}

              if (formattedKey.isNotEmpty) {
                formattedKey =
                    formattedKey[0].toUpperCase() + formattedKey.substring(1).toLowerCase();
              }
              return _detailRow(
                Icons.check_circle,
                formattedKey,
                "${entry.value.price} C\$",
              );
            }),
          if (service.rideServiceIncluded == true)
            _detailRow(Icons.local_taxi, "Ride Service", "Included"),
          if (service.rideServiceHourlyRate != null)
            _detailRow(Icons.timer, "Hourly Rate", "${service.rideServiceHourlyRate} C\$"),
        ],
      );
    }

    /// ACCOMMODATION SERVICES
   if (category.contains("accommodation") || category.contains("rental")) {

  // 🔎 Debug prints before showing the view
  print("===== SERVICE DATA =====");
  print("Category: $category");
  print("Guests: ${service.guestsCount}");
  print("Price per night: ${service.servicePricePerNight}");
  print("Start date: ${service.startDate}");
  print("End date: ${service.endDate}");
  print("Room pictures count: ${service.roomPictures?.length}");
  print("========================");

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _detailRow(Icons.people, "Guests", service.guestsCount?.toString()),
      _detailRow(
        Icons.nightlight,
        "Price / Night",
        service.servicePricePerNight != null &&
                service.servicePricePerNight != "0"
            ? "${service.servicePricePerNight} C\$"
            : null,
      ),
      if (service.startDate != null && service.startDate!.isNotEmpty)
        _detailRow(Icons.calendar_today, "From",
            _formatDate(service.startDate)),
      if (service.endDate != null && service.endDate!.isNotEmpty)
        _detailRow(Icons.event, "To",
            _formatDate(service.endDate)),
      if (service.roomPictures != null &&
          service.roomPictures!.isNotEmpty)
        _detailRow(Icons.image, "Room Pictures",
            "${service.roomPictures!.length} photos"),
    ],
  );
}
  if (category.contains("other")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _detailRow(Icons.description, "Description", service.description),

        ],
      );
    }

    /// FALLBACK — SHOW EVERYTHING AVAILABLE
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (service.startDate != null && service.startDate!.isNotEmpty)
          _detailRow(Icons.calendar_today, "Date", _formatDate(service.startDate)),
        if (service.endDate != null && service.endDate!.isNotEmpty)
          _detailRow(Icons.event, "End Date", _formatDate(service.endDate)),
        _detailRow(Icons.location_on, "Pickup", service.pickup?.address),
        _detailRow(Icons.flag, "Dropoff", service.dropoff?.address),
        _detailRow(Icons.attach_money, "Price", "${service.price} C\$"),
      ],
    );
  }

  Widget _detailRow(IconData icon, String label, String? value) {
    if (value == null || value.trim().isEmpty || value.toLowerCase() == 'null') {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: "$label: ",
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                  TextSpan(
                    text: value,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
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

  String _formatDate(String? date) {
    if (date == null || date.isEmpty) return 'N/A';
    try {
      final parsedDate = DateTime.parse(date);
      return "${parsedDate.day}-${parsedDate.month}-${parsedDate.year}";
    } catch (e) {
      return date;
    }
  }

  String getPriceText(SubServices subService) {
    final category = subService.category?.name?.toLowerCase() ?? "";
    final price = subService.price ?? 0.0;

    // Case 1: Airport Pickup with price 0.0
    if (category == "airport pickup" && price == 0.0) {
      return "Price per KM : ${subService.pricePerKm} C\$";
    }

    // Case 2: Ride category
    if (category == "ride") {
      return "Price per KM : ${subService.pricePerKm} C\$";
    }

    // Case 3: Default — show the real price
    return "Price: $price C\$";
  }

  Widget _infoRow(IconData icon, String label, {String? trailing}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 4),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: label,
                style: const TextStyle(color: Colors.black87),
              ),
              if (trailing != null)
                TextSpan(
                  text: trailing,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.black),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
