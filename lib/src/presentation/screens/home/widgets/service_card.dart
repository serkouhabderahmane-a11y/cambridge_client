import 'package:canbridge_clean/src/core/stars.dart';
import 'package:canbridge_clean/src/data/models/all_services_response_model.dart';
import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';
import 'package:canbridge_clean/src/presentation/bookings/bookoverview.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../../routes/custom_page_route.dart';
import '../../../widgets/text_button.dart';
import '../../service_detail_flow/service_detail_flow.dart';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
Future<Map<String, double>> calculateDistanceAndPrice({
  required double pickupLat,
  required double pickupLng,
  required double userLat,
  required double userLng,
  required double pricePerKm,
}) async {
  double toRad(double degree) => degree * pi / 180;

  const earthRadius = 6371;

  final dLat = toRad(userLat - pickupLat);
  final dLng = toRad(userLng - pickupLng);

  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(toRad(pickupLat)) *
          cos(toRad(userLat)) *
          sin(dLng / 2) *
          sin(dLng / 2);

  final c = 2 * atan2(sqrt(a), sqrt(1 - a));

  final distance = earthRadius * c;

  final totalPrice = distance * pricePerKm;

  return {
    "distance": double.parse(distance.toStringAsFixed(2)),
    "totalPrice": double.parse(totalPrice.toStringAsFixed(2)),
  };
}

class ServiceCardWidget extends StatefulWidget {
  final ServicesData servicesData;
  final int packageId;
  const ServiceCardWidget({
    super.key,
    required this.packageId,
    required this.servicesData,
  });

  @override
  State<ServiceCardWidget> createState() => _ServiceCardWidgetState();
}

class _ServiceCardWidgetState extends State<ServiceCardWidget> {
   double? distance;
  double? totalPrice;
double? destLat;
double? destlong;
  @override
  void initState() {
    super.initState();
    calculateAirportDistance();
  }

