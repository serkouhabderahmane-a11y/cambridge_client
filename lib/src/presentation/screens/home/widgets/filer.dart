import 'dart:developer';

import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/data/models/add_service_response_model.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/filter_item.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/price_text_field.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../../../../main.dart';
import '../../../widgets/text_button.dart';
import 'filter_item_heading.dart';
import 'location_search_text_field.dart';

// class FilterWidget extends StatefulWidget {
//   FilterWidget(
//       {super.key,
//       required this.maxPriceController,
//       required this.minPriceController,
//       required this.location,
//       required this.onLocationChanged,
//       required this.service,
//       required this.onServiceChanged,
//       required this.language,
//       required this.onLanguageChanged,
//       required this.date,
//       required this.onDateChanged});

//   final TextEditingController minPriceController;

//   final TextEditingController maxPriceController;
//   List<String> location;
//   List<String> service;
//   List<String> language;
//   Function(List<String>) onLocationChanged;
//   Function(List<String>) onServiceChanged;
//   Function(List<String>) onLanguageChanged;
//   String date;
//   Function(String) onDateChanged;

//   @override
//   State<FilterWidget> createState() => _FilterWidgetState();
// }

// class _FilterWidgetState extends State<FilterWidget> {
//   final controller = TextEditingController(text: "Airport");
//   final FocusNode searchFocusNode = FocusNode();

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: MediaQuery.of(context).size.height * 0.7,
//       padding: EdgeInsets.all(responsivePadding20),
//       decoration: BoxDecoration(
//           color: ColorConstants().white,
//           borderRadius: const BorderRadius.only(
//               topLeft: Radius.circular(20), topRight: Radius.circular(20))),
//       child: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const SizedBox(
//               height: 20,
//             ),
//             FilterItemHeadingWidget(
//               title: "Price Range",
//             ),
//             Row(
//               children: [
//                 Text(
//                   "Min",
//                   style: TextStyle(
//                       fontWeight: FontWeight.w700,
//                       fontSize: responsiveFontSize12,
//                       color: ColorConstants().primaryColor),
//                 ),
//                 const Spacer(),
//                 PriceTextFieldWidget(controller: widget.minPriceController),
//                 const SizedBox(
//                   width: 5,
//                 ),
//                 Text(
//                   "\$",
//                   style: TextStyle(
//                       fontWeight: FontWeight.w700,
//                       fontSize: responsiveFontSize14,
//                       color: ColorConstants().primaryColor),
//                 ),
//                 const Spacer(),
//                 Text(
//                   "Max",
//                   style: TextStyle(
//                       fontWeight: FontWeight.w700,
//                       fontSize: responsiveFontSize12,
//                       color: ColorConstants().primaryColor),
//                 ),
//                 const Spacer(),
//                 PriceTextFieldWidget(controller: widget.maxPriceController),
//                 const SizedBox(
//                   width: 5,
//                 ),
//                 Text(
//                   "\$",
//                   style: TextStyle(
//                       fontWeight: FontWeight.w700,
//                       fontSize: responsiveFontSize14,
//                       color: ColorConstants().primaryColor),
//                 ),
//               ],
//             ),
//             const Divider(
//               height: 30,
//             ),
//             FilterItemHeadingWidget(
//               title: "Services",
//             ),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 FilterItemWidget(
//                     onPressedFunction: () {
//                       if (widget.service.contains("Airport Pickup")) {
//                         widget.service.remove("Airport Pickup");
//                       } else {
//                         widget.service.add("Airport Pickup");
//                       }
//                       widget.onServiceChanged(widget.service);
//                       setState(() {});
//                     },
//                     condition: widget.service.contains("Airport Pickup"),
//                     text: "Airport Pickup"),
//                 FilterItemWidget(
//                     onPressedFunction: () {
//                       if (widget.service.contains("Flag Pulling")) {
//                         widget.service.remove("Flag Pulling");
//                       } else {
//                         widget.service.add("Flag Pulling");
//                       }

