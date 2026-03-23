import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/core/Picturesmanager.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';
import 'package:canbridge_clean/src/presentation/bookings/colocation.dart';
import 'package:canbridge_clean/src/presentation/bookings/papaerservice.dart';
import 'package:canbridge_clean/src/presentation/bookings/rideView.dart';
import 'package:canbridge_clean/src/presentation/bookings/other_service.dart';
import 'package:canbridge_clean/src/presentation/bookings/booking_tabs.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/location_search_text_field.dart';
import 'package:canbridge_clean/src/presentation/screens/service_detail_flow/crazybookings.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_clean/src/presentation/bookings/booking_flow_helper.dart';
import 'package:canbridge_clean/src/routes/Nvigation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/generic_response/timepiks.dart';

class AirportPickupScreen extends StatefulWidget {
  final List<SubServices> selectedServices;
  final List<ServiceBooking> servicesdata;
  final int packageId;

  /// NEW (navigation context)
  final int currentIndex;
  final bool isFirst;
  final bool isLast;

  /// NEW
  final String pageTitle;

  final bool inTabMode;

  /// Navigation callbacks
  final VoidCallback onNext;
  final VoidCallback? onPrevious;

  const AirportPickupScreen({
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
    this.pageTitle = 'Airport Pickup',
    this.inTabMode = false,
    this.onPrevious,
  });

  @override
  State<AirportPickupScreen> createState() => _AirportPickupScreenState();
}

class _AirportPickupScreenState extends State<AirportPickupScreen> {
  DateTime? checkInDate;
  TimeOfDay selectedTime = const TimeOfDay(hour: 12, minute: 0);

  // ---------------- HELPERS ----------------

  bool get isFirstStep => widget.servicesdata.isEmpty;

  bool get isLastStep =>
      widget.servicesdata.length == widget.selectedServices.length - 1;

  // ---------------- UI ----------------
  DateTime? selectedDate;
  String? selectedArrivalAirport;
  String? selectedDestinationCity;
  String? travelProofFile;
  int? numberOfPassengers;
  List<String> selectedImages = [];
  final TextEditingController countryController = TextEditingController();
  final TextEditingController countryController2 = TextEditingController();
  Location? pickup;
  Location? dropoff;
  final List<String> services = ['Water bottles', 'Snacks'];
  final List<int> selectedIndexes = [0, 1]; // Preselected

  final TextEditingController extraServiceController = TextEditingController();
  final TextEditingController passengerController = TextEditingController();

  // Image carousel
  final PageController _pageController = PageController();
  int _currentPage = 0;

