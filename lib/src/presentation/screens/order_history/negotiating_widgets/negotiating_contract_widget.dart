import 'dart:io';

import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/data/models/order_detail_response_model.dart';
import 'package:canbridge_clean/src/presentation/screens/contract/widgets/date.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/location_search_text_field.dart';
import 'package:canbridge_clean/src/presentation/widgets/heading.dart';
import 'package:canbridge_clean/src/presentation/widgets/text_field.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../dependency_injection/di.dart';
import '../order_history_controller.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart' as pdf;

class NegotiatingContractWidget extends StatefulWidget {
  const NegotiatingContractWidget({super.key});

  @override
  _NegotiatingContractWidgetState createState() =>
      _NegotiatingContractWidgetState();
}

class _NegotiatingContractWidgetState extends State<NegotiatingContractWidget> {
  final OrderHistoryController controller = Get.put(
    OrderHistoryController(
      ordersRepo: getIt(),
    ),
  );

  @override
  void dispose() {
    controller.selectedFile.value = File('');

    super.dispose();
  }

  @override
  void initState() {
    controller.startDate.value =
        controller.orderDetailResponseModel.value.startDate ?? "";
    controller.completeDate.value =
        controller.orderDetailResponseModel.value.endDate ?? "";
    if (controller.negotiatingTermsController.isEmpty) {
      // Loop through the list of terms and conditions and add each one to the controller
      for (TermsAndCondition term
          in controller.orderDetailResponseModel.value.termsAndConditions ??
              []) {
        controller.negotiatingTermsController.add(
          TextEditingController(
            text: term.description,
          ),
        );
      }
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(
          height: 20,
        ),
        Container(
          padding: EdgeInsets.all(
            responsivePadding20,
          ),
          margin: EdgeInsets.only(
            left: responsivePadding20,
            right: responsivePadding20,
          ),
          decoration: BoxDecoration(
              color: ColorConstants().white,
              borderRadius: BorderRadius.circular(5),
              boxShadow: [
                BoxShadow(
                    color: ColorConstants().secondaryColor.withOpacity(0.25),
                    offset: const Offset(0, 0),
                    blurRadius: 9,
                    spreadRadius: 1)
              ]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Date",
                style: TextStyle(
                  color: ColorConstants().secondaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: responsiveFontSize18,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Start Date",
                        style: TextStyle(
                          color:
                              ColorConstants().secondaryColor.withOpacity(0.5),
                          fontSize: responsiveFontSize12,
                        ),
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Obx(() {
                        return InkWell(
                          onTap: () async {
                            final DateTime selectedStartDate =
                                await showDatePicker(
                                      context: context,
                                      initialDate: DateTime.tryParse(
                                        controller.startDate.value,
                                      ),
                                      firstDate: DateTime(2000),
                                      lastDate: DateTime(2100),
                                    ) ??
                                    DateTime.now();
                            controller.startDate.value =
                                DateFormat('yyyy-MM-dd')
                                    .format(selectedStartDate);
                          },
                          child: DateWidget(
                            date: DateFormat('yyyy-MM-dd').format(
                              DateTime.tryParse(
                                    controller.startDate.value,
                                  ) ??
                                  DateTime.now(),
                            ),
                          ),
                        );
                      })
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Completion Date",
                        style: TextStyle(
                          color:
                              ColorConstants().secondaryColor.withOpacity(0.5),
                          fontSize: responsiveFontSize12,
                        ),
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Obx(() {
                        return InkWell(
                          onTap: () async {
                            final DateTime endDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.tryParse(
                                    controller.completeDate.value,
                                  ),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2100),
                                ) ??
                                DateTime.now();
                            controller.completeDate.value =
                                DateFormat('yyyy-MM-dd').format(endDate);
                          },
                          child: DateWidget(
                            date: DateFormat('yyyy-MM-dd').format(
                              DateTime.tryParse(
                                    controller.completeDate.value,
                                  ) ??
                                  DateTime.now(),
                            ),
                          ),
                        );
                      })
                    ],
                  )
                ],
              )
            ],
          ),
        ),
        const SizedBox(
          height: 20,
        ),
        InkWell(
          onTap: () {
            controller.pickFile();
          },
          child: Container(
            padding: EdgeInsets.all(responsivePadding20),
            margin: EdgeInsets.only(
              left: responsivePadding20,
              right: responsivePadding20,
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
                Text(
                  "Proof",
                  style: TextStyle(
                    color: ColorConstants().secondaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: responsiveFontSize18,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),

                Obx(
                  () {
                    var proof = controller.orderDetailResponseModel.value.proof;
                    var selectedFilePath = controller.selectedFile.value.path;
                    var termsAndConditions = controller
                        .orderDetailResponseModel.value.termsAndConditions;
                    var startDate =
                        controller.orderDetailResponseModel.value.startDate;

                    // Check if proof is an empty or short string for a better conditional check
                    bool isProofEmpty =
                        proof == null || proof.toString().isEmpty;

                    // Start building the widget tree
                    return Container(
                      height: 200,
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 10),
                      child: (selectedFilePath.length) > 1
                          ? selectedFilePath.endsWith('.pdf')
                              // If the selected file is a PDF, display the PDF viewer
                              ? pdf.PDFView(
                                  filePath: selectedFilePath,
                                  enableSwipe: true,
                                  swipeHorizontal: true,
                                  autoSpacing: false,
                                  pageFling: true,
                                )
                              // If not a PDF, display the image
                              : Image.file(
                                  controller.selectedFile.value,
                                  fit: BoxFit.cover,
                                )
                          // If no selected file, show proof as a PDF or image URL
                          : proof.toString().length > 5
                              ? proof.toString().endsWith('.pdf')
                                  ? pdf.PDFView(
                                      filePath: proof.toString(),
                                      enableSwipe: true,
                                      swipeHorizontal: true,
                                      autoSpacing: false,
                                      pageFling: true,
                                    )
                                  // Show image if proof is not a PDF
                                  : Image.network(
                                      proof.toString(),
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              Image.asset(
                                        'assets/images/no-record-found.png',
                                        fit: BoxFit.cover,
                                      ),
                                    )
                              // If proof exists and is valid, print the details
                              : Text(
                                  "No file or proof available.",
                                  style: TextStyle(
                                    color: ColorConstants().secondaryColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: responsiveFontSize18,
                                  ),
                                ),
                    );
                  },
                ),

                // Container(
                //   height: 100,
                //   alignment: Alignment.center,
                //   decoration: BoxDecoration(
                //     borderRadius: BorderRadius.circular(10),
                //     border: Border.all(
                //       color: ColorConstants().secondaryColor.withOpacity(0.4),
                //     ),
                //   ),
                //   child: Text(
                //     "PDFs, images, or Word documents",
                //     style: TextStyle(
                //       color: ColorConstants().secondaryColor.withOpacity(0.4),
                //       fontSize: responsiveFontSize12,
                //       fontWeight: FontWeight.w400,
                //     ),
                //   ),
                // ),
              ],
            ),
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
              Text(
                "Terms and Conditions",
                style: TextStyle(
                    color: ColorConstants().primaryColor,
                    fontWeight: FontWeight.w500,
                    fontSize: responsiveFontSize14),
              ),
              const Spacer(),
              InkWell(
                onTap: () {
                  controller.negotiatingTermsController.add(
                    TextEditingController(),
                  );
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
                    Icons.add,
                    color: ColorConstants().white,
                  ),
                ),
              ),
              if (controller.negotiatingTermsController.length > 1)
                const SizedBox(
                  width: 10,
                ),
              if (controller.negotiatingTermsController.length > 1)
                InkWell(
                  onTap: () {
                    controller.negotiatingTermsController.removeLast();
                    // setState(() {});
                  },
                  child: Container(
                    padding: EdgeInsets.all(responsivePadding5),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color: ColorConstants().primaryColor),
                    child: Icon(
                      Icons.remove,
                      color: ColorConstants().white,
                    ),
                  ),
                ),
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
          child: Column(
            children: controller.negotiatingTermsController
                .map(
                  (controller) => Container(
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
                )
                .toList(),
            //   children: [
            //
            //   ],
          ),
        ),
      ],
    );
  }
}

