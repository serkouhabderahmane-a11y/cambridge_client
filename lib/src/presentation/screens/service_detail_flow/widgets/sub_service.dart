import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/data/models/all_services_response_model.dart';
import 'package:canbridge_clean/src/data/models/sub_service_model.dart';
import 'package:canbridge_clean/src/presentation/screens/service_detail_flow/service_detail_controller.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:intl/intl.dart';

import '../../../../../main.dart';
import '../../../../data/models/service_details_response_model.dart';
import '../../../../dependency_injection/di.dart';
import '../../home/widgets/location_search_text_field.dart';

class SubServiceWidget extends StatefulWidget {
  SubServiceWidget({
    super.key,
    required this.subService,
    required this.index,
  });

  SubServices subService;
  int index;

  @override
  State<SubServiceWidget> createState() => _SubServiceWidgetState();
}

class _SubServiceWidgetState extends State<SubServiceWidget> {
  final TextEditingController priceController = TextEditingController(
    text: "200",
  );

  final FocusNode pickUpFocusNode = FocusNode();
  final FocusNode dropOffFocusNode = FocusNode();
  final ServiceDetailController serviceDetailController = Get.put(
    ServiceDetailController(
      serviceDetailRepo: getIt(),
    ),
  );

  @override
  void initState() {
    super.initState(); // Always call super first

    // Initialize the selected sub-service states
    if (!serviceDetailController.selectedSubServiceStates
        .containsKey(widget.subService.id)) {
      serviceDetailController
          .selectedSubServiceStates[widget.subService.id ?? 0] = true;
      serviceDetailController.selectedSubServices.add(widget.subService);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      bool isExpanded = serviceDetailController
              .serviceDetailsExpandedStates[widget.subService.id] ??
          false;
      /* DateTime? parsedDate = DateTime.tryParse(
          widget.subService.milestones?[widget.index].createdAt ?? "");
      String formattedCreatedAtDate = parsedDate != null
          ? DateFormat('yyyy-M-d').format(parsedDate)
          : "No Date Available";*/
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.only(left: 20, top: 20, right: 20),
            margin: EdgeInsets.only(
              top: responsivePadding10,
              bottom: responsivePadding10,
              left: responsivePadding20,
              right: responsivePadding20,
            ),
            decoration: BoxDecoration(
              color: serviceDetailController
                          .selectedSubServiceStates[widget.subService.id] ==
                      true
                  ? ColorConstants().grey.withOpacity(0.2)
                  : ColorConstants().white,
              boxShadow: serviceDetailController
                          .selectedSubServiceStates[widget.subService.id] ==
                      true
                  ? []
                  : [
                      BoxShadow(
                        offset: const Offset(0, 0),
                        spreadRadius: 1,
                        blurRadius: 9,
                        color:
                            ColorConstants().secondaryColor.withOpacity(0.25),
                      ),
                    ],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.star, // Replace with your desired icon
                          color: ColorConstants().primaryColor,
                          size: 20, // Icon size
                        ),
                        const SizedBox(
                            width: 4), // Space between the icon and the text
                        Text(
                          widget.subService.title ?? "",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: responsiveFontSize16,
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () {
                        serviceDetailController.toggleSubServiceSelection(
                          widget.subService,
                          !(serviceDetailController.selectedSubServiceStates[
                                  widget.subService.id] ??
                              false),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 6),
                        decoration: BoxDecoration(
                          color:
                              serviceDetailController.selectedSubServiceStates[
                                          widget.subService.id] ??
                                      false
                                  ? ColorConstants().fifthColor.withOpacity(0.1)
                                  // Highlighted background
                                  : Colors.white, // Default background
                          border: Border.all(
                            color: serviceDetailController
                                            .selectedSubServiceStates[
                                        widget.subService.id] ??
                                    false
                                ? ColorConstants().fifthColor // Active border
                                : Colors.grey.shade300, // Inactive border
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              serviceDetailController.selectedSubServiceStates[
                                          widget.subService.id] ??
                                      false
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              size: 12,
                              color: serviceDetailController
                                              .selectedSubServiceStates[
                                          widget.subService.id] ??
                                      false
                                  ? ColorConstants()
                                      .fifthColor // Active icon color
                                  : Colors.grey.shade600, // Inactive icon color
                            ),
                            const SizedBox(width: 8),
                            Text(
                              serviceDetailController.selectedSubServiceStates[
                                          widget.subService.id] ??
                                      false
                                  ? "Selected"
                                  : "Deselected",
                              style: TextStyle(
                                fontSize: responsiveFontSize11,
                                fontWeight: FontWeight.w600,
                                color: serviceDetailController
                                                .selectedSubServiceStates[
                                            widget.subService.id] ??
                                        false
                                    ? ColorConstants()
                                        .fifthColor // Active text color
                                    : Colors
                                        .grey.shade600, // Inactive text color
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    /* Checkbox(
                      isError: true,
                      tristate: false,
                      value: serviceDetailController
                              .selectedSubServiceStates[widget.subService.id] ??
                          false,
                      onChanged: (bool? value) {
                        serviceDetailController.toggleSubServiceSelection(
                          widget.subService,
                          value ?? false,
                        );
                      },
                    ),*/
                  ],
                ),
                /*const SizedBox(
                  height: 10,
                ),*/
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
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
                        /*  if (widget.subService.category?.id == 1)
                          Text(
                            "${widget.subService.price ?? ""} per km",
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: responsiveFontSize13,
                              color: ColorConstants().fifthColor,
                            ),
                          ),
                        if (widget.subService.category?.id != 1)
                          Text(
                            widget.subService.price ?? "",
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: responsiveFontSize13,
                              color: ColorConstants().fifthColor,
                            ),
                          ),*/
                      ],
                    ),
                    /* Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Number of milestones",
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: responsiveFontSize13,
                            color: ColorConstants().secondaryColor,
                          ),
                        ),
                        Text(
                          widget.subService.milestones?.length.toString() ??
                              "0",
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: responsiveFontSize13,
                            color: ColorConstants().fifthColor,
                          ),
                        ),
                      ],
                    ),*/
                  ],
                ),
                if (isExpanded)
                  const SizedBox(
                    height: 10,
                  ),
                if (isExpanded)
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    child: Text(
                      widget.subService.description ?? "",
                      style: TextStyle(
                        fontSize: responsiveFontSize12,
                        fontWeight: FontWeight.w400,
                        color: ColorConstants().secondaryColor.withOpacity(0.6),
                      ),
                    ),
                  ),
                if (isExpanded)
                  const SizedBox(
                    height: 20,
                  ),
                if (isExpanded)
                  Text(
                    "Milestones :",
                    style: TextStyle(
                      color: ColorConstants().primaryColor,
                      fontWeight: FontWeight.w500,
                      fontSize: responsiveFontSize16,
                    ),
                  ),
                if (isExpanded)
                  const SizedBox(
                    height: 10,
                  ),
                /*  if (isExpanded)
                  Container(
                    height: (widget.subService.milestones?.length ?? 0) * 25,
                    padding: const EdgeInsets.only(left: 20),
                    child: ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: widget.subService.milestones?.length ?? 0,
                        separatorBuilder: (context, index) => const SizedBox(
                              height: 7,
                            ),
                        itemBuilder: (context, index) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        color: ColorConstants()
                                            .primaryColor, // Step color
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
                                    Text(
                                      widget.subService.milestones?[index]
                                              .title ??
                                          "",
                                      style: TextStyle(
                                        color: ColorConstants().secondaryColor,
                                        fontWeight: FontWeight.w500,
                                        fontSize: responsiveFontSize14,
                                      ),
                                    )
                                  ]),
                            ],
                          );
                        }),
                  ),*/
                if ((widget.subService.category ?? 0) == 1 && isExpanded)
                  const SizedBox(
                    height: 20,
                  ),
                if ((widget.subService.category ?? 0) == 1 && isExpanded)
                  Text(
                    "Pick Up",
                    style: TextStyle(
                      fontSize: responsiveFontSize14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                if ((widget.subService.category ?? 0) == 1 && isExpanded)
                  LocationSearchTextFieldWidget(
                    controller: serviceDetailController.pickUpController[0],
                    pickupLocation: true,
                    focusNode: pickUpFocusNode,
                    onLocationSelected: (locationDetails) {},
                  ),
                if ((widget.subService.category ?? 0) == 1 && isExpanded)
                  const SizedBox(
                    height: 10,
                  ),
                if ((widget.subService.category ?? 0) == 1 && isExpanded)
                  Text(
                    "Dropdown",
                    style: TextStyle(
                      fontSize: responsiveFontSize14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                if ((widget.subService.category ?? 0) == 1 && isExpanded)
                  LocationSearchTextFieldWidget(
                    controller: serviceDetailController.dropdownController[0],
                    focusNode: dropOffFocusNode,
                    onLocationSelected: (locationDetails) {},
                  ),
                Center(
                  child: IconButton(
                    onPressed: () {
                      bool currentExpandedState =
                          serviceDetailController.serviceDetailsExpandedStates[
                                  widget.subService.id] ??
                              false;
                      serviceDetailController.serviceDetailsExpandedStates[
                          widget.subService.id ?? 0] = !currentExpandedState;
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
                // Navigation controls for multi-service flow
                Obx(() {
                  final len = serviceDetailController.selectedSubServices.length;
                  final idx = serviceDetailController.currentServiceIndex.value;
                  if (len <= 1) return const SizedBox.shrink();
                  if (!(serviceDetailController.activeStep.value == 1 ||
                      serviceDetailController.activeStep.value == 2 ||
                      serviceDetailController.activeStep.value == 3)) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: responsivePadding20, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton(
                          onPressed: idx > 0
                              ? () {
                                  serviceDetailController.currentServiceIndex.value--;
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: ColorConstants().secondaryColor),
                          child: const Text('Previous service'),
                        ),
                        ElevatedButton(
                          onPressed: idx < len - 1
                              ? () {
                                  serviceDetailController.currentServiceIndex.value++;
                                }
                              : () {
                                  serviceDetailController.activeStep.value++;
                                },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: ColorConstants().primaryColor),
                          child: Text(idx < len - 1 ? 'Next service' : 'Finalise booking'),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      );
    });
  }
}
