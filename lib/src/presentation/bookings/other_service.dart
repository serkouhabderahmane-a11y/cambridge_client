import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:canbridge_clean/src/presentation/bookings/AirpportView.dart';
import 'package:canbridge_clean/src/presentation/bookings/booking_flow_helper.dart';
import 'package:canbridge_clean/src/presentation/bookings/colocation.dart';
import 'package:canbridge_clean/src/presentation/bookings/papaerservice.dart';
import 'package:canbridge_clean/src/presentation/bookings/rideView.dart';
import 'package:canbridge_clean/src/presentation/screens/service_detail_flow/crazybookings.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_clean/src/routes/Nvigation.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/presentation/bookings/booking_tabs.dart';

class OtherServicesScreen extends StatefulWidget {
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

  const OtherServicesScreen({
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
    this.pageTitle = 'Other Services',
    this.inTabMode = false,
    this.onPrevious,
  });

  @override
  State<OtherServicesScreen> createState() => _OtherServicesScreenState();
}

class _OtherServicesScreenState extends State<OtherServicesScreen> {
  final TextEditingController notesController = TextEditingController();
  DateTime? selectedDate;
  TimeOfDay selectedTime = const TimeOfDay(hour: 8, minute: 0);
  bool get _isFinalStep {
    return getCurrentServiceBeingEdited() == null;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title:
            const Text('Other Services', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Describe the other service you need',
                style: TextStyle(
                    fontSize: responsiveFontSize15,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(
              'Start date',
              style: TextStyle(
                  fontSize: responsiveFontSize15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () async {
                final DateTime? date = await showDatePicker(
                  context: context,
                  initialDate: selectedDate ?? DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100),
                );
                if (date != null) setState(() => selectedDate = date);
              },
              child: AbsorbPointer(
                child: TextField(
                  readOnly: true,
                  controller: TextEditingController(
                      text: selectedDate == null
                          ? ''
                          : DateFormat('yyyy-MM-dd').format(selectedDate!)),
                  decoration: InputDecoration(
                    hintText: 'Select date',
                    prefixIcon: Icon(Icons.calendar_today,
                        size: 18, color: Colors.grey),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[300]!)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[400]!)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Time of arrival',
              style: TextStyle(
                  fontSize: responsiveFontSize15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  builder: (BuildContext context) {
                    int tempHour = selectedTime.hourOfPeriod; // 12-hour format
                    int tempMinute = selectedTime.minute;
                    String tempPeriod =
                        selectedTime.period == DayPeriod.am ? 'AM' : 'PM';

                    return Container(
                      height: 280,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(16)),
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 12),
                          Container(
                            width: 50,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            "Select Time",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: Row(
                              children: [
                                // Hour Picker
                                Expanded(
                                  child: CupertinoPicker(
                                    scrollController:
                                        FixedExtentScrollController(
                                      initialItem:
                                          (tempHour == 0 ? 11 : tempHour - 1)
                                              .clamp(0, 11),
                                    ),
                                    itemExtent: 40,
                                    onSelectedItemChanged: (value) {
                                      tempHour = (value + 1) % 12;
                                    },
                                    children: List.generate(12, (index) {
                                      final hour = (index + 1)
                                          .toString()
                                          .padLeft(2, '0');
                                      return Center(
                                        child: Text(
                                          hour,
                                          style: const TextStyle(fontSize: 18),
                                        ),
                                      );
                                    }),
                                  ),
                                ),

                                // Minute Picker
                                Expanded(
                                  child: CupertinoPicker(
                                    scrollController:
                                        FixedExtentScrollController(
                                      initialItem: tempMinute,
                                    ),
                                    itemExtent: 40,
                                    onSelectedItemChanged: (value) {
                                      tempMinute = value;
                                    },
                                    children: List.generate(60, (index) {
                                      return Center(
                                        child: Text(
                                          index.toString().padLeft(2, '0'),
                                          style: const TextStyle(fontSize: 18),
                                        ),
                                      );
                                    }),
                                  ),
                                ),

                                // AM/PM Picker
                                Expanded(
                                  child: CupertinoPicker(
                                    scrollController:
                                        FixedExtentScrollController(
                                      initialItem: tempPeriod == 'AM' ? 0 : 1,
                                    ),
                                    itemExtent: 40,
                                    onSelectedItemChanged: (value) {
                                      tempPeriod = value == 0 ? 'AM' : 'PM';
                                    },
                                    children: const [
                                      Center(
                                          child: Text('AM',
                                              style: TextStyle(fontSize: 18))),
                                      Center(
                                          child: Text('PM',
                                              style: TextStyle(fontSize: 18))),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16.0),
                            child: CupertinoButton(
                              color: ColorConstants().primaryColor,
                              borderRadius: BorderRadius.circular(8),
                              onPressed: () {
                                int hour = tempHour;
                                if (tempPeriod == 'PM' && hour != 12)
                                  hour += 12;
                                if (tempPeriod == 'AM' && hour == 12) hour = 0;

                                setState(() {
                                  selectedTime =
                                      TimeOfDay(hour: hour, minute: tempMinute);
                                });

                                Navigator.of(context).pop();
                              },
                              child: const Text('Valider',
                                  style: TextStyle(color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
              child: AbsorbPointer(
                child: TextField(
                  readOnly: true,
                  controller:
                      TextEditingController(text: selectedTime.format(context)),
                  decoration: InputDecoration(
                    hintText: 'Select time',
                    prefixIcon:
                        Icon(Icons.access_time, size: 18, color: Colors.grey),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[300]!)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[400]!)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: 'Notes',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const Spacer(),
            Builder(
              builder: (_) {
                return Row(
                  children: [
                    /// ---------------- PREVIOUS ----------------
                    if (!widget.isFirst)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            debugPrint('⬅️ Previous pressed');

                            /// Remove ONLY current service entry
                            widget.servicesdata.removeWhere(
                              (e) =>
                                  e.serviceType.toLowerCase().contains('other'),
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
                        onPressed: _onConfirm,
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
          ],
        ),
      ),
    );
  }

  void _onConfirm() {
    final currentService = getServiceByCategoryName("Other Services");

    if (currentService == null) {
      toastWidget(
        message: "Service is missing",
        isError: true,
      );
      return;
    }

    /// ---------------- VALIDATION ----------------
    if (selectedDate == null) {
      toastWidget(
        message: "Please select a start date",
        isError: true,
      );
      return;
    }

    /// ---------------- PREVENT DUPLICATE ----------------
    widget.servicesdata.removeWhere(
      (e) => e.serviceId == currentService.id,
    );

    /// ---------------- SAVE DATA ----------------
    widget.servicesdata.add(
      ServiceBooking(
        serviceId: currentService.id ?? 0,
        serviceType: currentService.category?.name ?? 'Other Services',
        date: selectedDate,
        time: selectedTime,
        notes: notesController.text.trim(),
        images: const [],
      ),
    );

    debugPrint('✅ Other Service saved');
    printServiceBookings(widget.servicesdata);

    /// ---------------- NEXT STEP ----------------
    if (!widget.isLast) {
      widget.onNext?.call(); // 🔑 TAB NAV ONLY
      return;
    }

    /// ---------------- FINAL BOOKING ----------------
    debugPrint('🏁 Finalizing booking');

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
    print("========== getCurrentServiceBeingEdited START ==========");

    /// Step 1: collect filled service types
    final filled = widget.servicesdata
        .map((e) => (e as dynamic).serviceType)
        .whereType<String>()
        .toSet();

    print("Filled serviceTypes from servicesdata:");
    for (final f in filled) {
      print("• $f");
    }

    /// Step 2: add simulated 'Other Services'
    final simulated = {...filled, 'Other Services'};

    print("Simulated filled services (including 'Other Services'):");
    for (final s in simulated) {
      print("• $s");
    }

    /// Step 3: normalize for comparison
    final simulatedLower = simulated.map((s) => s.toLowerCase().trim()).toSet();

    print("Normalized simulated filled set:");
    for (final s in simulatedLower) {
      print("• $s");
    }

    print("---- Scanning selectedServices ----");

    try {
      final current = widget.selectedServices.firstWhere((s) {
        final name = s.category?.name;

        print("Checking service ID=${s.id}, name=$name");

        if (name == null) {
          print("⚠️ Name is NULL → skipping");
          return false;
        }

        final normalizedName = name.toLowerCase().trim();
        print("Normalized name: $normalizedName");

        final isFilled = simulatedLower.contains(normalizedName);
        print("Is filled? $isFilled");

        if (!isFilled) {
          print("✅ CURRENT SERVICE FOUND: $name");
          return true;
        }

        print("❌ Already filled → skipping");
        return false;
      });

      print("========== getCurrentServiceBeingEdited END ==========");
      return current;
    } catch (e) {
      print("❌ No current service found → returning NULL");
      print("Exception: $e");
      print("========== getCurrentServiceBeingEdited END ==========");
      return null;
    }
  }
/*
  void _navigateToNextService(String next) {
    Widget nextScreen;

    switch (next) {
      case 'Accommodation Assistance':
      case 'Rental Services':
        nextScreen = CoLocationScreen(
          packageId: widget.packageId,
          selectedServices: widget.selectedServices,
          servicesdata: widget.servicesdata,
          pageTitle: next,
        );
        break;

      case 'Paper Service':
        nextScreen = PaperServiceScreen(
          packageId: widget.packageId,
          selectedServices: widget.selectedServices,
          servicesdata: widget.servicesdata,
        );
        break;

      case 'Ride':
        nextScreen = RideScreen(
          packageId: widget.packageId,
          selectedServices: widget.selectedServices,
          servicesdata: widget.servicesdata,
        );
        break;

      case 'Airport Pickup':
        nextScreen = AirportPickupScreen(
          packageId: widget.packageId,
          selectedServices: widget.selectedServices,
          servicesdata: widget.servicesdata,
        );
        break;

      case 'Other Services':
        nextScreen = OtherServicesScreen(
          packageId: widget.packageId,
          selectedServices: widget.selectedServices,
          servicesdata: widget.servicesdata,
        );
        break;

      default:
        nextScreen = CoLocationScreen(
          packageId: widget.packageId,
          selectedServices: widget.selectedServices,
          servicesdata: widget.servicesdata,
          pageTitle: next,
        );
    }

    if (widget.selectedServices.length > 1) {
      final idx = widget.selectedServices.indexWhere((s) {
        final name = (s.title ?? s.category?.name ?? '').toLowerCase();
        return name.contains(next.toLowerCase());
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookingTabsScreen(
            selectedServices: widget.selectedServices,
            servicesdata: widget.servicesdata,
            packageId: widget.packageId,
            initialIndex: idx == -1 ? 0 : idx,
          ),
        ),
      );
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (_) => nextScreen));
    }
  }*/
}