/*
class NegociatingContractWidget1 extends StatefulWidget {
  NegociatingContractWidget1({
    super.key,
  });

  @override
  State<NegociatingContractWidget1> createState() =>
      _NegociatingContractWidget1State();
}

class _NegociatingContractWidget1State
    extends State<NegociatingContractWidget1> {
  final OrderHistoryController controller = Get.put(
    OrderHistoryController(
      ordersRepo: getIt(),
    ),
  );
  @override
  void dispose() {
    controller.selectedFile.value = File('');

    super.dispose();
  }

  @override
  void initState() {
    controller.startDate.value =
        controller.orderDetailResponseModel.value.startDate ?? "";
    controller.completeDate.value =
        controller.orderDetailResponseModel.value.endDate ?? "";
    if (controller.negotiatingTermsController.isEmpty &&
        controller.orderDetailResponseModel.value.termsAndConditions != null) {
      // Loop through the list of terms and conditions and add each one to the controller
      for (TermsAndCondition term
          in controller.orderDetailResponseModel.value.termsAndConditions ??
              []) {
        controller.negotiatingTermsController.add(
          TextEditingController(
            text: term.description,
          ),
        );
      }
    }
    super.initState();
  }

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
                  offset: Offset(0, 0),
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
                    SizedBox(width: 8), // Space between the icon and the text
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
                      date: controller.startDate.value,
                      onDateSelected: (selectedDate) {
                        controller.startDate.value =
                            DateFormat('yyyy-MM-dd').format(selectedDate);
                      },
                    ),
                    _buildDateSelector(
                      context: context,
                      label: "Completion Date",
                      date: controller.completeDate.value,
                      onDateSelected: (selectedDate) {
                        controller.completeDate.value =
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
*/
class NegociatingContractWidgetservices extends StatefulWidget {
  const NegociatingContractWidgetservices({
    super.key,
  });