//                       widget.onServiceChanged(widget.service);
//                       setState(() {});
//                     },
//                     condition: widget.service.contains("Flag Pulling"),
//                     text: "Flag Pulling"),
//                 FilterItemWidget(
//                     onPressedFunction: () {
//                       if (widget.service.contains("Rental Services")) {
//                         widget.service.remove("Rental Services");
//                       } else {
//                         widget.service.add("Rental Services");
//                       }

//                       widget.onServiceChanged(widget.service);
//                       setState(() {});
//                     },
//                     condition: widget.service.contains("Rental Services"),
//                     text: "Rental Services"),
//                 FilterItemWidget(
//                     onPressedFunction: () {
//                       if (widget.service.contains("Others")) {
//                         widget.service.remove("Others");
//                       } else {
//                         widget.service.add("Others");
//                       }

//                       widget.onServiceChanged(widget.service);
//                       setState(() {});
//                     },
//                     condition: widget.service.contains("Others"),
//                     text: "Others"),
//               ],
//             ),
//             const SizedBox(
//               height: 10,
//             ),
//             FilterItemWidget(
//               onPressedFunction: () {
//                 if (widget.service.contains("Paper Service")) {
//                   widget.service.remove("Paper Service");
//                 } else {
//                   widget.service.add("Paper Service");
//                 }

