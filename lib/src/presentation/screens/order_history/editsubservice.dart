import 'dart:io';

import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/data/models/order_detail_response_model.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/location_search_text_field.dart';
import 'package:canbridge_clean/src/presentation/widgets/heading.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_pdfview/flutter_pdfview.dart' as pdf;
import 'package:path/path.dart';

class editSubServiceCard extends StatefulWidget {
  final OrderDetailSubServices subservice;

  const editSubServiceCard({super.key, required this.subservice});

  @override
  _editSubServiceCardState createState() => _editSubServiceCardState();
}

class _editSubServiceCardState extends State<editSubServiceCard> {
  DateTime? dateservice;
  TimeOfDay? timeservice;
  TextEditingController pickup = TextEditingController();
  TextEditingController dropoff = TextEditingController();
  FocusNode pickupnode = FocusNode();
  FocusNode dropoffnode = FocusNode();
  File selectedFile = File('');
  String? fileName = '';

  DateTime? parseDateTime(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    return DateTime.tryParse(dateString);
  }

  TimeOfDay? parseTimeOfDay(String? timeString) {
    if (timeString == null || timeString.isEmpty) return null;

    // Extract time, handling both "TimeOfDay(hh:mm)" and "hh:mm:ss" formats
    final match =
        RegExp(r'TimeOfDay\((\d+):(\d+)(?::\d+)?\)').firstMatch(timeString) ??
            RegExp(r'(\d+):(\d+)(?::\d+)?').firstMatch(timeString);

    if (match == null) return null;

    int? hour = int.tryParse(match.group(1)!);
    int? minute = int.tryParse(match.group(2)!);

    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  @override
  void initState() {
    super.initState();
    print(widget.subservice.pickuptime);
    print(widget.subservice.pickupAddress);
    dateservice = parseDateTime(widget.subservice.pickupdate);
    timeservice = parseTimeOfDay(widget.subservice.pickuptime);
    pickup.text = widget.subservice.pickupAddress ?? "";
    dropoff.text = widget.subservice.dropoffAddress ?? "";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ColorConstants().white,
        body: SafeArea(
            child: SingleChildScrollView(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
              Padding(
                padding: EdgeInsets.all(responsivePadding20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: EdgeInsets.all(
                          responsivePadding10,
                        ),
                        decoration: BoxDecoration(
                          color: ColorConstants().secondaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_back,
                          color: ColorConstants().white,
                        ),
                      ),
                    ),
                    HeadingWidget(
                      title: "Setup",
                      color: ColorConstants().secondaryColor,
                    ),
                    InkWell(
                      onTap: () {},
                      child: Container(
                        padding: EdgeInsets.all(responsivePadding10),
                        decoration: BoxDecoration(
                          color: ColorConstants().secondaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.support_agent_outlined,

                          color: Colors.white, // White icon color
                        ),
                      ),
                    )
                  ],
                ),
              ),
              Container(
                /* padding: EdgeInsets.all(responsivePadding20),
                 margin: EdgeInsets.only(
            left: responsivePadding20,
            right: responsivePadding20,
            bottom: responsivePadding20,
          ),
                decoration: BoxDecoration(
                  color: ColorConstants().white,
                  borderRadius: BorderRadius.circular(5),
                  boxShadow: [
                    BoxShadow(
                      color: ColorConstants().secondaryColor.withOpacity(0.25),
                      offset: const Offset(0, 0),
                      blurRadius: 9,
                      spreadRadius: 1,
                    ),
                  ],
                ),*/
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.all(
                        responsivePadding20,
                      ),
                      margin: EdgeInsets.only(
                        left: responsivePadding20,
                        right: responsivePadding20,
                        bottom: responsivePadding20,
                      ),
                      /* decoration: BoxDecoration(
                        color: ColorConstants().white,
                        borderRadius: BorderRadius.circular(5),
                        boxShadow: [
                          BoxShadow(
                            color: ColorConstants()
                                .secondaryColor
                                .withOpacity(0.25),
                            offset: const Offset(0, 0),
                            blurRadius: 9,
                            spreadRadius: 1,
                          )
                        ],
                      ),*/
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                              mainAxisAlignment: MainAxisAlignment
                                  .start, // Aligning the items to the left
                              children: [
                                Icon(
                                  Icons.card_travel, // Example service icon
                                  color: ColorConstants().primaryColor,
                                ),
                                const SizedBox(width: 8),
                                Padding(
                                  padding: const EdgeInsets.only(),
                                  child: HeadingWidget(
                                    title: widget.subservice.title ?? "",
                                    color: ColorConstants().primaryColor,
                                  ),
                                )
                              ]),
                          const SizedBox(
                            height: 10,
                          ),
                          Text(
                            "Set up your airport pickup order",
                            style: TextStyle(
                              color: ColorConstants()
                                  .secondaryColor
                                  .withOpacity(0.7),
                              fontSize: responsiveFontSize14,
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Text(
                            "Arrival Date",
                            style: TextStyle(
                              fontSize: responsiveFontSize14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          GestureDetector(
                            onTap: () => _selectDate(context),
                            child: Container(
                              padding: const EdgeInsets.only(
                                  left: 8, top: 8, right: 8, bottom: 8),
                              decoration: BoxDecoration(
                                border:
                                    Border.all(color: Colors.grey, width: 0.5),
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.calendar_today,
                                      color: ColorConstants().primaryColor),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          "Arrival Date",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4.0),
                                        Text(
                                          dateservice != null
                                              ? "${dateservice?.day}/${dateservice?.month}/${dateservice?.year}"
                                              : "Select a date",
                                          style: const TextStyle(
                                              color: Colors.black54),
                                        )
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.date_range,
                                        color: Colors.grey),
                                    onPressed: () => _selectDate(context),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Text(
                            "Arrival time",
                            style: TextStyle(
                              fontSize: responsiveFontSize14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          GestureDetector(
                            onTap: () => _selectTime(context),
                            child: Container(
                              padding: const EdgeInsets.only(
                                  left: 8, top: 8, right: 8, bottom: 8),
                              decoration: BoxDecoration(
                                border:
                                    Border.all(color: Colors.grey, width: 0.5),
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.access_time,
                                      color: ColorConstants().primaryColor),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          "Arrival time",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4.0),
                                        Text(
                                          timeservice != null
                                              ? " ${timeservice?.hour}:${timeservice?.minute}"
                                              : "--:--",
                                          style: TextStyle(
                                            fontSize: responsiveFontSize15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.date_range,
                                        color: Color.fromARGB(255, 3, 3, 3)),
                                    onPressed: () => _selectTime(context),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Text(
                            "Pick Up",
                            style: TextStyle(
                              fontSize: responsiveFontSize14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          LocationSearchTextFieldWidget(
                            controller: pickup,
                            onLocationSelected: (locationDetails) {
                              widget.subservice.pickupAddress =
                                  locationDetails.address;
                              widget.subservice.pickupLatitude =
                                  locationDetails.latitude;
                              widget.subservice.pickupLongitude =
                                  locationDetails.longitude;
                            },
                            pickupLocation: true,
                            focusNode: pickupnode,
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Text(
                            "Dropdown",
                            style: TextStyle(
                              fontSize: responsiveFontSize14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          LocationSearchTextFieldWidget(
                            controller: dropoff,
                            onLocationSelected: (locationDetails) {
                              widget.subservice.dropoffAddress =
                                  locationDetails.address;
                              widget.subservice.dropoffLatitude =
                                  locationDetails.latitude;
                              widget.subservice.dropoffLongitude =
                                  locationDetails.longitude;
                            },
                            focusNode: dropoffnode,
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          /*  Text(
                            "Travel proof",
                            style: TextStyle(
                              fontSize: responsiveFontSize14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          InkWell(
                            onTap: () {
                              pickFile();
                            },
                            child: Container(
                                height: 100,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: ColorConstants()
                                        .secondaryColor
                                        .withOpacity(0.4),
                                  ),
                                ),
                                child: files()),
                          ),*/
                        ],
                      ),
                    ),
                    Center(
                      child: ElevatedButton(
                        onPressed: () {
                          // Handle the update action
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              vertical: 15, horizontal: 20),
                          backgroundColor: ColorConstants().primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.update,
                                color: Colors.white), // White icon
                            SizedBox(width: 8),
                            Text(
                              'Update',
                              style:
                                  TextStyle(color: Colors.white), // White text
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              )
            ]))));
  }

  Widget files() {
    if (fileName == null || fileName == "") {
      return Text(
        "PDFs, images, or Word documents 2",
        style: TextStyle(
          color: ColorConstants().secondaryColor.withOpacity(0.4),
          fontSize: responsiveFontSize12,
          fontWeight: FontWeight.w400,
        ),
      );
    }

    if (fileName!.endsWith('.pdf')) {
      return pdf.PDFView(
        filePath: selectedFile.path,
        enableSwipe: true,
        swipeHorizontal: true,
        autoSpacing: false,
        pageFling: true,
      );
    }

    return Image.file(
      File(selectedFile.path ?? ""),
      fit: BoxFit.cover,
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: dateservice ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              inverseSurface: ColorConstants().primaryColor,
              inversePrimary: ColorConstants().primaryColor,
              primaryContainer: ColorConstants().primaryColor,
              onPrimaryContainer: ColorConstants().primaryColor,
            ),
            dialogBackgroundColor: Colors.red.shade50, // Light red background
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor:
                    ColorConstants().primaryColor, // Button text color
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        dateservice = picked;
        widget.subservice.pickupdate = picked.toString();
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (BuildContext context, Widget? child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: ColorConstants().primaryColor,
                onPrimary: Colors.white,
                onSurface: ColorConstants().primaryColor,
              ),
              dialogBackgroundColor: Colors.red.shade50,
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: ColorConstants().primaryColor,
                ),
              ),
            ),
            child: MediaQuery(
              data:
                  MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
              child: Builder(
                builder: (context) {
                  return Directionality(
                    textDirection: TextDirection.ltr,
                    child: _HidePickerLabels(child: child!),
                  );
                },
              ),
            ),
          );
        });

    if (pickedTime != null) {
      setState(() {
        timeservice = pickedTime;
        widget.subservice.pickuptime = pickedTime.toString();
      });
    }
  }

  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.any,
    );

    if (result != null) {
      setState(() {
        selectedFile = File(result.files.single.path!);
        // Extract the file name
        fileName = basename(selectedFile.path);
      });
    }
  }
}

class _HidePickerLabels extends StatelessWidget {
  final Widget child;
  const _HidePickerLabels({required this.child});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context),
      child: _TextFilter(child: child),
    );
  }
}

class _TextFilter extends StatelessWidget {
  final Widget child;
  const _TextFilter({required this.child});

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        return _replaceTextWidgets(child);
      },
    );
  }

  Widget _replaceTextWidgets(Widget widget) {
    if (widget is Text) {
      if (widget.data?.toLowerCase() == 'hours' ||
          widget.data?.toLowerCase() == 'minutes') {
        return const SizedBox.shrink();
      }
    }
    if (widget is MultiChildRenderObjectWidget) {
      return widget is Flex
          ? Flex(
              direction: widget.direction,
              children:
                  widget.children.map((w) => _replaceTextWidgets(w)).toList(),
            )
          : widget;
    }
    if (widget is SingleChildRenderObjectWidget) {
      return widget is Padding
          ? Padding(
              padding: widget.padding,
              child: _replaceTextWidgets(widget.child!),
            )
          : widget;
    }
    return widget;
  }
}