  @override
  State<NegociatingContractWidgetservices> createState() =>
      _NegociatingContractWidgetservicesState();
}

class _NegociatingContractWidgetservicesState
    extends State<NegociatingContractWidgetservices> {
  final OrderHistoryController controller = Get.put(
    OrderHistoryController(
      ordersRepo: getIt(),
    ),
  );
  @override
  void dispose() {
    controller.selectedFile.value = File('');

    super.dispose();
  }

  @override
  void initState() {
    controller.startDate.value =
        controller.orderDetailResponseModel.value.startDate ?? "";
    controller.completeDate.value =
        controller.orderDetailResponseModel.value.endDate ?? "";
    if (controller.negotiatingTermsController.isEmpty) {
      // Loop through the list of terms and conditions and add each one to the controller
      for (TermsAndCondition term
          in controller.orderDetailResponseModel.value.termsAndConditions ??
              []) {
        controller.negotiatingTermsController.add(
          TextEditingController(
            text: term.description,
          ),
        );
      }
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            height: 20,
          ),
          for (int index = 0;
              index <
                  controller.orderDetailResponseModel.value.subServices!.length;
              index++)
            if (controller.orderDetailResponseModel.value.subServices![index]
                    .category?.id ==
                1)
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
                              title: controller.orderDetailResponseModel.value
                                      .subServices![index].title ??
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
                                    final selectedDate =
                                        controller.selectedDate.value;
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
                                          controller.selectedTime.value != null
                                              ? " ${controller.selectedTime.value!.format(context)}"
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
                      controller: controller.pickUpController,
                      onLocationSelected: (locationDetails) {},
                      pickupLocation: true,
                      focusNode: controller.pickUpFocusNode,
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
                      controller: controller.dropdownController,
                      onLocationSelected: (locationDetails) {},
                      focusNode: controller.dropOffFocusNode,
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
                        controller.pickFile();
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
                            final fileName = controller.fileName?.value;
                            final filepath = controller.selectedFile.value.path;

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
        ],
      );
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: controller.selectedDate.value ?? DateTime.now(),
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
      controller.updateSelectedDate(picked);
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
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      controller.updateSelectedTime(pickedTime);
    }
  }
}