  /// MAIN FUNCTION
Future<void> calculateAirportDistance() async {
  print("🚀 calculateAirportDistance() STARTED");

  final prefs = await SharedPreferences.getInstance();
  print("📦 SharedPreferences loaded");

  /// USER LOCATION (SAVED EARLIER)
  final userLat = prefs.getDouble("pickup_lat");
  final userLng = prefs.getDouble("pickup_lng");

  print("📍 Loaded user location from prefs:");
  print("   pickup_lat: $userLat");
  print("   pickup_lng: $userLng");

  if (userLat == null || userLng == null) {
    print("❌ User location missing. Aborting distance calculation.");
    return;
  }

  /// PROVIDER LOCATION (from parent ServicesData)
  final providerLat = widget.servicesData.provider?.latitude;
  final providerLng = widget.servicesData.provider?.longitude;

  print("🏠 Provider coordinates from ServicesData:");
  print("   latitude: $providerLat");
  print("   longitude: $providerLng");

  double? pickupLat;
  double? pickupLng;

  if (providerLat != null && providerLng != null) {
    pickupLat = providerLat;
    pickupLng = providerLng;
    await prefs.setDouble("provider_lat", providerLat);
    await prefs.setDouble("provider_lng", providerLng);
    print("💾 Provider coordinates saved to SharedPreferences");
  } else {
    print("❌ Provider coordinates not available in ServicesData");
    
    SubServices? airportService;

    print("🔎 Searching for airport/ride service...");
    final services = widget.servicesData.subServices ?? [];
    print("📋 Total services found: ${services.length}");

    for (final s in services) {
      final cat = s.category?.name?.toLowerCase() ?? "";

      print("➡️ Checking service:");
      print("   Category name: ${s.category?.name}");
      print("   Lowercase: $cat");

      if (cat.contains("airport") || cat.contains("ride")) {
        print("✅ Matching service found!");
        airportService = s;
        break;
      }
    }

    if (airportService == null) {
      print("❌ No airport service found in subServices list");
      return;
    }

    print("🎯 Selected airport service:");
    print("   Category: ${airportService.category?.name}");
    print("   Price per KM (raw): ${airportService.pricePerKm}");

    pickupLat = airportService.pickup?.latitude;
    pickupLng = airportService.pickup?.longitude;

    print("🛫 Airport pickup coordinates:");
    print("   latitude: $pickupLat");
    print("   longitude: $pickupLng");

    if (pickupLat == null || pickupLng == null) {
      print("❌ Airport pickup location missing");
      return;
    }

    await prefs.setDouble("airport_pickup_lat", pickupLat);
    await prefs.setDouble("airport_pickup_lng", pickupLng);
    print("💾 Airport pickup saved to SharedPreferences");
  }

  /// FIND AIRPORT SERVICE FOR PRICE
  SubServices? airportService;
  final services = widget.servicesData.subServices ?? [];
  for (final s in services) {
    final cat = s.category?.name?.toLowerCase() ?? "";
    if (cat.contains("airport") || cat.contains("ride")) {
      airportService = s;
      break;
    }
  }

  if (airportService == null) {
    print("❌ No airport service found for price calculation");
    return;
  }

  print("🎯 Selected airport service for price:");
  print("   Category: ${airportService.category?.name}");
  print("   Price per KM (raw): ${airportService.pricePerKm}");

  /// PARSE PRICE
  final pricePerKm = widget.servicesData.parseDouble(
    airportService.pricePerKm,
  );

  print("💰 Parsed price per KM: $pricePerKm");

  /// CALCULATE DISTANCE
  print("📏 Calling calculateDistanceAndPrice()");
  print("   pickupLat: $pickupLat");
  print("   pickupLng: $pickupLng");
  print("   userLat: $userLat");
  print("   userLng: $userLng");

  final result = await calculateDistanceAndPrice(
    pickupLat: pickupLat!,
    pickupLng: pickupLng!,
    userLat: userLat,
    userLng: userLng,
    pricePerKm: pricePerKm ?? 0.0,
  );

  print("📊 Result returned from calculateDistanceAndPrice:");
  print("   distance: ${result["distance"]}");
  print("   totalPrice: ${result["totalPrice"]}");

  setState(() {
    distance = result["distance"];
    totalPrice = result["totalPrice"];
  });

  print("✅ State updated");
  print("🏁 FINAL OUTPUT:");
  print("   Distance: $distance km");
  print("   Price: $totalPrice");
}

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProfileServicesScreen(
              packageId: widget.packageId,
              servicesData: widget.servicesData,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// PROFILE ROW
            Row(
              children: [

                /// PROFILE IMAGE
                ClipOval(
                  child: widget.servicesData.provider?.profilePicture == null
                      ? Image.asset(
                          'assets/images/profile.jpg',
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        )
                      : Image.network(
                          widget.servicesData.provider!.profilePicture!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                ),

                const SizedBox(width: 12),

                /// NAME + RATING
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.servicesData.provider?.fullName ?? "No Name",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: responsiveFontSize15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      RatingStars(
                        rating: (widget.servicesData.provider
                                    ?.feedbackAvgRating ??
                                0)
                            .toDouble(),
                      ),
                    ],
                  ),
                ),

                /// DISTANCE + PRICE
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (distance == null)
                      const SizedBox(
                          width: 20,
                          height: 20,
                          )
                    else
                      Text(
                        "$distance km",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),

                    const SizedBox(height: 4),

                    if (totalPrice != null)
                      Text(
                        "\$${totalPrice!.toStringAsFixed(0)}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// SERVICES GRID
            GridView.count(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              crossAxisCount: 2,
              childAspectRatio: 4.5,
              mainAxisSpacing: 12,
              crossAxisSpacing: 8,
              children: List.generate(
                widget.servicesData.subServices?.length ?? 0,
                (index) {
                  final service = widget.servicesData.subServices![index];
                  final label = service.title;

                  final iconAsset =
                      Constants().getIconForService(label ?? "");

                  return _ServiceIconText(
                    iconAsset: iconAsset,
                    label: Constants().getDisplayName(label),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            Divider(color: Colors.grey.shade300),

            const SizedBox(height: 10),

            /// BOOKING BUTTON / PRICE AREA
            LanguageBookingCard(
              packageId: widget.packageId,
              servicesData: widget.servicesData,
              destLat: 0,
              destLng: 0,
            ),
          ],
        ),
      ),
    );
  }

}

class _ServiceIconText extends StatelessWidget {
  final String iconAsset;
  final String label;

  const _ServiceIconText({
    required this.iconAsset,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(
          iconAsset,
          width: 20,
          height: 20,
          color: Colors.blue, // optional, you can remove if icon is colored
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: responsiveFontSize13,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class LanguageBookingCard extends StatelessWidget {
  final ServicesData servicesData;
  final int packageId;
  final double? destLat;
  final double? destLng;
  const LanguageBookingCard({
    super.key,
    required this.packageId,
    required this.servicesData,
    this.destLat,
    this.destLng,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/Group 2336.png',
                width: 20,
                height: 20,
                fit: BoxFit.cover,
              ),
              const SizedBox(width: 8),
              Text(
                "Supported Languages",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: responsiveFontSize15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 20,
            children: servicesData.provider?.languages
                    ?.map((lang) => LanguageDot(label: lang.capitalize()))
                    .toList() ??
                [],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Price starting from :",
                    style: TextStyle(
                        fontSize: responsiveFontSize13,
                        color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${servicesData.getPriceText(destLat: destLat, destLng: destLng)}",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      // decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProfileServicesScreen(
                          packageId: packageId,
                          servicesData: servicesData,
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    "Book Now",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class LanguageDot extends StatelessWidget {
  final String label;
  const LanguageDot({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircleAvatar(
          radius: 5,
          backgroundColor: Colors.grey,
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}

extension StringCasingExtension on String {
  String capitalize() {
    if (isEmpty) return '';
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
