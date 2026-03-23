import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';
import 'package:canbridge_clean/src/presentation/bookings/AirpportView.dart';
import 'package:canbridge_clean/src/presentation/bookings/papaerservice.dart';
import 'package:canbridge_clean/src/presentation/bookings/rideView.dart';
import 'package:canbridge_clean/src/presentation/bookings/other_service.dart';
import 'package:canbridge_clean/src/presentation/bookings/booking_tabs.dart';
import 'package:canbridge_clean/src/presentation/screens/service_detail_flow/crazybookings.dart';
import 'package:canbridge_clean/src/presentation/bookings/booking_flow_helper.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_clean/src/routes/Nvigation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:intl/intl.dart';

class CoLocationScreen extends StatefulWidget {
  final List<SubServices> selectedServices;
  final List<ServiceBooking> servicesdata;
  final String pageTitle;
  final int packageId;

  // ✅ NEW PARAMS
  final int currentIndex;
  final bool isFirst;
  final bool isLast;

  final bool inTabMode;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  const CoLocationScreen({
    super.key,
    required this.selectedServices,
    required this.servicesdata,
    required this.pageTitle,
    required this.packageId,

    // ✅ required navigation state
    required this.currentIndex,
    required this.isFirst,
    required this.isLast,
    this.inTabMode = false,
    this.onNext,
    this.onPrevious,
  });

  @override
  State<CoLocationScreen> createState() => _CoLocationScreenState();
}

