import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/presentation/bookings/booking_flow_helper.dart';
import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';
import 'package:canbridge_clean/src/presentation/bookings/AirpportView.dart';
import 'package:canbridge_clean/src/presentation/bookings/colocation.dart';
import 'package:canbridge_clean/src/presentation/bookings/papaerservice.dart';
import 'package:canbridge_clean/src/presentation/bookings/other_service.dart';
import 'package:canbridge_clean/src/presentation/bookings/booking_tabs.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/location_search_text_field.dart';
import 'package:canbridge_clean/src/presentation/screens/service_detail_flow/crazybookings.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_clean/src/routes/Nvigation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RideScreen extends StatefulWidget {
  final List<SubServices> selectedServices;
  final List<ServiceBooking> servicesdata;
  final int packageId;

  /// NEW — navigation context
  final int currentIndex;
  final bool isFirst;
  final bool isLast;

  /// NEW
  final String pageTitle;

  final bool inTabMode;

  /// Navigation callbacks
  final VoidCallback onNext;
  final VoidCallback? onPrevious;

  const RideScreen({
    super.key,
    required this.selectedServices,
    required this.servicesdata,
    required this.packageId,

    /// REQUIRED NEW PARAMS
    required this.currentIndex,
    required this.isFirst,
    required this.isLast,
    required this.onNext,

    /// OPTIONAL
    this.pageTitle = 'Ride',
    this.inTabMode = false,
    this.onPrevious,
  });

  @override
  State<RideScreen> createState() => _RideScreenState();
}

class _RideScreenState extends State<RideScreen> {
  DateTime? selectedDate;
  TimeOfDay selectedTime = const TimeOfDay(hour: 8, minute: 0);
  String? selectedArrivalAirport;
  String? selectedDestinationCity;
  String? travelProofFile;
  int? numberOfPassengers;
  List<String> selectedImages = [];
  final PageController _pageController = PageController();
  final TextEditingController passengerController = TextEditingController();

  final TextEditingController countryController = TextEditingController();
  final TextEditingController countryController2 = TextEditingController();

  final List<String> services = ['Water bottles', 'Snacks'];
  final List<int> selectedIndexes = [0, 1]; // Preselected

  final TextEditingController extraServiceController = TextEditingController();