class NegotiatingContractWidgetTerms extends StatefulWidget {
  final List<TermsAndCondition> terms;

  const NegotiatingContractWidgetTerms({
    super.key,
    required this.terms,
  });

  @override
  State<NegotiatingContractWidgetTerms> createState() =>
      _NegotiatingContractWidgetTermsState();
}

class _NegotiatingContractWidgetTermsState
    extends State<NegotiatingContractWidgetTerms> {
  List<TextEditingController> negotiatingTermsController = [];
  int visibleCount = 1;

  @override
  void initState() {
    super.initState();

    if (widget.terms.isNotEmpty) {
      for (TermsAndCondition term in widget.terms) {
        negotiatingTermsController.add(
          TextEditingController(text: term.description),
        );
      }
    }
  }

  @override
  void dispose() {
    // Dispose controllers to free up memory
    for (var controller in negotiatingTermsController) {
      controller.dispose();
    }
    super.dispose();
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
                      title: "Edit terms and coditions",
                      color: ColorConstants().secondaryColor,
                    ),
                    /* InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: EdgeInsets.all(responsivePadding10),
                        decoration: BoxDecoration(
                          color: ColorConstants().secondaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.support_agent_outlined,

                          color: Colors.white, // White icon color
                        ),
                      ),
                    )*/
                    const SizedBox()
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                margin: EdgeInsets.symmetric(horizontal: responsivePadding20),
                child: Row(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.description,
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
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                margin: EdgeInsets.symmetric(horizontal: responsivePadding20),
                child: Column(
                  children: List.generate(
                    negotiatingTermsController.length,
                    (index) {
                      int termIndex = index + 1;
                      return Stack(
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 12, bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      "Term $termIndex",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: responsiveFontSize16,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Icon(
                                      Icons.check_circle,
                                      color: ColorConstants().primaryColor,
                                      size: 20,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                TextFieldWidget(
                                  hintText: "Terms and Conditions",
                                  controller: negotiatingTermsController[index],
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
                                setState(() {
                                  negotiatingTermsController.removeAt(index);
                                  if (visibleCount >
                                      negotiatingTermsController.length) {
                                    visibleCount =
                                        negotiatingTermsController.length;
                                  }
                                });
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
                    },
                  ),
                ),
              ),
              const SizedBox(height: 10),
              /* Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                InkWell(
                  onTap: () {
                    setState(() {
                      if (negotiatingTermsController.length <= visibleCount) {
                        negotiatingTermsController.add(TextEditingController());
                        visibleCount++;
                      } else {
                        visibleCount++;
                      }
                    });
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
                          (negotiatingTermsController.length <= visibleCount)
                              ? Icons.add
                              : Icons.arrow_forward,
                          color: ColorConstants().white,
                          size: responsiveFontSize16,
                        ),
                        SizedBox(width: 10),
                        Text(
                          (negotiatingTermsController.length <= visibleCount)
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
              ]),*/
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
                      Icon(Icons.update, color: Colors.white), // White icon
                      SizedBox(width: 8),
                      Text(
                        'Update',
                        style: TextStyle(color: Colors.white), // White text
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        )));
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
        Text(
          label,
          style: TextStyle(
            color: ColorConstants().secondaryColor.withOpacity(0.6),
            fontWeight: FontWeight.w500,
            fontSize: responsiveFontSize12,
          ),
        ),
        const SizedBox(height: 5),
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