//                 widget.onServiceChanged(widget.service);
//                 setState(() {});
//               },
//               condition: widget.service.contains("Paper Service"),
//               text: "Paper Service",
//             ),
//             const Divider(
//               height: 30,
//             ),
//             FilterItemHeadingWidget(
//               title: "Current Location",
//             ),
//             LocationSearchTextFieldWidget(
//               controller: controller,
//               focusNode: searchFocusNode,
//               onLocationSelected: (locationDetails) {},
//             ),
//             const Divider(
//               height: 30,
//             ),
//             FilterItemHeadingWidget(
//               title: "Language",
//             ),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 FilterItemWidget(
//                     onPressedFunction: () {
//                       if (widget.language.contains("All")) {
//                         widget.language.remove("All");
//                       } else {
//                         widget.language.add("All");
//                       }
//                       widget.onLanguageChanged(widget.language);
//                       setState(() {});
//                     },
//                     condition: widget.language.contains("All"),
//                     text: "All"),
//                 FilterItemWidget(
//                     onPressedFunction: () {
//                       if (widget.language.contains("German")) {
//                         widget.language.remove("German");
//                       } else {
//                         widget.language.add("German");
//                       }
//                       widget.onLanguageChanged(widget.language);
//                       setState(() {});
//                     },
//                     condition: widget.language.contains("German"),
//                     text: "German"),
//                 FilterItemWidget(
//                     onPressedFunction: () {
//                       if (widget.language.contains("Spanish")) {
//                         widget.language.remove("Spanish");
//                       } else {
//                         widget.language.add("Spanish");
//                       }
//                       widget.onLanguageChanged(widget.language);
//                       setState(() {});
//                     },
//                     condition: widget.language.contains("Spanish"),
//                     text: "Spanish"),
//                 FilterItemWidget(
//                     onPressedFunction: () {
//                       if (widget.language.contains("French")) {
//                         widget.language.remove("French");
//                       } else {
//                         widget.language.add("French");
//                       }
//                       widget.onLanguageChanged(widget.language);
//                       setState(() {});
//                     },
//                     condition: widget.language.contains("French"),
//                     text: "French"),
//                 FilterItemWidget(
//                     onPressedFunction: () {
//                       if (widget.language.contains("English")) {
//                         widget.language.remove("English");
//                       } else {
//                         widget.language.add("English");
//                       }
//                       widget.onLanguageChanged(widget.language);
//                       setState(() {});
//                     },
//                     condition: widget.language.contains("English"),
//                     text: "English"),
//               ],
//             ),
//             const Divider(
//               height: 30,
//             ),
//             Container(
//               width: MediaQuery.of(context).size.width * 0.5,
//               padding: EdgeInsets.all(responsivePadding10),
//               decoration: BoxDecoration(
//                 border: Border(
//                   bottom: BorderSide(
//                     color: ColorConstants().primaryColor,
//                   ),
//                 ),
//                 borderRadius: const BorderRadius.only(
//                   topLeft: Radius.circular(10),
//                   topRight: Radius.circular(10),
//                 ),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "Date",
//                     style: TextStyle(
//                         color: ColorConstants().primaryColor,
//                         fontSize: responsiveFontSize17,
//                         fontWeight: FontWeight.w400),
//                   ),
//                   Text(
//                     widget.date,
//                     style: TextStyle(
//                         color: ColorConstants().secondaryColor,
//                         fontSize: responsiveFontSize24,
//                         fontWeight: FontWeight.w400),
//                   ),
//                 ],
//               ),
//             ),
//             Container(
//               margin: const EdgeInsets.all(5),
//               decoration: BoxDecoration(boxShadow: [
//                 BoxShadow(
//                     offset: const Offset(0, 6),
//                     blurRadius: 6,
//                     color: ColorConstants().secondaryColor.withOpacity(0.25))
//               ]),
//               child: SfDateRangePicker(
//                 backgroundColor: ColorConstants().white,
//                 selectionColor: ColorConstants().primaryColor,
//                 onSelectionChanged: (arg) {
//                   if (arg.value is DateTime) {
//                     log("${arg.value}");
//                     widget.onDateChanged(arg.value.toString().split(" ")[0]);
//                     widget.date = arg.value.toString().split(" ")[0];
//                     setState(() {});
//                   }
//                 },
//                 selectionMode: DateRangePickerSelectionMode.single,
//                 initialSelectedRange: PickerDateRange(
//                     DateTime.now().subtract(const Duration(days: 4)),
//                     DateTime.now().add(const Duration(days: 3))),
//               ),
//             ),
//             const SizedBox(
//               height: 30,
//             ),
//             TextButtonWidget(
//               buttonWidth: MediaQuery.of(context).size.width,
//               onPressed: () {},
//               text: 'Confirm',
//               fontSize: responsiveFontSize20,
//               padding: responsivePadding15,
//               hasShadow: false,
//               isFilled: false,
//               buttonColor: ColorConstants().primaryColor,
//             ),
//             const SizedBox(
//               height: 20,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
class PriceRangeBottomSheet extends StatelessWidget {
  final TextEditingController minPriceController;
  final TextEditingController maxPriceController;
  final Function(String, String) onPriceChanged;

