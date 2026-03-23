import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/data/models/order_detail_response_model.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/order_history_controller.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:intl/intl.dart';

import '../../../../../main.dart';
import '../../../../dependency_injection/di.dart';
import '../../home/widgets/location_search_text_field.dart';

class NegotiatingSubServiceWidget extends StatefulWidget {
  NegotiatingSubServiceWidget({
    super.key,
    required this.subService,
    required this.index,
  });

  OrderDetailSubServices subService;
  int index;

  @override
  State<NegotiatingSubServiceWidget> createState() =>
      _NegotiatingSubServiceWidgetState();
}

class _NegotiatingSubServiceWidgetState
    extends State<NegotiatingSubServiceWidget> {
  final FocusNode pickUpFocusNode = FocusNode();
  final FocusNode dropOffFocusNode = FocusNode();

  final OrderHistoryController orderHistoryController = Get.put(
    OrderHistoryController(
      ordersRepo: getIt(),
    ),
  );

  @override
  void initState() {
    super.initState(); // Always call super first

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!orderHistoryController.orderDetailsSelectedSubServiceStates
          .containsKey(widget.subService.id)) {
        orderHistoryController.orderDetailsSelectedSubServiceStates[
            widget.subService.id ?? 0] = true;
        orderHistoryController.orderDetailsSelectedSubServices
            .add(widget.subService);
      }
      if (widget.index == 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          orderHistoryController.getPickUpController(widget.index).text =
              widget.subService.pickupAddress ?? "";
          orderHistoryController.getDropdownController(widget.index).text =
              widget.subService.dropoffAddress ?? "";
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      bool isExpanded = orderHistoryController
              .serviceDetailsExpandedStates[widget.subService.id] ??
          false;
      DateTime? parsedDate =
          DateTime.tryParse(widget.subService.milestones.last.createdAt ?? "");
      String formattedCreatedAtDate = parsedDate != null
          ? DateFormat('yyyy-M-d').format(parsedDate)
          : "No Date Available";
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
              color:
                  orderHistoryController.orderDetailsSelectedSubServiceStates[
                              widget.subService.id] ==
                          true
                      ? ColorConstants().grey.withOpacity(0.2)
                      : ColorConstants().white,
              boxShadow: orderHistoryController
                              .orderDetailsSelectedSubServiceStates[
                          widget.subService.id] ==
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
                        orderHistoryController.toggleSubServiceSelection(
                          widget.subService,
                          orderHistoryController
                                      .orderDetailsSelectedSubServiceStates[
                                  widget.subService.id] ??
                              false,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 6),
                        decoration: BoxDecoration(
                          color: orderHistoryController
                                          .orderDetailsSelectedSubServiceStates[
                                      widget.subService.id] ??
                                  false
                              ? ColorConstants().fifthColor.withOpacity(0.1)
                              // Highlighted background
                              : Colors.white, // Default background
                          border: Border.all(
                            color: orderHistoryController
                                            .orderDetailsSelectedSubServiceStates[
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
                              orderHistoryController
                                              .orderDetailsSelectedSubServiceStates[
                                          widget.subService.id] ??
                                      false
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              size: 12,
                              color: orderHistoryController
                                              .orderDetailsSelectedSubServiceStates[
                                          widget.subService.id] ??
                                      false
                                  ? ColorConstants()
                                      .fifthColor // Active icon color
                                  : Colors.grey.shade600, // Inactive icon color
                            ),
                            const SizedBox(width: 8),
                            Text(
                              orderHistoryController
                                              .orderDetailsSelectedSubServiceStates[
                                          widget.subService.id] ??
                                      false
                                  ? "Selected"
                                  : "Deselected",
                              style: TextStyle(
                                fontSize: responsiveFontSize11,
                                fontWeight: FontWeight.w600,
                                color: orderHistoryController
                                                .orderDetailsSelectedSubServiceStates[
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

                        Text(
                          widget.subService.price ?? "",
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: responsiveFontSize13,
                            color: ColorConstants().fifthColor,
                          ),
                        ),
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
                if (isExpanded)
                  Container(
                    height: (widget.subService.milestones.length ?? 0) * 25,
                    padding: const EdgeInsets.only(left: 20),
                    child: ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: widget.subService.milestones.length ?? 0,
                        separatorBuilder: (context, index) => const SizedBox(
                              height: 7,
                            ),
                        itemBuilder: (context, index) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.subService.milestones[index].title ?? "",
                                style: TextStyle(
                                  color: ColorConstants().secondaryColor,
                                  fontWeight: FontWeight.w500,
                                  fontSize: responsiveFontSize14,
                                ),
                              ),
                              /*  Text(
                                "Completed Date: $formattedCreatedAtDate",
                                style: TextStyle(
                                  color: ColorConstants().secondaryColor,
                                  fontWeight: FontWeight.w500,
                                  fontSize: responsiveFontSize14,
                                ),
                              ),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: ColorConstants().fifthColor,
                                    ),
                                    child: Icon(
                                      Icons.check,
                                      color: ColorConstants().white,
                                      size: 15,
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "Done",
                                    style: TextStyle(
                                      fontSize: responsiveFontSize14,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  )
                                ],
                              ),*/
                            ],
                          );
                        }),
                  ),
                /* if ((widget.subService.category ?? 0) == 1 && isExpanded)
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
                    controller: serviceDetailController.pickUpController,
                    pickupLocation: true,
                    focusNode: pickUpFocusNode,
                    onLocationSelected: (locationDetails) {
                      serviceDetailController
                              .pickUpLocationDetailsList[widget.index] =
                          locationDetails;
                    },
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
                    controller: serviceDetailController.dropdownController,
                    focusNode: dropOffFocusNode,
                    onLocationSelected: (locationDetails) {
                      serviceDetailController
                              .dropLocationDetailsList[widget.index] =
                          locationDetails;
                    },
                  ),*/
                Center(
                  child: IconButton(
                    onPressed: () {
                      bool currentExpandedState =
                          orderHistoryController.serviceDetailsExpandedStates[
                                  widget.subService.id] ??
                              false;
                      orderHistoryController.serviceDetailsExpandedStates[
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
              ],
            ),
          ),
        ],
      );
    });
  }
}

