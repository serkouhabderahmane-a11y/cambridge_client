import 'dart:io';

import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/data/models/all_services_response_model.dart';
import 'package:canbridge_clean/src/data/models/gig_model.dart';
import 'package:canbridge_clean/src/dependency_injection/di.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/location_search_text_field.dart';
import 'package:canbridge_clean/src/presentation/screens/service_detail_flow/service_detail_controller.dart';
import 'package:canbridge_clean/src/presentation/widgets/date.dart';
import 'package:canbridge_clean/src/presentation/widgets/heading.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:intl/intl.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart' as pdf;

import '../../../../../main.dart';
import '../../../../data/models/service_details_response_model.dart';
import '../../../widgets/text_field.dart';

class ContractWidget extends StatefulWidget {
  const ContractWidget({
    super.key,
  });

  @override
  State<ContractWidget> createState() => _ContractWidgetState();
}

class _ContractWidgetState extends State<ContractWidget> {
  ServiceDetailController serviceDetailController = Get.put(
    ServiceDetailController(
      serviceDetailRepo: getIt(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            height: 20,
          ),
          Container(
            padding: EdgeInsets.all(responsivePadding20),
            margin: EdgeInsets.symmetric(
              horizontal: responsivePadding20,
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
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section Title
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.start, // Aligning the items to the left
                  children: [
                    Icon(
                      Icons
                          .calendar_today, // You can change this to any icon you prefer
                      color: ColorConstants()
                          .primaryColor, // Same color as the text for consistency
                    ),
                    const SizedBox(
                        width: 8), // Space between the icon and the text
                    Text(
                      "Order Date Range",
                      style: TextStyle(
                        color: ColorConstants().primaryColor,
                        fontWeight: FontWeight.w700,
                        fontSize: responsiveFontSize20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Section Note
                Text(
                  "Please select the start and completion dates for your order to help us manage the process efficiently.",
                  style: TextStyle(
                    color: ColorConstants().secondaryColor.withOpacity(0.7),
                    fontSize: responsiveFontSize14,
                  ),
                ),
                const SizedBox(height: 20),

                // Date Selection Fields
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildDateSelector(
                      context: context,
                      label: "Start Date",
                      date: serviceDetailController.startDate.value,
                      onDateSelected: (selectedDate) {
                        serviceDetailController.startDate.value =
                            DateFormat('yyyy-MM-dd').format(selectedDate);
                      },
                    ),
                    _buildDateSelector(
                      context: context,
                      label: "Completion Date",
                      date: serviceDetailController.completeDate.value,
                      onDateSelected: (selectedDate) {
                        serviceDetailController.completeDate.value =
                            DateFormat('yyyy-MM-dd').format(selectedDate);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          for (int index = 0;
              index <
                  serviceDetailController.serviceDetailsResponseModel.value
                      .data!.subServices!.length;
              index++)
            /*  if (serviceDetailController.serviceDetailsResponseModel.value.data!
                        .subServices![index].category?.id ==
                    1 &&
                index == 0)*/
            Container(
              padding: EdgeInsets.all(
                responsivePadding20,
              ),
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
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                      mainAxisAlignment: MainAxisAlignment
                          .start, // Aligning the items to the left
                      children: [
                        Icon(
                          Icons.build, // Example service icon
                          color: ColorConstants().primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(),
                          child: HeadingWidget(
                            title: serviceDetailController
                                    .serviceDetailsResponseModel
                                    .value
                                    .data!
                                    .subServices![index]
                                    .title ??
                                "",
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
                      color: ColorConstants().secondaryColor.withOpacity(0.7),
                      fontSize: responsiveFontSize14,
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
                    controller: serviceDetailController.pickUpController[index],
                    onLocationSelected: (locationDetails) {},
                    pickupLocation: true,
                    // focusNode: serviceDetailController.pickUpFocusNode,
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
                    controller:
                        serviceDetailController.dropdownController[index],
                    onLocationSelected: (locationDetails) {},
                    //  focusNode: serviceDetailController.dropOffFocusNode,
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Text(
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
                      serviceDetailController.pickFile();
                    },
                    child: Container(
                      height: 100,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color:
                              ColorConstants().secondaryColor.withOpacity(0.4),
                        ),
                      ),
                      child: Obx(
                        () {
                          final fileName =
                              serviceDetailController.fileName?.value;
                          final filepath =
                              serviceDetailController.selectedFile.value.path;

                          if (fileName == null || fileName.isEmpty) {
                            return Text(
                              "PDFs, images, or Word documents 2",
                              style: TextStyle(
                                color: ColorConstants()
                                    .secondaryColor
                                    .withOpacity(0.4),
                                fontSize: responsiveFontSize12,
                                fontWeight: FontWeight.w400,
                              ),
                            );
                          }

                          if (fileName.endsWith('.pdf')) {
                            return pdf.PDFView(
                              filePath: filepath,
                              enableSwipe: true,
                              swipeHorizontal: true,
                              autoSpacing: false,
                              pageFling: true,
                            );
                          }

                          return Image.file(
                            File(filepath),
                            fit: BoxFit.cover,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(
            height: 20,
          ),
          Container(
            margin: EdgeInsets.only(
              left: responsivePadding20,
              right: responsivePadding20,
            ),
            child: Row(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.description, // Icon related to terms and conditions
                      color: ColorConstants().primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Terms and Conditions",
                      style: TextStyle(
                        color: ColorConstants().primaryColor,
                        fontWeight: FontWeight.w500,
                        fontSize: responsiveFontSize14,
                      ),
                    ),
                  ],
                ),
                const Spacer(),

                /*if (serviceDetailController.termsController.length > 1)
                  SizedBox(
                    width: 10,
                  ),
                if (serviceDetailController.termsController.length > 1)
                  InkWell(
                    onTap: () {
                      serviceDetailController.termsController.removeLast();
                    },
                    child: Container(
                      padding: EdgeInsets.all(
                        responsivePadding5,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color: ColorConstants().primaryColor,
                      ),
                      child: Icon(
                        Icons.remove,
                        color: ColorConstants().white,
                      ),
                    ),
                  ),*/
              ],
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          Container(
              margin: EdgeInsets.only(
                left: responsivePadding20,
                right: responsivePadding20,
              ),
              child: Column(children: [
                // Show the terms progressively, based on visibleCount.
                Column(
                  children: serviceDetailController.termsController
                      .take(serviceDetailController.visibleCount
                          .value) // Show up to `visibleCount` terms.
                      .map((controller) {
                    return Stack(
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 5, bottom: 5),
                          child: TextFieldWidget(
                            hintText: "Terms and Conditions",
                            controller: controller,
                            isPassword: false,
                            validationFunction: (value) {
                              return null;
                            },
                            textInputType: TextInputType.text,
                            textFieldWidth: MediaQuery.of(context).size.width,
                            onValueChange: (value) {},
                            maxLines: 2,
                            borderCircular: 10,
                            icon: const Icon(Icons.password),
                            showIcon: false,
                            isEnabled: true,
                            filledColor: ColorConstants().thirdColor,
                          ),
                        ),
                        Positioned(
                          right: 15,
                          top: 15,
                          child: InkWell(
                            onTap: () {
                              // Delete the specific term at the current index
                              serviceDetailController.termsController.removeAt(
                                  serviceDetailController.termsController
                                      .indexOf(controller));
                              serviceDetailController.activeStep.value--;
                              if (serviceDetailController.visibleCount.value >
                                  serviceDetailController
                                      .termsController.length) {
                                serviceDetailController.visibleCount.value =
                                    serviceDetailController
                                        .termsController.length;
                              }
                            },
                            child: Icon(
                              Icons.delete,
                              color: ColorConstants().primaryColor,
                              size: responsiveFontSize20,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                )
              ])),
          const SizedBox(
            height: 10,
          ),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            InkWell(
              onTap: () {
                if (serviceDetailController.termsController.length <=
                    serviceDetailController.visibleCount.value) {
                  serviceDetailController.termsController.add(
                    TextEditingController(),
                  );
                  serviceDetailController.visibleCount.value++;
                } else {
                  serviceDetailController.visibleCount.value++;
                }
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  vertical: responsivePadding10,
                  horizontal: responsivePadding20,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: ColorConstants().primaryColor,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      (serviceDetailController.termsController.length <=
                              serviceDetailController.visibleCount.value)
                          ? Icons.add
                          : Icons.arrow_forward,
                      color: ColorConstants().white,
                      size: responsiveFontSize16,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      (serviceDetailController.termsController.length <=
                              serviceDetailController.visibleCount.value)
                          ? "Add a New Term and Condition"
                          : "see next",
                      style: TextStyle(
                        color: ColorConstants().white,
                        fontWeight: FontWeight.w500,
                        fontSize: responsiveFontSize14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(
              width: 16,
            )
          ]),
        ],
      );
    });
  }

  Widget _buildDateSelector({
    required BuildContext context,
    required String label,
    required String date,
    required Function(DateTime) onDateSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label for the date field
        Text(
          label,
          style: TextStyle(
            color: ColorConstants().secondaryColor.withOpacity(0.6),
            fontWeight: FontWeight.w500,
            fontSize: responsiveFontSize12,
          ),
        ),
        const SizedBox(height: 5),

        // Date selection widget
        InkWell(
          onTap: () async {
            final DateTime? selectedDate = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (selectedDate != null) {
              onDateSelected(selectedDate);
            }
          },
          child: DateWidget(date: date),
        ),
      ],
    );
  }
}

class ContractWidget1 extends StatefulWidget {
  const ContractWidget1({
    super.key,
  });

  @override
  State<ContractWidget1> createState() => _ContractWidget1State();
}

class _ContractWidget1State extends State<ContractWidget1> {
  ServiceDetailController serviceDetailController = Get.put(
    ServiceDetailController(
      serviceDetailRepo: getIt(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            height: 20,
          ),
          Container(
            padding: EdgeInsets.all(responsivePadding20),
            margin: EdgeInsets.symmetric(
              horizontal: responsivePadding20,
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
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section Title
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.start, // Aligning the items to the left
                  children: [
                    Icon(
                      Icons
                          .calendar_today, // You can change this to any icon you prefer
                      color: ColorConstants()
                          .primaryColor, // Same color as the text for consistency
                    ),
                    const SizedBox(
                        width: 8), // Space between the icon and the text
                    Text(
                      "Order Date Range",
                      style: TextStyle(
                        color: ColorConstants().primaryColor,
                        fontWeight: FontWeight.w700,
                        fontSize: responsiveFontSize20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Section Note
                Text(
                  "Please select the start and completion dates for your order to help us manage the process efficiently.",
                  style: TextStyle(
                    color: ColorConstants().secondaryColor.withOpacity(0.7),
                    fontSize: responsiveFontSize14,
                  ),
                ),
                const SizedBox(height: 20),

                // Date Selection Fields
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildDateSelector(
                      context: context,
                      label: "Start Date",
                      date: serviceDetailController.startDate.value,
                      onDateSelected: (selectedDate) {
                        serviceDetailController.startDate.value =
                            DateFormat('yyyy-MM-dd').format(selectedDate);
                      },
                    ),
                    _buildDateSelector(
                      context: context,
                      label: "Completion Date",
                      date: serviceDetailController.completeDate.value,
                      onDateSelected: (selectedDate) {
                        serviceDetailController.completeDate.value =
                            DateFormat('yyyy-MM-dd').format(selectedDate);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildDateSelector({
    required BuildContext context,
    required String label,
    required String date,
    required Function(DateTime) onDateSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label for the date field
        Text(
          label,
          style: TextStyle(
            color: ColorConstants().secondaryColor.withOpacity(0.6),
            fontWeight: FontWeight.w500,
            fontSize: responsiveFontSize12,
          ),
        ),
        const SizedBox(height: 5),

        // Date selection widget
        InkWell(
          onTap: () async {
            final DateTime? selectedDate = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (selectedDate != null) {
              onDateSelected(selectedDate);
            }
          },
          child: DateWidget(date: date),
        ),
      ],
    );
  }
}

class ContractWidgetservices extends StatefulWidget {
  const ContractWidgetservices({
    super.key,
  });

  @override
  State<ContractWidgetservices> createState() => _ContractWidgetservicesState();
}

class _ContractWidgetservicesState extends State<ContractWidgetservices> {
  ServiceDetailController serviceDetailController = Get.put(
    ServiceDetailController(
      serviceDetailRepo: getIt(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            height: 20,
          ),
          Obx(() {
            final len = serviceDetailController.selectedSubServices.length;
            if (len == 0) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: responsivePadding20),
                child: Text(
                  'No selected services',
                  style: TextStyle(color: Colors.grey),
                ),
              );
            }

            final index = serviceDetailController.currentServiceIndex.value;
            final sub = serviceDetailController.selectedSubServices[index];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: responsivePadding20,
                    right: responsivePadding20,
                    bottom: responsivePadding20,
                  ),
                  child: HeadingWidget(
                    title: 'Fill our necessary information : ',
                    color: ColorConstants().secondaryColor,
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(
                    responsivePadding20,
                  ),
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
                      )
                    ],
                  ),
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
                                title: sub.title ?? "",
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
                          color: ColorConstants().secondaryColor.withOpacity(0.7),
                          fontSize: responsiveFontSize14,
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      // --- (keep the rest of the fields as before but using `index` for controllers/dates) ---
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
                        onTap: () => _selectDate(context, index),
                        child: Container(
                          padding: const EdgeInsets.only(
                              left: 8, top: 8, right: 8, bottom: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey, width: 0.5),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Arrival Date",
                                      style:
                                          TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4.0),
                                    Obx(() {
                                      final selectedDate = serviceDetailController
                                          .selectedDate[index];
                                      return Text(
                                        selectedDate != null
                                            ? "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}"
                                            : "Select a date",
                                        style: const TextStyle(
                                            color: Colors.black54),
                                      );
                                    }),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.date_range,
                                    color: Colors.grey),
                                onPressed: () => _selectDate(context, index),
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
                        onTap: () => _selectTime(context, index),
                        child: Container(
                          padding: const EdgeInsets.only(
                              left: 8, top: 8, right: 8, bottom: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey, width: 0.5),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Arrival time",
                                      style:
                                          TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4.0),
                                    Obx(() {
                                      return Row(
                                        children: [
                                          Text(
                                            serviceDetailController
                                                        .selectedTime[index] !=
                                                    null
                                                ? " ${serviceDetailController.selectedTime[index]?.format(context)}"
                                                : "--:--",
                                            style: TextStyle(
                                              fontSize: responsiveFontSize15,
                                            ),
                                          ),
                                        ],
                                      );
                                    })
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.date_range,
                                    color: Colors.grey),
                                onPressed: () => _selectTime(context, index),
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
                        controller:
                            serviceDetailController.pickUpController[index],
                        onLocationSelected: (locationDetails) {},
                        pickupLocation: true,
                        // focusNode: serviceDetailController.pickUpFocusNode,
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
                        controller:
                            serviceDetailController.dropdownController[index],
                        onLocationSelected: (locationDetails) {},
                        // focusNode: serviceDetailController.dropOffFocusNode,
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Text(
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
                          serviceDetailController.pickFile();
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
                          child: Obx(
                            () {
                              final fileName =
                                  serviceDetailController.fileName?.value;
                              final filepath =
                                  serviceDetailController.selectedFile.value.path;

                              if (fileName == null || fileName.isEmpty) {
                                return Text(
                                  "PDFs, images, or Word documents 2",
                                  style: TextStyle(
                                    color: ColorConstants()
                                        .secondaryColor
                                        .withOpacity(0.4),
                                    fontSize: responsiveFontSize12,
                                    fontWeight: FontWeight.w400,
                                  ),
                                );
                              }

                              if (fileName.endsWith('.pdf')) {
                                return pdf.PDFView(
                                  filePath: filepath,
                                  enableSwipe: true,
                                  swipeHorizontal: true,
                                  autoSpacing: false,
                                  pageFling: true,
                                );
                              }

                              return Image.file(
                                File(filepath),
                                fit: BoxFit.cover,
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Prev / Next controls for selected services
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: responsivePadding20, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton(
                        onPressed: serviceDetailController.currentServiceIndex.value > 0
                            ? () {
                                serviceDetailController.currentServiceIndex.value--;
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: ColorConstants().secondaryColor),
                        child: const Text('Previous service'),
                      ),
                      ElevatedButton(
                        onPressed: serviceDetailController.currentServiceIndex.value <
                                len - 1
                            ? () {
                                serviceDetailController.currentServiceIndex.value++;
                              }
                            : () {
                                // last service -> finalize booking (move to next step)
                                serviceDetailController.activeStep.value++;
                              },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: ColorConstants().primaryColor),
                        child: Text(serviceDetailController.currentServiceIndex.value <
                                len - 1
                            ? 'Next service'
                            : 'Finalise booking'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
          const SizedBox(
            height: 20,
          ),
        ],
      );
    });
  }

  Future<void> _selectDate(BuildContext context, int index) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          serviceDetailController.selectedDate[index] ?? DateTime.now(),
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
      serviceDetailController.updateSelectedDate(picked, index);
    }
  }

  Future<void> _selectTime(BuildContext context, int index) async {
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
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      serviceDetailController.updateSelectedTime(pickedTime, index);
    }
  }
}

class ContractWidgetterms extends StatefulWidget {
  const ContractWidgetterms({
    super.key,
  });

  @override
  State<ContractWidgetterms> createState() => _ContractWidgettermsState();
}

class _ContractWidgettermsState extends State<ContractWidgetterms> {
  ServiceDetailController serviceDetailController = Get.put(
    ServiceDetailController(
      serviceDetailRepo: getIt(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Container(
          margin: EdgeInsets.only(
            left: responsivePadding20,
            right: responsivePadding20,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey, width: 1.0), // Thin border
            borderRadius: BorderRadius.circular(20.0), // Border radius
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 20,
              ),
              Container(
                margin: EdgeInsets.only(
                  left: responsivePadding20,
                  right: responsivePadding20,
                ),
                child: Row(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(
                          Icons
                              .description, // Icon related to terms and conditions
                          color: ColorConstants().primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Terms and Conditions",
                          style: TextStyle(
                            color: ColorConstants().primaryColor,
                            fontWeight: FontWeight.w500,
                            fontSize: responsiveFontSize14,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),

                    /*if (serviceDetailController.termsController.length > 1)
                  SizedBox(
                    width: 10,
                  ),
                if (serviceDetailController.termsController.length > 1)
                  InkWell(
                    onTap: () {
                      serviceDetailController.termsController.removeLast();
                    },
                    child: Container(
                      padding: EdgeInsets.all(
                        responsivePadding5,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color: ColorConstants().primaryColor,
                      ),
                      child: Icon(
                        Icons.remove,
                        color: ColorConstants().white,
                      ),
                    ),
                  ),*/
                  ],
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              Container(
                  margin: EdgeInsets.only(
                    left: responsivePadding20,
                    right: responsivePadding20,
                  ),
                  child: Column(children: [
                    // Show the terms progressively, based on visibleCount.
                    Column(
                      children: serviceDetailController.termsController
                          .take(serviceDetailController.visibleCount
                              .value) // Show up to `visibleCount` terms.
                          .map((controller) {
                        int termIndex = serviceDetailController.termsController
                                .indexOf(controller) +
                            1;
                        return Stack(
                          children: [
                            Container(
                              margin:
                                  const EdgeInsets.only(top: 12, bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Title Row with "Term X" and Check Icon
                                  Row(
                                    children: [
                                      Text(
                                        "Term $termIndex", // Display "Term 1", "Term 2", etc.
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: responsiveFontSize16,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Icon(
                                        Icons.check_circle,
                                        color: ColorConstants()
                                            .primaryColor, // You can customize the color
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),

                                  // TextFieldWidget for the term's text
                                  TextFieldWidget(
                                    hintText: "Terms and Conditions",
                                    controller: controller,
                                    isPassword: false,
                                    validationFunction: (value) {
                                      return null;
                                    },
                                    textInputType: TextInputType.text,
                                    textFieldWidth:
                                        MediaQuery.of(context).size.width,
                                    onValueChange: (value) {},
                                    maxLines: 2,
                                    borderCircular: 10,
                                    icon: const Icon(Icons.password),
                                    showIcon: false,
                                    isEnabled: true,
                                    filledColor: ColorConstants().thirdColor,
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              right: 15,
                              top: 45,
                              child: InkWell(
                                onTap: () {
                                  // Delete the specific term at the current index
                                  serviceDetailController.termsController
                                      .removeAt(serviceDetailController
                                          .termsController
                                          .indexOf(controller));

                                  if (serviceDetailController
                                          .visibleCount.value >
                                      serviceDetailController
                                          .termsController.length) {
                                    serviceDetailController.visibleCount.value =
                                        serviceDetailController
                                            .termsController.length;
                                  }
                                },
                                child: Icon(
                                  Icons.delete,
                                  color: ColorConstants().primaryColor,
                                  size: responsiveFontSize20,
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    )
                  ])),
              const SizedBox(
                height: 10,
              ),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                InkWell(
                  onTap: () {
                    if (serviceDetailController.termsController.length <=
                        serviceDetailController.visibleCount.value) {
                      serviceDetailController.termsController.add(
                        TextEditingController(),
                      );
                      serviceDetailController.visibleCount.value++;
                    } else {
                      serviceDetailController.visibleCount.value++;
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: responsivePadding10,
                      horizontal: responsivePadding20,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: ColorConstants().primaryColor,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          (serviceDetailController.termsController.length <=
                                  serviceDetailController.visibleCount.value)
                              ? Icons.add
                              : Icons.arrow_forward,
                          color: ColorConstants().white,
                          size: responsiveFontSize16,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          (serviceDetailController.termsController.length <=
                                  serviceDetailController.visibleCount.value)
                              ? "Add a New Term and Condition"
                              : "see next",
                          style: TextStyle(
                            color: ColorConstants().white,
                            fontWeight: FontWeight.w500,
                            fontSize: responsiveFontSize14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ]),
              const SizedBox(
                height: 16,
              )
            ],
          ));
    });
  }

  Widget _buildDateSelector({
    required BuildContext context,
    required String label,
    required String date,
    required Function(DateTime) onDateSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label for the date field
        Text(
          label,
          style: TextStyle(
            color: ColorConstants().secondaryColor.withOpacity(0.6),
            fontWeight: FontWeight.w500,
            fontSize: responsiveFontSize12,
          ),
        ),
        const SizedBox(height: 5),

        // Date selection widget
        InkWell(
          onTap: () async {
            final DateTime? selectedDate = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (selectedDate != null) {
              onDateSelected(selectedDate);
            }
          },
          child: DateWidget(date: date),
        ),
      ],
    );
  }
}