class _CoLocationScreenState extends State<CoLocationScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  DateTime? checkInDate;
  DateTime? checkOutDate;
  TimeOfDay selectedTime = const TimeOfDay(hour: 8, minute: 0);
  int? numberOfGuests;

  final List<String> services = [];
  final List<int> selectedIndexes = [];
  final TextEditingController extraServiceController = TextEditingController();

  List<String> get roomPictures {
    final service = getServiceByCategoryName(Constants(). getOriginalName (widget.pageTitle));
    return service?.roomPictures ?? [];
  }

  void _pickDate(bool isCheckIn) async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() {
        if (isCheckIn) {
          checkInDate = date;
        } else {
          checkOutDate = date;
        }
      });
    }
  }

  void _pickTime() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        int tempHour = selectedTime.hourOfPeriod; // 12-hour format
        int tempMinute = selectedTime.minute;
        String tempPeriod = selectedTime.period == DayPeriod.am ? 'AM' : 'PM';

        return Container(
          height: 280,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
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
                        scrollController: FixedExtentScrollController(
                          initialItem:
                              (tempHour == 0 ? 11 : tempHour - 1).clamp(0, 11),
                        ),
                        itemExtent: 40,
                        onSelectedItemChanged: (value) {
                          tempHour = (value + 1) % 12;
                        },
                        children: List.generate(12, (index) {
                          final hour = (index + 1).toString().padLeft(2, '0');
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
                        scrollController: FixedExtentScrollController(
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
                        scrollController: FixedExtentScrollController(
                          initialItem: tempPeriod == 'AM' ? 0 : 1,
                        ),
                        itemExtent: 40,
                        onSelectedItemChanged: (value) {
                          tempPeriod = value == 0 ? 'AM' : 'PM';
                        },
                        children: const [
                          Center(
                              child:
                                  Text('AM', style: TextStyle(fontSize: 18))),
                          Center(
                              child:
                                  Text('PM', style: TextStyle(fontSize: 18))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: CupertinoButton(
                  color: ColorConstants().primaryColor,
                  borderRadius: BorderRadius.circular(8),
                  onPressed: () {
                    int hour = tempHour;
                    if (tempPeriod == 'PM' && hour != 12) hour += 12;
                    if (tempPeriod == 'AM' && hour == 12) hour = 0;

                    setState(() {
                      selectedTime = TimeOfDay(hour: hour, minute: tempMinute);
                    });

                    Navigator.of(context).pop();
                  },
                  child: const Text(
                    "Valider",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(widget.pageTitle, style: TextStyle(color: Colors.black)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Carousel - only show if room pictures exist
            if (roomPictures.isNotEmpty)
              Stack(
                children: [
                  SizedBox(
                    height: 300,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: roomPictures.length,
                      onPageChanged: (index) {
                        setState(() => _currentPage = index);
                      },
                      itemBuilder: (context, index) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            roomPictures[index],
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
                      children: List.generate(roomPictures.length, (index) {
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
            // Check-in date
            _buildLabel("Check-in date"),
            _buildField(
              hintText: "Check-in date",
              icon: Icons.calendar_today,
              onTap: () => _pickDate(true),
              value: checkInDate != null
                  ? DateFormat('yyyy-MM-dd').format(checkInDate!)
                  : null,
            ),
            // Check-out date
            _buildLabel("Check-out date"),
            _buildField(
              hintText: "Check-out date",
              icon: Icons.calendar_today,
              onTap: () => _pickDate(false),
              value: checkOutDate != null
                  ? DateFormat('yyyy-MM-dd').format(checkOutDate!)
                  : null,
            ),
            // Time of arrival
            _buildLabel("Time of arrival"),
            _buildField(
              hintText: selectedTime.format(context),
              icon: Icons.access_time,
              onTap: _pickTime,
            ),
            // Number of guests
            _buildLabel("Number of guests"),
            TextField(
              keyboardType: TextInputType.number,
              decoration:
                  _inputDecoration("Number of guests", icon: Icons.people_alt),
              onChanged: (value) {
                setState(() => numberOfGuests = int.tryParse(value));
              },
            ),
            /*     // Add-ons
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
            ),
            const SizedBox(height: 12),
            Text(
              "The provider must approve the add-on and will set a price for the extra service.",
              style: TextStyle(
                  fontSize: responsiveFontSize11, color: Colors.black),
            ),
            // Save button*/
            const SizedBox(height: 20),
            Builder(builder: (context) {
              return Column(
                children: [
                  Row(
                    children: [
                      /// ---------------- PREVIOUS ----------------
                      if (!widget.isFirst)
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              debugPrint('⬅️ [Previous] Button pressed');

                              final previousIndex = widget.currentIndex - 1;

                              if (previousIndex < 0) {
                                debugPrint(
                                    '⛔ No previous service (already first)');
                                return;
                              }

                              final previousService =
                                  widget.selectedServices[previousIndex];

                              debugPrint('🔍 Previous service info:');
                              debugPrint('   • index: $previousIndex');
                              debugPrint('   • id: ${previousService.id}');
                              debugPrint(
                                  '   • title: ${previousService.title}');
                              debugPrint(
                                  '   • category: ${previousService.category?.name}');

                              if (previousService.id != null) {
                                final before = widget.servicesdata.length;

                                widget.servicesdata.removeWhere(
                                  (e) => e.serviceId == previousService.id,
                                );

                                final after = widget.servicesdata.length;

                                debugPrint(
                                  '🗑 Removed previous service booking → '
                                  'serviceId=${previousService.id}, '
                                  'before=$before, after=$after',
                                );
                              } else {
                                debugPrint('⚠️ Previous service has NULL id');
                              }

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

                      /// ---------------- CONFIRM / FINAL ----------------
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            /// ---------- VALIDATION ----------
                            if (checkInDate == null) {
                              toastWidget(
                                message: "Please select check-in date",
                                isError: true,
                              );
                              return;
                            }

                            if (checkOutDate == null) {
                              toastWidget(
                                message: "Please select check-out date",
                                isError: true,
                              );
                              return;
                            }

                            if (checkOutDate!.isBefore(checkInDate!)) {
                              toastWidget(
                                message: "Check-out must be after check-in",
                                isError: true,
                              );
                              return;
                            }

                            if (numberOfGuests == null ||
                                numberOfGuests! <= 0) {
                              toastWidget(
                                message:
                                    "Number of guests must be greater than 0",
                                isError: true,
                              );
                              return;
                            }

                            final service = _currentService();

                            if (service?.id == null) {
                              toastWidget(
                                message: "Service is missing",
                                isError: true,
                              );
                              return;
                            }

                            /// ---------- PREVENT DUPLICATE ----------
                            final alreadyAdded = widget.servicesdata.any(
                              (b) => b.serviceId == service!.id,
                            );

                            if (!alreadyAdded) {
                              widget.servicesdata.add(
                                ServiceBooking(
                                  serviceId: service!.id ?? 0,
                                  serviceType:
                                      Constants().getDisplayName(service.title) ?? widget.pageTitle,
                                  checkInDate: checkInDate,
                                  checkOutDate: checkOutDate,
                                  arrivalTime:
                                      "${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}",
                                  numberOfGuests: numberOfGuests,
                                  selectedAddOns: selectedIndexes
                                      .map((i) => services[i])
                                      .toList(),
                                ),
                              );
                            }

                            /// ---------- NAVIGATION ----------
                            if (!widget.isLast) {
                              // ✅ TAB MODE ONLY
                              widget.onNext?.call();
                              return;
                            }

                            /// ---------- FINAL BOOK ----------
                            makePaymentAndBookServices(
                              navigate: () {
                                navigatorKey.currentState!.pushAndRemoveUntil(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        BottomNavWrapper(initialIndex: 1),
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
                          child:
                              Text(widget.isLast ? "Finalize Booking" : "Next"),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            })
          ],
        ),
      ),
    );
  }

  SubServices? _currentService() {
    debugPrint('🔍 [_currentService] START');
    debugPrint('📄 pageTitle: "${widget.pageTitle}"');
    debugPrint('📦 selectedServices count: ${widget.selectedServices.length}');

    for (final s in widget.selectedServices) {
      final rawTitle = s.title;
      final rawCategory = s.category?.name;

      final name = (rawTitle ?? rawCategory ?? '').toLowerCase().trim();
      final page = widget.pageTitle.toLowerCase().trim();

      debugPrint('➡️ Checking service:');
      debugPrint('   • id: ${s.id}');
      debugPrint('   • title: "$rawTitle"');
      debugPrint('   • category: "$rawCategory"');
      debugPrint('   • normalized name: "$name"');
      debugPrint('   • against pageTitle: "$page"');

      if (name.contains(page)) {
        debugPrint('✅ MATCH FOUND → serviceId: ${s.id}');
        debugPrint('🔍 [_currentService] END (FOUND)');
        return s;
      }
    }

    debugPrint('❌ NO MATCH FOUND');
    debugPrint('🧠 Possible causes:');
    debugPrint('   • pageTitle mismatch');
    debugPrint('   • different wording');
    debugPrint('   • missing category/title');
    debugPrint('📛 selectedServices dump:');

    for (final s in widget.selectedServices) {
      debugPrint(
        '   • id=${s.id}, title="${s.title}", category="${s.category?.name}"',
      );
    }

    debugPrint('🔍 [_currentService] END (NULL)');
    return null;
  }

  SubServices? getCurrentServiceBeingEdited() {
    // 1. Already filled service types (String)
    final filledTypes = widget.servicesdata.map((e) => e.serviceType).toSet();

    // 2. Selected services
    final selectedServices = widget.selectedServices;

    // 3. Treat current service as filled
    // Use the page title (e.g. 'Accommodation Assistance' or 'Rental Services')
    final simulatedFilledTypes = {...filledTypes, widget.pageTitle};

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
    final simulatedFilledTypes = {...filledTypes, widget.pageTitle};

    // If all selected services are already done, stop
    if (simulatedFilledTypes.containsAll(selectedCategoryNames)) {
      print(
          "✅ All selected services are already filled (last service reached).");
      return null;
    }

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

    // Fallback: return first selected category name that's not filled
    for (final name in selectedCategoryNames) {
      if (!simulatedFilledTypes.contains(name)) return name;
    }

    print("❌ No next service type found — all filled or not in priority list");
    return null;
  }

  Widget _buildLabel(String text) {
    return Container(
      alignment: Alignment.centerLeft,
      margin: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: responsiveFontSize15,
        ),
      ),
    );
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
        prefixIcon: Icon(icon, size: 18, color: Colors.grey),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.grey),
        ),
      ),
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