  void _pickDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => selectedDate = date);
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

  List<FocusNode> focusNodes = [];
  @override
  void initState() {
    super.initState();
    focusNodes = List.generate(services.length + 2, (_) => FocusNode());
    _loadDestinationCity();
  }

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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Airport pick up",
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // Image carousel - only show if car pictures exist
          _buildImageCarousel(),
          const SizedBox(height: 16),
          /// Date Picker
          _buildLabel("Select a date"),
          _buildField(
            node: 0,
            hintText: "Pick date",
            icon: Icons.calendar_today,
            onTap: _pickDate,
            value: selectedDate != null
                ? DateFormat('yyyy-MM-dd').format(selectedDate!)
                : null,
          ),

          /// Time Picker
          _buildLabel("Time of arrival"),
          _buildField(
            node: 1,
            hintText: selectedTime.format(context),
            icon: Icons.access_time,
            onTap: () async {
              final TimeOfDay? t = await TimePickerBottomSheet.pick(
                context,
                initialTime: selectedTime,
                confirmColor: ColorConstants().primaryColor,
              );

              if (t != null) {
                setState(() => selectedTime = t);
              }
            },
          ),

          /// Airport of arrival
          _buildLabel("Airport of arrival"),
          _buildDropdown(
              hint: "Select location",
              value: countryController,
              airport: true,
              onChanged: (value) => print(value)),

          /// City of destination
          _buildLabel("City of destination"),
          _buildDropdown(
              hint: "Select location",
              value: countryController2,
              onChanged: (value) => print(value)),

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
          _buildLabel("Travel proof"),
          UploadFieldWidget(
            withMargin: false,
            hintText: "Add pictures",
            selectedImages: selectedImages,
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      MediaManagerPage(initialMedia: selectedImages),
                ),
              );

              if (result != null && result is List<String>) {
                setState(() {
                  selectedImages = result;
                });
              }
            },
          ),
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
                                style:
                                    TextStyle(fontSize: responsiveFontSize13),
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
          ),*/
          const SizedBox(height: 12),
          Text(
            "The provider must approve the add-on and will set a price for the extra service.",
            style:
                TextStyle(fontSize: responsiveFontSize11, color: Colors.black),
          ),
          const SizedBox(height: 20),
          // Determine current index and next/previous availability
          Builder(builder: (context) {
            return Row(
              children: [
                /// PREVIOUS (only if NOT first)
                if (!widget.isFirst)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        debugPrint('➡️ [Confirm] pressed');

                        debugPrint(
                            '📦 servicesdata AFTER add: ${widget.servicesdata.length}');

                        // ---------------- NAV ----------------
                        widget.onNext.call();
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
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // ---------------- VALIDATION ----------------

                      final service = _currentService();

                      if (service?.id == null) {
                        toastWidget(
                            message: "Service is missing", isError: true);
                        return;
                      }

                      if (selectedDate == null) {
                        toastWidget(
                            message: "Please select a date", isError: true);
                        return;
                      }

                      if (pickup == null) {
                        toastWidget(
                            message: "Pickup location is required",
                            isError: true);
                        return;
                      }

                      if (dropoff == null) {
                        toastWidget(
                            message: "Drop-off location is required",
                            isError: true);
                        return;
                      }

                      if (numberOfPassengers == null ||
                          numberOfPassengers! <= 0) {
                        toastWidget(
                          message:
                              "Number of passengers must be greater than 0",
                          isError: true,
                        );
                        return;
                      }

                      if (selectedImages.isEmpty) {
                        toastWidget(
                          message: "Please add at least one image",
                          isError: true,
                        );
                        return;
                      }

// ---------------- PREVENT DUPLICATE ADD ----------------

                      final alreadyAdded = widget.servicesdata.any(
                        (b) => b.serviceId == service!.id,
                      );

                      if (!alreadyAdded) {
                        widget.servicesdata.add(
                          ServiceBooking(
                            serviceId: service!.id ?? 0,
                            serviceType:
                                Constants().getDisplayName(service.title) ?? service.category?.name ?? '',
                            date: selectedDate,
                            time: selectedTime,
                            pickup: pickup,
                            dropoff: dropoff,
                            numberOfPassengers: numberOfPassengers,
                            travelProofFile: travelProofFile,
                            images: selectedImages,
                            selectedAddOns: selectedIndexes
                                .map((i) => services[i])
                                .toList(),
                          ),
                        );
                      }

// ---------------- NEXT STEP ----------------

                      if (!widget.isLast) {
                        // ✅ TAB MODE ONLY — NO Navigator.push
                        widget.onNext?.call();
                        return;
                      }

// ---------------- FINAL BOOKING ----------------

                      debugPrint('📦 FINAL BOOKINGS:');
                      printServiceBookings(widget.servicesdata);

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
          }),
        ]),
      ),
    );
  }

  SubServices? _currentService() {
    return widget.selectedServices.firstWhere(
      (s) {
        final name = (s.title ?? s.category?.name ?? '').toLowerCase();
        return name.contains('airport');
      },
    );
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

  Widget _buildImageCarousel() {
    final pictures = getServiceByCategoryName("Airport Pickup")?.carPictures;
    if (pictures == null || pictures.isEmpty) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: [
        SizedBox(
          height: 300,
          child: PageView.builder(
            controller: _pageController,
            itemCount: pictures.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  pictures[index],
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) => Container(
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
            children: List.generate(pictures.length, (index) {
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
    );
  }

  String? getNextServiceType() {
    final List<String> servicePriority = [
      'Ride',
      'Accommodation Assistance',
      'Rental Services',
      'Paper Service',
    ];

    final filledTypes = widget.servicesdata.map((e) => e.serviceType).toSet();
    print("✅ Filled Types from servicesdata: $filledTypes");

    final selectedCategoryNames = widget.selectedServices
        .map((s) => s.category?.name)
        .whereType<String>()
        .toSet();

    print("📌 Selected Service Categories: $selectedCategoryNames");

    // Treat current service as done
    // Use canonical serviceType 'Ride'
    final simulatedFilledTypes = {...filledTypes, 'Ride'};

    // Stop if all selected services are filled
    if (simulatedFilledTypes.containsAll(selectedCategoryNames)) {
      print("✅ All selected services are already filled.");
      return null;
    }

    for (final type in servicePriority) {
      print("\n➡️ Checking priority type: $type");
      print(
          "   - In selectedServices? ${selectedCategoryNames.contains(type)}");
      print("   - Already filled? ${simulatedFilledTypes.contains(type)}");

      if (selectedCategoryNames.contains(type) &&
          !simulatedFilledTypes.contains(type)) {
        print("🎯 Next service type found: $type");
        return type;
      }
    }

    print("❌ No next service type found — all filled or not in priority list");
    return null;
  }

  Widget _buildField({
    required int node,
    String? value,
    required String hintText,
    required IconData icon,
    VoidCallback? onTap,
    bool readOnly = true,
  }) {
    return TextField(
      readOnly: readOnly,
      focusNode: focusNodes[node],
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

  Widget _buildDropdown(
      {required String hint,
      TextEditingController? value,
      required Function(Location?) onChanged,
      bool? airport}) {
    return LocationSearchTextFieldWidget(
      disablePadding: true,
      onlyAirports: airport,
      focusNode: focusNodes[(airport ?? false) ? 2 : 3],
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

class ServiceBooking {
  final int serviceId;
  final String serviceType;
  final DateTime? date;
  final TimeOfDay? time;
  final DateTime? startDate;

  // Airport / ride
  final Location? pickup;
  final Location? dropoff;

  final int? numberOfPassengers;
  final String? travelProofFile;
  final List<String>? images;
  final List<String>? selectedAddOns;

  // Co-location / other service fields
  final DateTime? checkInDate;
  final DateTime? checkOutDate;
  final String? arrivalTime; // stored as HH:mm
  final int? numberOfGuests;
  final String? notes;

  // New field for selected Paper Service sub-services
  final List<String>? selectedPaperServices;

  ServiceBooking({
    required this.serviceId,
    required this.serviceType,
    this.date,
    this.time,
    this.startDate,
    this.pickup,
    this.dropoff,
    this.numberOfPassengers,
    this.travelProofFile,
    this.images,
    this.selectedAddOns,
    this.checkInDate,
    this.checkOutDate,
    this.arrivalTime,
    this.numberOfGuests,
    this.notes,
    this.selectedPaperServices,
  });

  Map<String, dynamic> toJson() {
    return {
      "service_id": serviceId,
      "service_type": serviceType,
      "date": date?.toIso8601String(),
      "start_date": startDate?.toIso8601String(),
      "time": time != null
          ? "${time!.hour.toString().padLeft(2, '0')}:${time!.minute.toString().padLeft(2, '0')}"
          : null,
      "pickup": pickup?.toJson(),
      "dropoff": dropoff?.toJson(),
      "number_of_passengers": numberOfPassengers,
      "travel_proof": travelProofFile,
      "images": images,
      "selected_addons": selectedAddOns,
      "check_in_date": checkInDate?.toIso8601String(),
      "check_out_date": checkOutDate?.toIso8601String(),
      "arrival_time": arrivalTime,
      "number_of_guests": numberOfGuests,
      "notes": notes,
      "selected_paper_services": selectedPaperServices,
    };
  }
}

class Location {
  String? address;
  double? latitude;
  double? longitude;

  Location({this.address, this.latitude, this.longitude});

  Map<String, dynamic> toJson() {
    return {
      "address": address,
      "latitude": latitude,
      "longitude": longitude,
    };
  }
}

void printServiceBookings(List<ServiceBooking> bookings) {
  if (bookings.isEmpty) {
    print("📭 No service bookings found.");
    return;
  }

  for (int i = 0; i < bookings.length; i++) {
    final booking = bookings[i];
    print("\n==============================");
    print("📌 Service Booking #${i + 1}");
    print("==============================");
    print("Service ID: ${booking.serviceId}");
    print("Service Type: ${booking.serviceType}");
    print("Date: ${booking.date?.toIso8601String() ?? 'N/A'}");
    print("Start Date: ${booking.startDate?.toIso8601String() ?? 'N/A'}");
    print(
        "Time: ${booking.time != null ? '${booking.time!.hour.toString().padLeft(2, '0')}:${booking.time!.minute.toString().padLeft(2, '0')}' : 'N/A'}");

    // Pickup info
    if (booking.pickup != null) {
      print("Pickup Address: ${booking.pickup!.address}");
      print("Pickup Latitude: ${booking.pickup!.latitude}");
      print("Pickup Longitude: ${booking.pickup!.longitude}");
    } else {
      print("Pickup: N/A");
    }

    // Dropoff info
    if (booking.dropoff != null) {
      print("Dropoff Address: ${booking.dropoff!.address}");
      print("Dropoff Latitude: ${booking.dropoff!.latitude}");
      print("Dropoff Longitude: ${booking.dropoff!.longitude}");
    } else {
      print("Dropoff: N/A");
    }

    print("Number of Passengers: ${booking.numberOfPassengers ?? 'N/A'}");
    print("Travel Proof File: ${booking.travelProofFile ?? 'N/A'}");
    print("Images: ${booking.images?.join(', ') ?? 'N/A'}");
    print("Selected Add-ons: ${booking.selectedAddOns?.join(', ') ?? 'N/A'}");

    // Co-location / other fields
    print("Check-in Date: ${booking.checkInDate?.toIso8601String() ?? 'N/A'}");
    print(
        "Check-out Date: ${booking.checkOutDate?.toIso8601String() ?? 'N/A'}");
    print("Arrival Time: ${booking.arrivalTime ?? 'N/A'}");
    print("Number of Guests: ${booking.numberOfGuests ?? 'N/A'}");
    print("Notes: ${booking.notes ?? 'N/A'}");
  }
}
