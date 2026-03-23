import 'package:canbridge_clean/src/dependency_injection/di.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/order_history_controller.dart';
import 'package:canbridge_clean/src/presentation/screens/travel_service/travel_service.dart';
import 'package:canbridge_clean/src/presentation/widgets/full_screen_loader.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../widgets/no_data_found_widget.dart';
import '../orders_controller.dart';

class InProgressWidget extends StatelessWidget {
  InProgressWidget({
    super.key,
  });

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
        return FullScreenLoader(
          isLoading: controller.loading.value,
          child: controller.inProgressOrders.isEmpty ||
                  controller.inProgressOrders == []
              ? const NoDataFoundWidget()
              : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: controller.inProgressOrders.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                        onTap: () {
                          navigatorKey.currentState?.pushNamed(
                            TravelServiceScreen.routeName,
                            arguments: {
                              "id": controller.inProgressOrders[index].id ?? 0,
                            },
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
                            border: Border.all(
                              color: ColorConstants()
                                  .primaryColor, // Dark green border
                              width: 2.0, // Set the desired border width
                            ),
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
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /* Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                controller.inProgressOrders[index].title ?? "",
                                style: TextStyle(
                                  color: ColorConstants().primaryColor,
                                  fontSize: responsiveFontSize15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                controller.inProgressOrders[index].price ?? "",
                                style: TextStyle(
                                  color: ColorConstants().fifthColor,
                                  fontSize: responsiveFontSize15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),*/
                              /*Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        "assets/svgs/provider_icon.svg",
                                      ),
                                      const SizedBox(
                                        width: 5,
                                      ),
                                      Text(
                                        "Provider",
                                        style: TextStyle(
                                          color:
                                              ColorConstants().secondaryColor,
                                          fontSize:
                                              responsiveFontSize14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Text(
                                    controller.inProgressOrders[index].provider ??
                                        "",
                                    style: TextStyle(
                                      color: ColorConstants().fifthColor,
                                      fontSize: responsiveFontSize14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        "assets/svgs/calender_icon.svg",
                                      ),
                                      const SizedBox(
                                        width: 5,
                                      ),
                                      Text(
                                        "Starting Date",
                                        style: TextStyle(
                                            color:
                                                ColorConstants().secondaryColor,
                                            fontSize:
                                                responsiveFontSize14,
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Text(
                                    DateFormat('yyyy-MM-dd').format(
                                      DateTime.tryParse(
                                            controller.inProgressOrders[index]
                                                    .startDate ??
                                                "",
                                          ) ??
                                          DateTime.now(),
                                    ),
                                    style: TextStyle(
                                      color: ColorConstants().fifthColor,
                                      fontSize: responsiveFontSize14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),*/
                              /* Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                                onTap: () async {
                                  navigatorKey.currentState?.push(
                                    CustomPageRoute(
                                      child: NegotiatingOrderDetailsScreen(
                                        id: controller.inProgressOrders[index].id ??
                                            0,
                                      ),
                                    ),
                                  );
                                },
                                child: Text(
                                  "See Details",
                                  style: TextStyle(
                                    color: ColorConstants().primaryColor,
                                    fontSize: responsiveFontSize14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.only(
                                    left: 15, right: 15, top: 8, bottom: 8),
                                decoration: BoxDecoration(
                                  color: ColorConstants().primaryColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  "Negotiating",
                                  style: TextStyle(
                                    color: ColorConstants().white,
                                    fontSize: responsiveFontSize14,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              )
                            ],
                          ),*/
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Profile Image and Name
                                  Row(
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
                                          Text(
                                            /* controller.inProgressOrders[index]
                                                    .provider ??*/
                                            "Customer canbridge",
                                            style: TextStyle(
                                              fontSize: responsiveFontSize15,
                                              fontWeight: FontWeight.bold,
                                              color:
                                                  ColorConstants().primaryColor,
                                            ),
                                          ),
                                          const SizedBox(height: 0),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              /*   Text(
                                                "Start: ${controller.inProgressOrders[index].star.toString().substring(0, 10)}",
                                                style: TextStyle(
                                                  fontSize:
                                                      responsiveFontSize13,
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),*/
                                            ],
                                          )
                                        ],
                                      ),
                                      const Spacer(),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons
                                                .star, // Use a star icon for the rating
                                            color: Colors.yellow,
                                            size: 25, // Adjust size as needed
                                          ),
                                          Text(
                                            /*servicesData.provider?.rating
                                      ?.toStringAsFixed(1) ??*/
                                            "0.0", // Assuming you have a rating field
                                            style: TextStyle(
                                              fontSize: responsiveFontSize14,
                                              color: ColorConstants()
                                                  .secondaryColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 15),

                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis
                                          .horizontal, // Horizontal scrolling
                                      child: Row(
                                        children: [
                                          _buildContainer("Service 1",
                                              "\$99.99", Icons.star, context),
                                          _buildContainer(
                                              "Service 2",
                                              "\$149.99",
                                              Icons.access_alarm,
                                              context),
                                          _buildContainer(
                                              "Service 3",
                                              "\$199.99",
                                              Icons.local_offer,
                                              context),
                                        ],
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
                                        color: ColorConstants().primaryColor,
                                        size: 25, // Adjust size as needed
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        "4 services ",
                                        style: TextStyle(
                                          fontSize: responsiveFontSize13,
                                          fontWeight: FontWeight.w600,
                                          color:
                                              ColorConstants().secondaryColor,
                                        ),
                                      ),
                                      Text(
                                        /* " (${controller.inProgressOrders[index].price} \$)"*/ "500",
                                        style: TextStyle(
                                          fontSize: responsiveFontSize13,
                                          fontWeight: FontWeight.w600,
                                          color: ColorConstants().primaryColor,
                                        ),
                                      ),
                                      const Spacer(),
                                      InkWell(
                                          onTap: () async {
                                            navigatorKey.currentState
                                                ?.pushNamed(
                                              TravelServiceScreen.routeName,
                                              arguments: {
                                                "id": controller
                                                        .inProgressOrders[index]
                                                        .id ??
                                                    0,
                                              },
                                            );
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.only(
                                                left: 15,
                                                right: 15,
                                                top: 8,
                                                bottom: 8),
                                            decoration: BoxDecoration(
                                              color:
                                                  ColorConstants().primaryColor,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              "see progress",
                                              style: TextStyle(
                                                color: ColorConstants().white,
                                                fontSize: responsiveFontSize14,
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
                        ));
                  },
                ),
        );
      },
    );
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
