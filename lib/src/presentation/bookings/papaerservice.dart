import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';
import 'package:canbridge_clean/src/presentation/bookings/AirpportView.dart';
import 'package:canbridge_clean/src/presentation/bookings/colocation.dart';
import 'package:canbridge_clean/src/presentation/bookings/other_service.dart';
import 'package:canbridge_clean/src/presentation/bookings/booking_tabs.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/location_search_text_field.dart';
import 'package:canbridge_clean/src/presentation/screens/service_detail_flow/crazybookings.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_clean/src/routes/Nvigation.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/presentation/bookings/booking_flow_helper.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter/services.dart';

class PaperServiceScreen extends StatefulWidget {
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

  const PaperServiceScreen({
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
    this.pageTitle = 'Paper Service',
    this.inTabMode = false,
    this.onPrevious,
  });

  @override
  State<PaperServiceScreen> createState() => _PaperServiceScreenState();
}

class _PaperServiceScreenState extends State<PaperServiceScreen> {
  DateTime? selectedDate;
  String? selectedCity;
  bool includeRideService = true;

  final TextEditingController addonController = TextEditingController();
  final TextEditingController city = TextEditingController();
  final TextEditingController extraServiceController = TextEditingController();
  final List<String> servicesaddobs = [];

  // Instead of hardcoded list, we will generate from SubServices
  List<Map<String, dynamic>> services = [];