  void _pickDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => selectedDate = date);
  }

  Location? pickup;
  Location? dropoff;
  // File/time pickers removed (unused)

  Future<void> _loadDestinationCity() async {
    final prefs = await SharedPreferences.getInstance();

    final savedPickupAddress = prefs.getString('pickup_address') ?? '';
    final savedCityAddress = prefs.getString('city_destination') ?? '';

    final savedPickupLat = prefs.getDouble('pickup_lat');
    final savedPickupLng = prefs.getDouble('pickup_lng');
    final savedCityLat = prefs.getDouble('city_lat');
    final savedCityLng = prefs.getDouble('city_lng');
    int savedPersons = prefs.getInt('persons_count2') ?? 0;
    setState(() {
      /// Restore controllers
      countryController.text = savedPickupAddress;
      countryController2.text = savedCityAddress;
      passengerController.text = savedPersons.toString();
      numberOfPassengers = savedPersons;

      /// Restore pickup Location
      if (savedPickupAddress.isNotEmpty &&
          savedPickupLat != null &&
          savedPickupLng != null) {
        pickup = Location(
          address: savedPickupAddress,
          latitude: savedPickupLat,
          longitude: savedPickupLng,
        );
      }

      /// Restore dropoff Location
      if (savedCityAddress.isNotEmpty &&
          savedCityLat != null &&
          savedCityLng != null) {
        dropoff = Location(
          address: savedCityAddress,
          latitude: savedCityLat,
          longitude: savedCityLng,
        );
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _loadDestinationCity();
  }

  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            "Ride service",
            style: TextStyle(color: Colors.black),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Stack(
                children: [
                  SizedBox(
                    height: 300,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: getServiceByCategoryName("Ride")
                              ?.carPictures
                              ?.length ??
                          0,
                      onPageChanged: (index) {
                        setState(() => _currentPage = index);
                      },
                      itemBuilder: (context, index) {
                        print(getServiceByCategoryName("Ride")!
                                .carPictures![index] +
                            "mmmmmmmmmmmmmmm");
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            getServiceByCategoryName("Ride")!
                                .carPictures![index],
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.broken_image),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                          getServiceByCategoryName("Ride")
                                  ?.carPictures
                                  ?.length ??
                              0, (index) {
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _currentPage == index
                                ? Colors.white
                                : Colors.white54,
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
              _buildLabel("Select a date"),
              _buildField(
                hintText: "Pick date",
                icon: Icons.calendar_today,
                onTap: _pickDate,
                value: selectedDate != null
                    ? DateFormat('yyyy-MM-dd').format(selectedDate!)
                    : null,
              ),

              /// Time Picker
              /* _buildLabel("Time of arrival"),
          _buildField(
            hintText: selectedTime.format(context),
            icon: Icons.access_time,
            onTap: _pickTime,
          ),
*/
              /// Airport of arrival
              _buildLabel("Pick up point"),
              _buildDropdown(
                hint: "Select location",
                value: countryController,
                items: ["Casablanca", "Marrakech", "Rabat"],
                airport: true,
                onChanged: (value) =>
                    setState(() => selectedArrivalAirport = value),
              ),

              /// City of destination
              _buildLabel("City of destination"),
              _buildDropdown(
                hint: "Select location",
                value: countryController2,
                items: ["Agadir", "Tangier", "Fez"],
                onChanged: (value) =>
                    setState(() => selectedDestinationCity = value),
              ),

              /// Number of passengers
              _buildLabel("Number of passengers"),
              TextField(
                controller: passengerController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration("Number of passengers",
                    icon: Icons.people_alt),
                onChanged: (value) {
                  setState(() => numberOfPassengers = int.tryParse(value));
                },
              ),

              /// Travel proof
/*
              /// Add-ons
              _buildLabel("Add-ons"),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Column(
                      children: List.generate(services.length, (index) {
                        final isSelected = selectedIndexes.contains(index);
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                selectedIndexes.remove(index);
                              } else {
                                selectedIndexes.add(index);
                              }
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? ColorConstants()
                                            .primaryColor
                                            .withOpacity(0.2)
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isSelected
                                          ? ColorConstants().primaryColor
                                          : Colors.grey.shade400,
                                    ),
                                  ),
                                  child: isSelected
                                      ? Icon(Icons.check,
                                          size: 16,
                                          color: ColorConstants().primaryColor)
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    services[index],
                                    style: TextStyle(
                                        fontSize: responsiveFontSize13),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: extraServiceController,
                            decoration:
                                _inputDecoration("Add the extra service"),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            final text = extraServiceController.text.trim();
                            if (text.isNotEmpty) {
                              setState(() {
                                services.add(text);
                                selectedIndexes.add(services.length - 1);
                                extraServiceController.clear();
                              });
                            }
                          },
                          child: const CircleAvatar(
                            radius: 18,
                            child: Icon(Icons.add, size: 18),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "The provider must approve the add-on and will set a price for the extra service.",
                style: TextStyle(
                    fontSize: responsiveFontSize11, color: Colors.black),
              ),*/
              const SizedBox(height: 20),
              Builder(
                builder: (_) {
                  return Row(
                    children: [
                      /// ---------------- PREVIOUS ----------------
                      if (!widget.isFirst)
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              debugPrint('⬅️ Previous Ride');

                              /// Remove ONLY Ride entry
                              widget.servicesdata.removeWhere(
                                (e) => e.serviceType.toLowerCase() == 'ride',
                              );

                              widget.onPrevious?.call();
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                              backgroundColor: ColorConstants().secondaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: const Text('Previous service'),
                          ),
                        ),

                      if (!widget.isFirst) const SizedBox(width: 12),

                      /// ---------------- NEXT / FINAL ----------------
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _onConfirmRide,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            backgroundColor: ColorConstants().primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: Text(widget.isLast ? 'Book now' : 'Next'),
                        ),
                      ),
                    ],
                  );
                },
              )
            ])));
  }

  void _onConfirmRide() {
    /// ---------------- VALIDATION ----------------
    final serviceId = getServiceByCategoryName("Ride")?.id;

    if (serviceId == null) {
      toastWidget(message: "Service is missing", isError: true);
      return;
    }

    if (selectedDate == null) {
      toastWidget(message: "Please select a date", isError: true);
      return;
    }

    if (pickup == null) {
      toastWidget(
        message: "Pickup location is required",
        isError: true,
      );
      return;
    }

    if (dropoff == null) {
      toastWidget(
        message: "Drop-off location is required",
        isError: true,
      );
      return;
    }

    if (numberOfPassengers == null || numberOfPassengers! <= 0) {
      toastWidget(
        message: "Number of passengers must be greater than 0",
        isError: true,
      );
      return;
    }

    /// ---------------- REMOVE EXISTING ----------------
    widget.servicesdata.removeWhere(
      (e) => e.serviceType.toLowerCase() == 'ride',
    );

    /// ---------------- SAVE ----------------
    widget.servicesdata.add(
      ServiceBooking(
        serviceId: serviceId,
        serviceType: "Ride",
        date: selectedDate,
        startDate: selectedDate,
        time: selectedTime,
        pickup: pickup,
        dropoff: dropoff,
        numberOfPassengers: numberOfPassengers,
        travelProofFile: travelProofFile,
        images: selectedImages,
        selectedAddOns: selectedIndexes.map((i) => services[i]).toList(),
      ),
    );

    debugPrint('✅ Ride service saved');
    printServiceBookings(widget.servicesdata);

    /// ---------------- NEXT STEP ----------------
    if (!widget.isLast) {
      widget.onNext?.call(); // ✅ TAB MODE ONLY
      return;
    }

    /// ---------------- FINAL BOOKING ----------------
    makePaymentAndBookServices(
      navigate: () {
        navigatorKey.currentState!.pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => BottomNavWrapper(initialIndex: 1),
          ),
          (_) => false,
        );
      },
      orderId: widget.packageId,
      bookings: widget.servicesdata,
      context: context,
    );
  }

  SubServices? getCurrentServiceBeingEdited() {
    print("════════ CURRENT SERVICE DETECTION ════════");

    // 1️⃣ Already filled service IDs
    final filledServiceIds =
        widget.servicesdata.map((e) => e.serviceId).whereType<int>().toSet();

    print("✅ Filled service IDs: $filledServiceIds");

    // 2️⃣ Selected services (order matters!)
    for (final s in widget.selectedServices) {
      print(
        "🔍 Checking selected service "
        "id=${s.id}, category=${s.category?.name}",
      );

      // 3️⃣ First selected service NOT yet filled → current
      if (s.id != null && !filledServiceIds.contains(s.id)) {
        print(
          "🆔 CURRENT SERVICE FOUND → "
          "id=${s.id}, category=${s.category?.name}",
        );
        return s;
      }
    }

    // 4️⃣ All selected services are completed
    print("🎉 All selected services are already filled.");
    return null;
  }

  SubServices? getServiceByCategoryName(String categoryName) {
    print("════════ FIND SERVICE BY CATEGORY ════════");
    print("🔎 Searching for category: '$categoryName'");

    final target = categoryName.trim().toLowerCase();

    for (final s in widget.selectedServices) {
      final cat = s.category?.name?.trim().toLowerCase();

      print(
        "➡️ Checking service "
        "id=${s.id}, category=$cat",
      );

      if (cat == target) {
        print(
          "✅ MATCH FOUND → "
          "id=${s.id}, category=${s.category?.name}",
        );
        return s;
      }
    }

    print("❌ No service found for category '$categoryName'");
    return null;
  }

  Widget _buildLabel(String text) {
    return Container(
      alignment: Alignment.centerLeft,
      margin: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(text,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: responsiveFontSize15,
          )),
    );
  }

  String? getNextServiceType() {
    final List<String> servicePriority = [
      'Accommodation Assistance',
      'Rental Services',
      'Paper Service',
    ];

    print("🔍 Service Priority: $servicePriority");

    final filledTypes = widget.servicesdata.map((e) => e.serviceType).toSet();
    print("✅ Filled Types from servicesdata: $filledTypes");

    // Convert selected services' category names to strings for comparison
    final selectedCategoryNames = widget.selectedServices
        .map((s) => s.category?.name)
        .where((n) => n != null)
        .map((n) => n!.trim())
        .toList();
    print("📌 Selected Service Category Names: $selectedCategoryNames");

    // Treat the current service as "done" for the purpose of finding the next one
    final simulatedFilledTypes = {...filledTypes, "Ride"};

    // If all selected services are already done, stop
    if (simulatedFilledTypes.containsAll(selectedCategoryNames)) {
      print(
          "✅ All selected services are already filled (last service reached).");
      return null;
    }

    // Check priority list and return the first selected-but-not-filled type
    for (final type in servicePriority) {
      print("\n➡️ Checking priority type: $type");
      final isSelected = selectedCategoryNames.contains(type);
      final isFilled = simulatedFilledTypes.contains(type);
      print("   - In selectedServices? $isSelected");
      print("   - Already filled? $isFilled");

      if (isSelected && !isFilled) {
        print("🎯 Next service type found: $type");
        return type;
      }
    }

    // Fallback: if no priority match found, return first selected category that's not filled
    for (final name in selectedCategoryNames) {
      if (!simulatedFilledTypes.contains(name)) return name;
    }

    print("❌ No next service type found — all filled or not in priority list");
    return null;
  }

  Widget _buildField({
    String? value,
    required String hintText,
    required IconData icon,
    VoidCallback? onTap,
    bool readOnly = true,
  }) {
    return TextField(
      readOnly: readOnly,
      onTap: onTap,
      controller: value != null ? TextEditingController(text: value) : null,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon:
            Icon(icon, size: 18, color: ColorConstants().grey), // icon color
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: ColorConstants().grey), // border color
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: ColorConstants().grey),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String hint,
    required List<String> items,
    TextEditingController? value,
    required Function(String?) onChanged,
    bool? airport,
  }) {
    return LocationSearchTextFieldWidget(
      disablePadding: true,
      controller: value ?? TextEditingController(),
      onLocationSelected: (location) {
        setState(() {
          if (airport ?? false) {
            pickup = location;
          } else {
            dropoff = location;
          }
        });
      },
    );
  }

  InputDecoration _inputDecoration(String hintText, {IconData? icon}) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon:
          icon != null ? Icon(icon, size: 18, color: Colors.grey[400]) : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[400]!),
      ),
    );
  }
}
