import 'dart:io';

import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/data/models/order_detail_response_model.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/editsubservice.dart';

import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

class SubServiceCard extends StatefulWidget {
  final OrderDetailSubServices subservice;

  const SubServiceCard({super.key, required this.subservice});

  @override
  _SubServiceCardState createState() => _SubServiceCardState();
}

class _SubServiceCardState extends State<SubServiceCard> {
  bool isExpanded = false;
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
    dateservice = parseDateTime(widget.subservice.pickupdate);
    timeservice = parseTimeOfDay(widget.subservice.pickuptime);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        left: 20,
        right: responsivePadding20,
        top: 10,
        bottom: 10,
      ),
      padding: EdgeInsets.only(
        left: responsivePadding20,
        right: responsivePadding20,
        top: responsivePadding20,
        bottom: 0,
      ),
      decoration: BoxDecoration(
        color: ColorConstants().white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 5),
            blurRadius: 15,
            spreadRadius: 2,
            color: ColorConstants().secondaryColor.withOpacity(0.2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(
                      Icons.work, // Replace with your desired icon
                      color: ColorConstants().primaryColor,
                      size: 20, // Icon size
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.subservice.title ?? "",
                      style: TextStyle(
                        fontSize: responsiveFontSize14,
                        fontWeight: FontWeight.w600,
                        color: ColorConstants().secondaryColor,
                      ),
                    )
                  ]),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.attach_money, // Replace with your desired icon
                        color: ColorConstants()
                            .primaryColor, // Icon color to match the text
                        size: 18, // Adjust the icon size as needed
                      ),
                      const SizedBox(
                          width: 4), // Space between the icon and the text
                      Text(
                        "Price : ",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: responsiveFontSize13,
                          color: ColorConstants().secondaryColor,
                        ),
                      ),

                      Text(
                        "\$ ${double.tryParse(widget.subservice.price ?? "0")?.toInt() ?? 0}",
                        style: TextStyle(
                          fontSize: responsiveFontSize14,
                          fontWeight: FontWeight.w600,
                          color: ColorConstants().primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => editSubServiceCard(
                                subservice: widget.subservice,
                              )),
                    );
                  },
                  child: Container(
                    width: 80,
                    decoration: BoxDecoration(
                      color: ColorConstants()
                          .primaryColor, // Red background for the container
                      borderRadius: BorderRadius.circular(
                          10), // Border radius for rounded corners
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 5.0, horizontal: 10.0),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.edit, size: 18,
                            color: Colors.white, // White color for the icon
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Edit', // Placeholder text
                            style: TextStyle(
                              color: Colors.white, // Black color for the text
                              fontSize: responsiveFontSize11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              ]),
            ],
          ),

          // Expandable Section: Description and Milestones
          if (isExpanded) ...[
            const SizedBox(height: 20),
            Text(
              widget.subservice.description ?? "",
              style: TextStyle(
                fontSize: responsiveFontSize14,
                fontWeight: FontWeight.w500,
                color: ColorConstants().secondaryColor.withOpacity(0.7),
              ),
            ),
            if ((widget.subservice.category?.id ?? 0) == 1) ...[
              Divider(color: Colors.grey.withOpacity(0.5)),

              // Pick-up and Drop-off locations in travel design
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: Colors.green), // Departure Icon
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          "Pick-up: ${widget.subservice.pickupAddress ?? 'Not specified'}",
                          style: TextStyle(
                            fontSize: responsiveFontSize13,
                            fontWeight: FontWeight.w500,
                            color: ColorConstants().secondaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(left: 10), // Align with icons
                    child: Column(
                      children: List.generate(
                        3,
                        (index) => const Padding(
                          padding: EdgeInsets.symmetric(vertical: 2),
                          child: Icon(Icons.fiber_manual_record,
                              size: 6, color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.location_off,
                          color: Colors.red), // Arrival Icon
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          "Drop-off: ${widget.subservice.dropoffAddress ?? 'Not specified'}",
                          style: TextStyle(
                            fontSize: responsiveFontSize13,
                            fontWeight: FontWeight.w500,
                            color: ColorConstants().secondaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(color: Colors.grey.withOpacity(0.5)),

              // Pick-up Date and Time
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor:
                            ColorConstants().primaryColor.withOpacity(0.1),
                        child: Icon(Icons.calendar_today,
                            color: ColorConstants().primaryColor, size: 20),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.subservice.pickupdate ?? 'Date not specified',
                        style: TextStyle(
                          fontSize: responsiveFontSize13,
                          fontWeight: FontWeight.w500,
                          color: ColorConstants().secondaryColor,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    height: 25,
                    width: 1.5,
                    color: Colors.grey.shade300, // Separator line
                  ),
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor:
                            ColorConstants().primaryColor.withOpacity(0.1),
                        child: Icon(Icons.access_time,
                            color: ColorConstants().primaryColor, size: 20),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.subservice.pickuptime ?? 'Time not specified',
                        style: TextStyle(
                          fontSize: responsiveFontSize13,
                          fontWeight: FontWeight.w500,
                          color: ColorConstants().secondaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            Text(
              "Milestones :",
              style: TextStyle(
                color: ColorConstants().primaryColor,
                fontWeight: FontWeight.w500,
                fontSize: responsiveFontSize16,
              ),
            ),
            const SizedBox(height: 10),
            ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: widget.subservice.milestones.length ?? 0,
              separatorBuilder: (context, index) => const SizedBox(height: 7),
              itemBuilder: (context, index) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Step Circle
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: ColorConstants().primaryColor, // Step color
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          (index + 1).toString(), // Step number
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: responsiveFontSize11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Step Text
                    Expanded(
                      child: Text(
                        widget.subservice.milestones[index].title ?? "",
                        style: TextStyle(
                          color: ColorConstants().secondaryColor,
                          fontWeight: FontWeight.w500,
                          fontSize: responsiveFontSize14,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],

          // Expand/Collapse Icon

          Center(
            child: IconButton(
              onPressed: () {
                setState(() {
                  isExpanded = !isExpanded;
                });
              },
              icon: Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: Colors.black, // Set the color of the icon
                size: 24, // Set the size of the icon
              ),
            ),
          ),
        ],
      ),
    );
  }
}