  bool rideServiceIncluded = true;
  Location? pickup;
  Location? dropoff;
  List<String> cities = ['Toronto', 'Montreal', 'Vancouver', 'Ottawa'];
  final List<int> selectedIndexes = [];
  @override
  void initState() {
    super.initState();

    // Find the SubServices item with type "service" and category name "Paper Service"
    SubServices? paperService;
    for (var service in widget.selectedServices) {
      if (service.type == "service" &&
          service.category?.name?.toLowerCase() == "paper service") {
        paperService = service;
        break; // stop at first match
      }
    }

    if (paperService != null) {
      // Build `services` list from paperService.services map
      if (paperService.services != null) {
        paperService.services!.forEach((key, item) {
          if (item.selected == "1") {
            // only include selected items
            services.add({
              "name": key, // raw key, can map to user-friendly name later
              "price": item.price ?? "0",
              "selected": true,
            });
          }
        });
      }

      // Ride service data
      rideServiceIncluded = paperService.rideServiceIncluded ?? false;
    } else {
      print("⚠️ No Paper Service found in selectedServices");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title:
            const Text('Paper service', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 1,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDatePicker(),
            const SizedBox(height: 16),
            _buildLabel("City of residence"),
            const SizedBox(height: 0),
            _buildDropdown(),
            const SizedBox(height: 24),
            _buildSubServices(),
            const SizedBox(height: 24),
            _buildRideIncludedInfo(),
            /* const SizedBox(height: 16),
            _buildAddOns(),*/
            const SizedBox(height: 40),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePicker() {
    return TextField(
      readOnly: true,
      decoration: InputDecoration(
        labelText: "Start date",
        prefixIcon: const Icon(Icons.calendar_today),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2023),
          lastDate: DateTime(2030),
        );
        if (picked != null) {
          setState(() => selectedDate = picked);
        }
      },
      controller: TextEditingController(
        text: selectedDate == null
            ? ""
            : "${selectedDate!.toLocal()}".split(' ')[0],
      ),
    );
  }

  Widget _buildDropdown() {
    return LocationSearchTextFieldWidget(
      disablePadding: true,
      controller: city,
      onLocationSelected: (location) {
        setState(() {
          dropoff = location;
        });
      },
    );
  }

  Widget _buildSubServices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Chose services",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: responsiveFontSize15,
            )),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: List.generate(services.length, (index) {
                final service = services[index];
                final isSelected = service['selected'] == true;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      services[index]['selected'] = !isSelected;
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
                                ? ColorConstants().primaryColor.withOpacity(0.2)
                                : Colors.transparent,
                            border: Border.all(
                              color: isSelected
                                  ? ColorConstants().primaryColor
                                  : Colors.grey,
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
                            formatServiceName(
                                service['name']?.toString() ?? ''),
                            style: TextStyle(fontSize: responsiveFontSize13),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "${service['price']} C\$",
                            style: TextStyle(
                              color: isSelected
                                  ? ColorConstants().primaryColor
                                  : Colors.black,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }String formatServiceName(String raw) {
  const acronyms = {"id", "api", "vip"}; // removed sim from here

  return raw.split('_').map((word) {
    final lower = word.toLowerCase();

    // Replace sim -> sin
    if (lower == "sim") {
      return "SIN";
    }

    // Keep other acronyms uppercase
    if (acronyms.contains(lower)) {
      return lower.toUpperCase();
    }

    // Normal capitalization
    return lower.isNotEmpty
        ? lower[0].toUpperCase() + lower.substring(1)
        : '';
  }).join(' ');
}
Widget _buildRideIncludedInfo() {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.green.withOpacity(0.08),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: Colors.green.withOpacity(0.3),
      ),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.check_circle,
          color: Colors.green,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            "Transportation is included in this service at no additional cost. "
            "You will not be charged separately for the ride.",
            style: TextStyle(
              fontSize: responsiveFontSize12,
              height: 1.4,
              fontWeight: FontWeight.w500,
              color: Colors.grey[800],
            ),
          ),
        ),
      ],
    ),
  );
}

  Widget _buildAddOns() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Add-ons", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Column(
                children: List.generate(servicesaddobs.length, (index) {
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
                              servicesaddobs[index],
                              style: TextStyle(fontSize: responsiveFontSize13),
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
                      decoration: _inputDecoration("Add the extra service"),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      final text = extraServiceController.text.trim();
                      if (text.isNotEmpty) {
                        setState(() {
                          servicesaddobs.add(text);
                          selectedIndexes.add(servicesaddobs.length - 1);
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
        const SizedBox(height: 8),
        Text(
          "The provider must approve the add-on and will set a price for the extra service.",
          style: TextStyle(
              color: Colors.grey[700], fontSize: responsiveFontSize11),
        ),
      ],
    );
  }

  List<String> getSelectedPaperServices() {
    return services
        .where((s) => s['selected'] == true) // only selected
        .map((s) => s['name'] as String)
        .toList();
  }

  Widget _buildSaveButton() {
    return Builder(
      builder: (context) {
        return Row(
          children: [
            /// ---------------- PREVIOUS ----------------
            if (!widget.isFirst)
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    debugPrint('⬅️ [Previous] pressed');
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
                onPressed: () {
                  /// ---------------- VALIDATION ----------------

                  final serviceId =
                      getServiceByCategoryName("Paper Service")?.id;

                  if (serviceId == null) {
                    toastWidget(message: "Service is missing", isError: true);
                    return;
                  }

                  if (selectedDate == null) {
                    toastWidget(message: "Please select a date", isError: true);
                    return;
                  }

                  if (dropoff == null) {
                    toastWidget(
                      message: "Please select your city of residence",
                      isError: true,
                    );
                    return;
                  }

                  final paperServices = getSelectedPaperServices();
                  if (paperServices.isEmpty) {
                    toastWidget(
                      message: "Please select at least one paper service",
                      isError: true,
                    );
                    return;
                  }

                  /// ---------------- PREVENT DUPLICATES ----------------
                  widget.servicesdata.removeWhere(
                    (e) => e.serviceType.toLowerCase() == 'paper service',
                  );

                  /// ---------------- SAVE DATA ----------------
                  widget.servicesdata.add(
                    ServiceBooking(
                      serviceId: serviceId,
                      serviceType: "Paper Service",
                      date: selectedDate,
                      checkInDate: selectedDate,
                      pickup: dropoff,
                      selectedAddOns: services
                          .where((s) => s['selected'] == true)
                          .map((s) => s['name'].toString())
                          .toList(),
                      selectedPaperServices: paperServices,
                      notes: extraServiceController.text.trim(),
                      numberOfPassengers: rideServiceIncluded ? 1 : 0,
                      images: const [],
                    ),
                  );

                  debugPrint('✅ Paper Service saved');
                  printServiceBookings(widget.servicesdata);

                  /// ---------------- NEXT STEP ----------------
                  if (!widget.isLast) {
                    widget.onNext?.call(); // ✅ tab mode only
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
                },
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
    );
  }

  String? getNextServiceType() {
    final List<String> servicePriority = [
      'Accommodation Assistance',
      'Rental Services',
      'Paper Service',
    ];

    final filledTypes = widget.servicesdata.map((e) => e.serviceType).toSet();

    final filledLower = filledTypes.map((f) => f.toLowerCase().trim()).toSet();

    final selectedCategoryNames = widget.selectedServices
        .map((s) => s.category?.name)
        .where((n) => n != null)
        .map((n) => n!.trim())
        .toList();

    final selectedLower =
        selectedCategoryNames.map((s) => s.toLowerCase()).toList();

    final simulatedFilledLower = {...filledLower, 'paper service'};

    print('getNextServiceType paper: selectedLower=$selectedLower');
    print('getNextServiceType paper: filledLower=$filledLower');
    print(
        'getNextServiceType paper: simulatedFilledLower=$simulatedFilledLower');

    if (simulatedFilledLower.containsAll(selectedLower)) return null;

    for (final type in servicePriority) {
      final typeLower = type.toLowerCase();
      final isSelected = selectedLower.contains(typeLower);
      final isFilled = simulatedFilledLower.contains(typeLower);
      if (isSelected && !isFilled) return type;
    }

    for (final name in selectedCategoryNames) {
      if (!simulatedFilledLower.contains(name.toLowerCase())) return name;
    }

    return null;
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

  SubServices? getCurrentServiceBeingEdited() {
    // 1. Already filled service types (String)
    final filledTypes = widget.servicesdata.map((e) => e.serviceType).toSet();

    // 2. Selected services
    final selectedServices = widget.selectedServices;

    // 3. Treat current service as filled
    // Mark this screen as 'Paper Service' so the booking flow advances
    final simulatedFilledTypes = {...filledTypes, 'Paper Service'};

    // 4. Find first selected service NOT yet filled
    try {
      final currentService = selectedServices.firstWhere(
        (s) {
          final categoryName = s.category?.name;
          return categoryName != null &&
              !simulatedFilledTypes.contains(categoryName);
        },
      );

      print(
          "🆔 Current service being edited: ${currentService.id} (${currentService.category?.name})");
      return currentService;
    } catch (_) {
      // All selected services are already filled
      print("✅ All selected services are already filled.");
      return null;
    }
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
}
