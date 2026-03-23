import 'package:canbridge_clean/src/data/models/all_orders_response_model.dart';
import 'package:canbridge_clean/src/data/models/all_services_response_model.dart';
import 'package:canbridge_clean/src/dependency_injection/di.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/negotiating_order_details_screen.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/order_history_controller.dart';
import 'package:canbridge_clean/src/presentation/screens/travel_service/travel_service.dart';
import 'package:canbridge_clean/src/presentation/widgets/full_screen_loader.dart';
import 'package:canbridge_clean/src/presentation/widgets/no_data_found_widget.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../../routes/custom_page_route.dart';
import 'package:intl/intl.dart';

import '../orders_controller.dart';

class NegotiatingWidget extends StatelessWidget {
  bool his;
  NegotiatingWidget({super.key, required this.his});

  final OrdersController controller = Get.put(
    OrdersController(
      ordersRepo: getIt(),
    ),
  );

  final OrderHistoryController orderHistoryController = Get.put(
    OrderHistoryController(
      ordersRepo: getIt(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Obx(
      () {
        return his
            ? FullScreenLoader(
                isLoading: controller.loading.value,
                child: controller.finishedOrders.isEmpty ||
                        controller.finishedOrders == []
                    ? const NoDataFoundWidget()
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: controller.finishedOrders.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {},
                            child: Container(
                              padding: EdgeInsets.all(responsivePadding20),
                              margin: EdgeInsets.only(
                                left: responsivePadding20,
                                right: responsivePadding20,
                                top: responsivePadding10,
                                bottom: responsivePadding10,
                              ),
                              decoration: BoxDecoration(
                                  color: ColorConstants().white,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      offset: const Offset(0, 0),
                                      blurRadius: 9,
                                      spreadRadius: 1,
                                      color: ColorConstants()
                                          .secondaryColor
                                          .withOpacity(0.25),
                                    )
                                  ],
                                  border: (controller.finishedOrders[index]
                                                  .status ==
                                              'draft' ||
                                          controller.finishedOrders[index]
                                                  .status ==
                                              'approved')
                                      ? null
                                      : Border.all(
                                          color: ColorConstants()
                                              .primaryColor, // Dark green border
                                          width:
                                              2.0, // Set the desired border width
                                        )),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                          width:
                                              MediaQuery.of(context).size.width,
                                          child: Row(
                                            children: [
                                              ClipOval(
                                                child: Image.network(
                                                  "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
                                                  width: 40,
                                                  height: 40,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                              const SizedBox(width: 15),
                                              Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  SizedBox(
                                                      width:
                                                          MediaQuery.of(context)
                                                                  .size
                                                                  .width -
                                                              120,
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Expanded(
                                                              child: Text(
                                                            /* controller
                                                                    .finishedOrders[
                                                                        index]
                                                                    .provider ??*/
                                                            "cutomer cambridge",
                                                            style: TextStyle(
                                                              fontSize:
                                                                  responsiveFontSize15,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color: ColorConstants()
                                                                  .primaryColor,
                                                            ),
                                                            overflow: TextOverflow
                                                                .ellipsis, // Ensures the text never overflows
                                                            maxLines:
                                                                2, // Limits the text to one line
                                                          )),

                                                          // Space between text and chip
                                                          Chip(
                                                            label: Row(
                                                              children: [
                                                                Icon(
                                                                  controller.finishedOrders[index].status ==
                                                                          'approved'
                                                                      ? Icons
                                                                          .money_off
                                                                      : controller.finishedOrders[index].status ==
                                                                              'draft'
                                                                          ? Icons
                                                                              .access_time
                                                                          : Icons
                                                                              .error, // Use appropriate icons for each status
                                                                  color: ColorConstants()
                                                                      .primaryColor, // Icon color based on status
                                                                  size:
                                                                      18, // Adjust the size of the icon
                                                                ),
                                                                const SizedBox(
                                                                    width:
                                                                        4), // Space between icon and label
                                                                Text(
                                                                  controller.finishedOrders[index].status ==
                                                                          'approved'
                                                                      ? "Unpaid"
                                                                      : controller.finishedOrders[index].status ==
                                                                              'draft'
                                                                          ? "draft"
                                                                          : "in progress", // Display status text
                                                                  style:
                                                                      const TextStyle(
                                                                    fontSize:
                                                                        14,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    color: Colors
                                                                        .black, // Text color for the status
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            backgroundColor: Colors
                                                                .white, // White background for the chip
                                                            side: BorderSide(
                                                              color: ColorConstants()
                                                                  .primaryColor, // Border color based on status
                                                              width:
                                                                  2, // Set the border width
                                                            ),
                                                          )
                                                        ],
                                                      )),
                                                  const SizedBox(height: 0),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      /* Text(
                                                        "Start: ${controller.finishedOrders[index].startDate.toString().substring(0, 10)}",
                                                        style: TextStyle(
                                                          fontSize:
                                                              responsiveFontSize13,
                                                          color: Colors
                                                              .grey.shade600,
                                                        ),
                                                      ),*/
                                                    ],
                                                  )
                                                ],
                                              ),
                                              const Spacer(),
                                            ],
                                          )),
                                      const SizedBox(height: 15),
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: SingleChildScrollView(
                                          scrollDirection: Axis
                                              .horizontal, // Horizontal scrolling
                                          child: Row(
                                            children: generateServiceContainers(
                                                controller.finishedOrders[index]
                                                    .services,
                                                context),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 15),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Icon(
                                            Icons
                                                .room_service, // Use a star icon for the rating
                                            color:
                                                ColorConstants().primaryColor,
                                            size: 25, // Adjust size as needed
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            "${controller.finishedOrders[index].services?.length ?? '0'} services ",
                                            style: TextStyle(
                                              fontSize: responsiveFontSize13,
                                              fontWeight: FontWeight.w600,
                                              color: ColorConstants()
                                                  .secondaryColor,
                                            ),
                                          ),
                                          Text(
                                            " (${controller.finishedOrders[index].totalSubServices} \$)",
                                            style: TextStyle(
                                              fontSize: responsiveFontSize13,
                                              fontWeight: FontWeight.w600,
                                              color:
                                                  ColorConstants().primaryColor,
                                            ),
                                          ),
                                          const Spacer(),
                                          InkWell(
                                              onTap: () async {},
                                              child: Container(
                                                padding: const EdgeInsets.only(
                                                    left: 15,
                                                    right: 15,
                                                    top: 8,
                                                    bottom: 8),
                                                decoration: BoxDecoration(
                                                  color: ColorConstants()
                                                      .primaryColor,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Text(
                                                  "see details",
                                                  style: TextStyle(
                                                    color:
                                                        ColorConstants().white,
                                                    fontSize:
                                                        responsiveFontSize14,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ))
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              )
            : FullScreenLoader(
                isLoading: controller.loading.value,
                child: controller.draftOrders.isEmpty ||
                        controller.draftOrders == []
                    ? const NoDataFoundWidget()
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: controller.draftOrders.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              controller.draftOrders[index].status ==
                                          'approved' ||
                                      controller.draftOrders[index].status ==
                                          'draft'
                                  ? navigatorKey.currentState?.push(
                                      CustomPageRoute(
                                        child: NegotiatingOrderDetailsScreen(
                                          id: controller
                                                  .draftOrders[index].id ??
                                              0,
                                        ),
                                      ),
                                    )
                                  : navigatorKey.currentState?.push(
                                      CustomPageRoute(
                                        child: TravelServiceScreen(
                                          id: controller
                                                  .draftOrders[index].id ??
                                              0,
                                        ),
                                      ),
                                    );
                            },
                            child: Container(
                              padding: EdgeInsets.all(responsivePadding20),
                              margin: EdgeInsets.only(
                                left: responsivePadding20,
                                right: responsivePadding20,
                                top: responsivePadding10,
                                bottom: responsivePadding10,
                              ),
                              decoration: BoxDecoration(
                                  color: ColorConstants().white,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      offset: const Offset(0, 0),
                                      blurRadius: 9,
                                      spreadRadius: 1,
                                      color: ColorConstants()
                                          .secondaryColor
                                          .withOpacity(0.25),
                                    )
                                  ],
                                  border:
                                      (controller.draftOrders[index].status ==
                                                  'draft' ||
                                              controller.draftOrders[index]
                                                      .status ==
                                                  'approved')
                                          ? null
                                          : Border.all(
                                              color: ColorConstants()
                                                  .primaryColor, // Dark green border
                                              width:
                                                  2.0, // Set the desired border width
                                            )),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                          width:
                                              MediaQuery.of(context).size.width,
                                          child: Row(
                                            children: [
                                              ClipOval(
                                                child: Image.network(
                                                  "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
                                                  width: 40,
                                                  height: 40,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                              const SizedBox(width: 15),
                                              Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  SizedBox(
                                                      width:
                                                          MediaQuery.of(context)
                                                                  .size
                                                                  .width -
                                                              120,
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Expanded(
                                                              child: Text(
                                                            /* controller
                                                                    .draftOrders[
                                                                        index]
                                                                    .provider ??*/
                                                            "customer canbridge",
                                                            style: TextStyle(
                                                              fontSize:
                                                                  responsiveFontSize15,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color: ColorConstants()
                                                                  .primaryColor,
                                                            ),
                                                            overflow: TextOverflow
                                                                .ellipsis, // Ensures the text never overflows
                                                            maxLines:
                                                                2, // Limits the text to one line
                                                          )),

                                                          // Space between text and chip
                                                          Chip(
                                                            label: Row(
                                                              children: [
                                                                Icon(
                                                                  controller.draftOrders[index].status ==
                                                                          'approved'
                                                                      ? Icons
                                                                          .money_off
                                                                      : controller.draftOrders[index].status ==
                                                                              'draft'
                                                                          ? Icons
                                                                              .access_time
                                                                          : Icons
                                                                              .error, // Use appropriate icons for each status
                                                                  color: ColorConstants()
                                                                      .primaryColor, // Icon color based on status
                                                                  size:
                                                                      18, // Adjust the size of the icon
                                                                ),
                                                                const SizedBox(
                                                                    width:
                                                                        4), // Space between icon and label
                                                                Text(
                                                                  controller.draftOrders[index].status ==
                                                                          'approved'
                                                                      ? "Unpaid"
                                                                      : controller.draftOrders[index].status ==
                                                                              'draft'
                                                                          ? "draft"
                                                                          : "in progress", // Display status text
                                                                  style:
                                                                      const TextStyle(
                                                                    fontSize:
                                                                        14,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    color: Colors
                                                                        .black, // Text color for the status
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            backgroundColor: Colors
                                                                .white, // White background for the chip
                                                            side: BorderSide(
                                                              color: ColorConstants()
                                                                  .primaryColor, // Border color based on status
                                                              width:
                                                                  2, // Set the border width
                                                            ),
                                                          )
                                                        ],
                                                      )),
                                                  const SizedBox(height: 0),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      /* Text(
                                                        "Start: ${controller.draftOrders[index].startDate.toString().substring(0, 10)}",
                                                        style: TextStyle(
                                                          fontSize:
                                                              responsiveFontSize13,
                                                          color: Colors
                                                              .grey.shade600,
                                                        ),
                                                      ),*/
                                                    ],
                                                  )
                                                ],
                                              ),
                                              const Spacer(),
                                            ],
                                          )),
                                      const SizedBox(height: 15),
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: SingleChildScrollView(
                                          scrollDirection: Axis
                                              .horizontal, // Horizontal scrolling
                                          child: Row(
                                            children: generateServiceContainers(
                                                controller.draftOrders[index]
                                                    .services,
                                                context),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 15),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Icon(
                                            Icons
                                                .room_service, // Use a star icon for the rating
                                            color:
                                                ColorConstants().primaryColor,
                                            size: 25, // Adjust size as needed
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            "${controller.draftOrders[index].services?.length ?? '0'} services ",
                                            style: TextStyle(
                                              fontSize: responsiveFontSize13,
                                              fontWeight: FontWeight.w600,
                                              color: ColorConstants()
                                                  .secondaryColor,
                                            ),
                                          ),
                                          Text(
                                            " (${controller.draftOrders[index].totalSubServices} \$)",
                                            style: TextStyle(
                                              fontSize: responsiveFontSize13,
                                              fontWeight: FontWeight.w600,
                                              color:
                                                  ColorConstants().primaryColor,
                                            ),
                                          ),
                                          const Spacer(),
                                          InkWell(
                                              onTap: () async {
                                                print(index);
                                                controller.draftOrders[index]
                                                                .status ==
                                                            'approved' ||
                                                        controller
                                                                .draftOrders[
                                                                    index]
                                                                .status ==
                                                            'draft'
                                                    ? navigatorKey.currentState
                                                        ?.push(
                                                        CustomPageRoute(
                                                          child:
                                                              NegotiatingOrderDetailsScreen(
                                                            id: controller
                                                                    .draftOrders[
                                                                        index]
                                                                    .id ??
                                                                0,
                                                          ),
                                                        ),
                                                      )
                                                    : navigatorKey.currentState
                                                        ?.push(
                                                        CustomPageRoute(
                                                          child:
                                                              TravelServiceScreen(
                                                            id: controller
                                                                    .draftOrders[
                                                                        index]
                                                                    .id ??
                                                                0,
                                                          ),
                                                        ),
                                                      );
                                              },
                                              child: Container(
                                                padding: const EdgeInsets.only(
                                                    left: 15,
                                                    right: 15,
                                                    top: 8,
                                                    bottom: 8),
                                                decoration: BoxDecoration(
                                                  color: ColorConstants()
                                                      .primaryColor,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Text(
                                                  "see details",
                                                  style: TextStyle(
                                                    color:
                                                        ColorConstants().white,
                                                    fontSize:
                                                        responsiveFontSize14,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ))
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              );
      },
    );
  }

  List<Widget> generateServiceContainers(
      List<ServiceItem>? subServices, BuildContext context) {
    return subServices?.map((service) {
          return _buildContainer(service.title ?? "Unnamed Service",
              "\$${service.price ?? '0.00'}", Icons.star, context);
        }).toList() ??
        [];
  }

  Widget _buildContainer(
      String title, String price, IconData icon, BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width; // Get screen width
    double containerWidth = screenWidth * 0.6; // Set max width to 60% of screen

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4.0),
      padding: const EdgeInsets.only(
        left: 12.0,
        right: 12.0,
        top: 8.0,
        bottom: 8.0,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(20.0),
        color: Colors.white,
      ),
      width:
          containerWidth, // Width of each container (up to 60% of screen width)
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start, // Align items to the start
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Check Icon
          Icon(icon, color: ColorConstants().primaryColor, size: 24),
          const SizedBox(width: 10), // Spacing between icon and text
          // Title
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: responsiveFontSize11,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              overflow:
                  TextOverflow.ellipsis, // Handle overflow if title is too long
            ),
          ),
          // Price in parentheses
          Text(
            "($price)",
            style: TextStyle(
              fontSize: responsiveFontSize11,
              color: ColorConstants().primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