  const PriceRangeBottomSheet({
    super.key,
    required this.minPriceController,
    required this.maxPriceController,
    required this.onPriceChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.monetization_on, // Price icon
                color: ColorConstants().primaryColor, // Icon color
              ),
              const SizedBox(width: 8), // Space between icon and text
              Text(
                "Price Range",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ColorConstants().secondaryColor),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                "Min",
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: responsiveFontSize12,
                    color: ColorConstants().secondaryColor),
              ),
              const Spacer(),
              PriceTextFieldWidget(controller: minPriceController),
              const SizedBox(
                width: 5,
              ),
              Text(
                "\$",
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: responsiveFontSize14,
                    color: ColorConstants().secondaryColor),
              ),
              const Spacer(),
              Text(
                "Max",
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: responsiveFontSize12,
                    color: ColorConstants().secondaryColor),
              ),
              const Spacer(),
              PriceTextFieldWidget(controller: maxPriceController),
              const SizedBox(
                width: 5,
              ),
              Text(
                "\$",
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: responsiveFontSize14,
                    color: ColorConstants().secondaryColor),
              ),
            ],
          ),
          const SizedBox(height: 30),
          InkWell(
            onTap: () {
              Navigator.pop(context);
              onPriceChanged(minPriceController.text, maxPriceController.text);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: ColorConstants().primaryColor,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.filter_list, // Filter icon
                    color: Colors.white, // Icon color
                  ),
                  const SizedBox(width: 8), // Space between icon and text
                  Text(
                    "Filter the price",
                    style: TextStyle(
                        fontSize: responsiveFontSize15,
                        fontWeight: FontWeight.w600,
                        color: ColorConstants().white),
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

class LocationBottomSheet extends StatelessWidget {
  final Function(dynamic) onLocationChanged;
  final TextEditingController controller;
  final FocusNode searchFocusNode;

  const LocationBottomSheet({
    super.key,
    required this.onLocationChanged,
    required this.searchFocusNode,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.location_on, // Location icon
                color: ColorConstants().primaryColor, // Icon color
              ),
              const SizedBox(width: 8), // Space between icon and text
              Text(
                "Select Location",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ColorConstants().primaryColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LocationSearchTextFieldWidget(
            controller: controller,
            focusNode: searchFocusNode,
            onLocationSelected: (locationDetails) {
              onLocationChanged(locationDetails);
            },
          ),
          const SizedBox(height: 20),
          InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: ColorConstants().primaryColor,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.save, // Save icon
                    color: Colors.white, // Icon color
                  ),
                  const SizedBox(width: 8), // Space between icon and text
                  Text(
                    "Save Location",
                    style: TextStyle(
                        fontSize: responsiveFontSize15,
                        fontWeight: FontWeight.w600,
                        color: ColorConstants().white),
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

class ServiceBottomSheet extends StatefulWidget {
  final List<Category> serviceList;
  final Function(List<int>) onServiceChanged;
  final List<int> preSelectedServices;

  const ServiceBottomSheet({
    super.key,
    required this.serviceList,
    required this.onServiceChanged,
    required this.preSelectedServices,
  });

  @override
  _ServiceBottomSheetState createState() => _ServiceBottomSheetState();
}

class _ServiceBottomSheetState extends State<ServiceBottomSheet> {
  late List<int> selectedServices;

  @override
  void initState() {
    super.initState();
    selectedServices = List.from(widget.preSelectedServices);
  }

  void _toggleService(int serviceId) {
    setState(() {
      if (selectedServices.contains(serviceId)) {
        selectedServices.remove(serviceId);
      } else {
        selectedServices.add(serviceId);
      }
      widget.onServiceChanged(selectedServices);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.miscellaneous_services,
                color: ColorConstants().primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                "Select Services",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ColorConstants().primaryColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: widget.serviceList.map((category) {
                  return CheckboxListTile(
                    title: Text(category.name ?? "Unknown Service"),
                    value: selectedServices.contains(category.id),
                    onChanged: (bool? value) {
                      if (value != null) {
                        _toggleService(category.id ?? 0);
                      }
                    },
                    activeColor: ColorConstants().primaryColor,
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 20),
          InkWell(
            onTap: () {
              Navigator.pop(context);
              widget.onServiceChanged(selectedServices);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: ColorConstants().primaryColor,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.save,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Save Services",
                    style: TextStyle(
                        fontSize: responsiveFontSize15,
                        fontWeight: FontWeight.w600,
                        color: ColorConstants().white),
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

class LanguageBottomSheet extends StatefulWidget {
  final List<String> selectedLanguages;
  final Function(List<String>) onLanguageChanged;

  const LanguageBottomSheet({
    super.key,
    required this.selectedLanguages,
    required this.onLanguageChanged,
  });

  @override
  _LanguageBottomSheetState createState() => _LanguageBottomSheetState();
}

class _LanguageBottomSheetState extends State<LanguageBottomSheet> {
  late List<String> selectedLanguages;

  @override
  void initState() {
    super.initState();
    selectedLanguages = List.from(widget.selectedLanguages);
  }

  void _toggleLanguage(String language) {
    setState(() {
      if (selectedLanguages.contains(language)) {
        selectedLanguages.remove(language);
      } else {
        selectedLanguages.add(language);
      }
      widget.onLanguageChanged(selectedLanguages);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.language, // You can choose any icon you prefer
                color: ColorConstants()
                    .primaryColor, // Set the icon color to match your theme
              ),
              const SizedBox(
                  width: 8), // Adds space between the icon and the text
              Text(
                "Select Languages",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ColorConstants().primaryColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  CheckboxListTile(
                    title: const Text("English"),
                    value: selectedLanguages.contains("English"),
                    onChanged: (bool? value) {
                      if (value != null) {
                        _toggleLanguage("English");
                      }
                    },
                    activeColor: ColorConstants().primaryColor, // Red checkbox
                  ),
                  CheckboxListTile(
                    title: const Text("French"),
                    value: selectedLanguages.contains("French"),
                    onChanged: (bool? value) {
                      if (value != null) {
                        _toggleLanguage("French");
                      }
                    },
                    activeColor: ColorConstants().primaryColor, // Red checkbox
                  ),
                  CheckboxListTile(
                    title: const Text("Spanish"),
                    value: selectedLanguages.contains("Spanish"),
                    onChanged: (bool? value) {
                      if (value != null) {
                        _toggleLanguage("Spanish");
                      }
                    },
                    activeColor: ColorConstants().primaryColor, // Red checkbox
                  ),
                  CheckboxListTile(
                    title: const Text("Arabic"),
                    value: selectedLanguages.contains("Arabic"),
                    onChanged: (bool? value) {
                      if (value != null) {
                        _toggleLanguage("Arabic");
                      }
                    },
                    activeColor: ColorConstants().primaryColor, // Red checkbox
                  ),
                  CheckboxListTile(
                    title: const Text("German"),
                    value: selectedLanguages.contains("German"),
                    onChanged: (bool? value) {
                      if (value != null) {
                        _toggleLanguage("German");
                      }
                    },
                    activeColor: ColorConstants().primaryColor, // Red checkbox
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: ColorConstants().primaryColor,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.save, color: Colors.white), // Save icon
                    const SizedBox(width: 8),
                    Text(
                      "Apply Languages",
                      style: TextStyle(
                          fontSize: responsiveFontSize15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomDatePicker extends StatefulWidget {
  final Function(String) onDateChanged;

  const CustomDatePicker({super.key, required this.onDateChanged});

  @override
  _CustomDatePickerState createState() => _CustomDatePickerState();
}

class _CustomDatePickerState extends State<CustomDatePicker> {
  late String selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate =
        DateTime.now().toString().split(" ")[0]; // Set default date to today
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorConstants().white,
        borderRadius:
            BorderRadius.circular(15), // Border radius for the container
        boxShadow: [
          BoxShadow(
            color: ColorConstants().secondaryColor.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Select a Date",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: ColorConstants().primaryColor,
            ),
          ),
          const SizedBox(height: 20),
          SfDateRangePicker(
            backgroundColor: ColorConstants().white,
            selectionColor: ColorConstants().primaryColor,
            onSelectionChanged: (arg) {
              if (arg.value is DateTime) {
                log("${arg.value}");
                widget.onDateChanged(arg.value.toString().split(" ")[0]);
                setState(() {
                  selectedDate = arg.value.toString().split(" ")[0];
                });
              }
            },
            selectionMode: DateRangePickerSelectionMode.single,
            initialSelectedDate: DateTime.now(),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Selected Date: $selectedDate",
                style: TextStyle(
                  fontSize: responsiveFontSize15,
                  fontWeight: FontWeight.w600,
                  color: ColorConstants().secondaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const SizedBox(height: 20),
          InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: ColorConstants().primaryColor,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.save, color: Colors.white), // Save icon
                    const SizedBox(width: 8),
                    Text(
                      "Select date",
                      style: TextStyle(
                          fontSize: responsiveFontSize15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