//   @override
//   void initState() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!orderHistoryController.orderDetailsSelectedSubServiceStates
//           .containsKey(widget.subService.id)) {
//         orderHistoryController.orderDetailsSelectedSubServiceStates[
//             widget.subService.id ?? 0] = true;
//         orderHistoryController.orderDetailsSelectedSubServices
//             .add(widget.subService);
//       }
//       if (widget.index == 0) {
//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           orderHistoryController.getPickUpController(widget.index).text =
//               widget.subService.pickupAddress ?? "";
//           orderHistoryController.getDropdownController(widget.index).text =
//               widget.subService.dropoffAddress ?? "";
//         });
//       }
//     });
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     bool isExpanded =
//         orderHistoryController.expandedStates[widget.subService.id] ?? false;
//     DateTime? parsedDate =
//         DateTime.tryParse(widget.subService.milestones.last.createdAt ?? "");
//     String formattedCreatedAtDate = parsedDate != null
//         ? DateFormat('yyyy-M-d').format(parsedDate)
//         : "No Date Available";

//     return Obx(
//       () {
//         return Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.only(left: 20, top: 20, right: 20),
//               margin: EdgeInsets.only(
//                 top: responsivePadding10,
//                 bottom: responsivePadding10,
//                 left: responsivePadding20,
//                 right: responsivePadding20,
//               ),
//               decoration: BoxDecoration(
//                 color:
//                     orderHistoryController.orderDetailsSelectedSubServiceStates[
//                                 widget.subService.id] ==
//                             true
//                         ? ColorConstants().grey.withOpacity(0.2)
//                         : ColorConstants().white,
//                 boxShadow: orderHistoryController
//                                 .orderDetailsSelectedSubServiceStates[
//                             widget.subService.id] ==
//                         true
//                     ? []
//                     : [
//                         BoxShadow(
//                           offset: const Offset(0, 0),
//                           spreadRadius: 1,
//                           blurRadius: 9,
//                           color:
//                               ColorConstants().secondaryColor.withOpacity(0.25),
//                         ),
//                       ],
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         widget.subService.title ?? "",
//                         style: TextStyle(
//                           fontWeight: FontWeight.w600,
//                           fontSize: responsiveFontSize14,
//                         ),
//                       ),
//                       Checkbox(
//                         isError: true,
//                         tristate: false,
//                         value: orderHistoryController
//                                     .orderDetailsSelectedSubServiceStates[
//                                 widget.subService.id] ??
//                             false,
//                         onChanged: (bool? value) {
//                           orderHistoryController.toggleSubServiceSelection(
//                             widget.subService,
//                             value ?? false,
//                           );
//                         },
//                       ),
//                     ],
//                   ),
//                   const SizedBox(
//                     height: 10,
//                   ),
//                   Row(
//                     children: [
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             "Price",
//                             style: TextStyle(
//                               fontWeight: FontWeight.w500,
//                               fontSize: responsiveFontSize13,
//                               color: ColorConstants().secondaryColor,
//                             ),
//                           ),
//                           Text(
//                             widget.subService.price ?? "",
//                             style: TextStyle(
//                               fontWeight: FontWeight.w500,
//                               fontSize: responsiveFontSize13,
//                               color: ColorConstants().fifthColor,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const Spacer(),
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             "Deadline",
//                             style: TextStyle(
//                               fontWeight: FontWeight.w500,
//                               fontSize: responsiveFontSize13,
//                               color: ColorConstants().secondaryColor,
//                             ),
//                           ),
//                           Text(
//                             "",
//                             style: TextStyle(
//                               fontWeight: FontWeight.w500,
//                               fontSize: responsiveFontSize13,
//                               color: ColorConstants().fifthColor,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const Spacer(),
//                     ],
//                   ),
//                   const SizedBox(
//                     height: 10,
//                   ),
//                   Container(
//                     margin: const EdgeInsets.only(top: 5),
//                     child: Text(
//                       widget.subService.description ?? "",
//                       style: TextStyle(
//                         fontSize: responsiveFontSize12,
//                         fontWeight: FontWeight.w400,
//                         color: ColorConstants().secondaryColor.withOpacity(0.6),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(
//                     height: 10,
//                   ),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       InkWell(
//                         onTap: () {
//                           bool currentExpandedState = orderHistoryController
//                                   .expandedStates[widget.subService.id] ??
//                               false;
//                           orderHistoryController
//                                   .expandedStates[widget.subService.id ?? 0] =
//                               !currentExpandedState;
//                         },
//                         child: Text(
//                           isExpanded ? "Hide Details" : "See Details",
//                           style: TextStyle(
//                             color: ColorConstants().primaryColor,
//                             fontSize: responsiveFontSize12,
//                             decoration: TextDecoration.underline,
//                             decorationColor: ColorConstants().primaryColor,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   if (isExpanded)
//                     const SizedBox(
//                       height: 10,
//                     ),
//                   if (isExpanded)
//                     SizedBox(
//                       height: 100,
//                       child: ListView.separated(
//                         physics: const BouncingScrollPhysics(),
//                         shrinkWrap: true,
//                         itemCount: widget.subService.milestones!.length,
//                         separatorBuilder: (context, index) => SizedBox(
//                           height: 7,
//                         ),
//                         itemBuilder: (context, index) => Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               widget.subService.milestones?[index].title ?? "",
//                               style: TextStyle(
//                                 color: ColorConstants().primaryColor,
//                                 fontWeight: FontWeight.w500,
//                                 fontSize: responsiveFontSize14,
//                               ),
//                             ),
//                             Text(
//                               "Completed Date: $formattedCreatedAtDate",
//                               style: TextStyle(
//                                 color: ColorConstants().secondaryColor,
//                                 fontWeight: FontWeight.w500,
//                                 fontSize: responsiveFontSize14,
//                               ),
//                             ),
//                             Row(
//                               children: [
//                                 Container(
//                                   padding: const EdgeInsets.all(5),
//                                   decoration: BoxDecoration(
//                                     shape: BoxShape.circle,
//                                     color: ColorConstants().fifthColor,
//                                   ),
//                                   child: Icon(
//                                     widget.subService.milestones?[index]
//                                                 .status ==
//                                             "pending"
//                                         ? Icons.pending
//                                         : Icons.check,
//                                     color: ColorConstants().white,
//                                     size: 15,
//                                   ),
//                                 ),
//                                 const SizedBox(
//                                   width: 10,
//                                 ),
//                                 Text(
//                                   widget.subService.milestones?[index].status ??
//                                       "",
//                                   style: TextStyle(
//                                     fontSize: responsiveFontSize14,
//                                     fontWeight: FontWeight.w400,
//                                   ),
//                                 )
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   if (widget.index == 0)
//                     const SizedBox(
//                       height: 20,
//                     ),
//                   if (widget.index == 0)
//                     Text(
//                       "Pick Up",
//                       style: TextStyle(
//                         fontSize: responsiveFontSize14,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   if (widget.index == 0)
//                     LocationSearchTextFieldWidget(
//                       controller: orderHistoryController
//                           .getPickUpController(widget.index),
//                       onLocationSelected: (locationDetails) {
//                         orderHistoryController
//                                 .pickUpLocationDetailsList[widget.index] =
//                             locationDetails;
//                       },
//                       pickupLocation: true,
//                       focusNode: pickUpFocusNode,
//                     ),
//                   if (widget.index == 0)
//                     Text(
//                       "Dropdown",
//                       style: TextStyle(
//                         fontSize: responsiveFontSize14,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   if (widget.index == 0)
//                     LocationSearchTextFieldWidget(
//                       controller: orderHistoryController
//                           .getDropdownController(widget.index),
//                       onLocationSelected: (locationDetails) {
//                         orderHistoryController
//                                 .dropLocationDetailsList[widget.index] =
//                             locationDetails;
//                       },
//                       focusNode: dropOffFocusNode,
//                     ),
//                 ],
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
