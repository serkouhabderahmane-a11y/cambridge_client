/*import 'package:canbridge_clean/src/presentation/screens/service_detail_flow/service_detail_flow.dart';
import 'package:canbridge_clean/src/presentation/screens/travel_service/travel_service.dart';
import 'package:flutter/material.dart';import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../../routes/custom_page_route.dart';

class OrderWidget extends StatelessWidget {
  OrderWidget({super.key, required this.status});

  String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(responsivePadding20),
      margin: EdgeInsets.only(
          left: responsivePadding20,
          right: responsivePadding20,
          top: responsivePadding10,
          bottom: responsivePadding10),
      decoration: BoxDecoration(
          color: ColorConstants().screenColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                offset: const Offset(0, 0),
                blurRadius: 9,
                spreadRadius: 1,
                color: ColorConstants().secondaryColor.withOpacity(0.25))
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Visa Application Assistance",
                style: TextStyle(
                    color: ColorConstants().primaryColor,
                    fontSize: responsiveFontSize15,
                    fontWeight: FontWeight.w600),
              ),
              Text(
                "200\$",
                style: TextStyle(
                    color: ColorConstants().fifthColor,
                    fontSize: responsiveFontSize15,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          Row(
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
                            color: ColorConstants().secondaryColor,
                            fontSize: responsiveFontSize14,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Text(
                    "ED Solution",
                    style: TextStyle(
                        color: ColorConstants().fifthColor,
                        fontSize: responsiveFontSize14,
                        fontWeight: FontWeight.w600),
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
                        "Completed Date",
                        style: TextStyle(
                            color: ColorConstants().secondaryColor,
                            fontSize: responsiveFontSize14,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Text(
                    "15-Oct-2024",
                    style: TextStyle(
                        color: ColorConstants().fifthColor,
                        fontSize: responsiveFontSize14,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () {
                  if (status == "Negotiating") {
                    navigatorKey.currentState?.push(
                      CustomPageRoute(
                        child: ServiceDetailFlowScreen(
                          gigModel: constants.gigs[0],
                        ),
                      ),
                    );
                  } else {
                    navigatorKey.currentState
                        ?.pushNamed(TravelServiceScreen.routeName);
                  }
                },
                child: Text(
                  "See Details",
                  style: TextStyle(
                      color: ColorConstants().primaryColor,
                      fontSize: responsiveFontSize14,
                      fontWeight: FontWeight.w600),
                ),
              ),
              Container(
                padding: const EdgeInsets.only(
                    left: 15, right: 15, top: 8, bottom: 8),
                decoration: BoxDecoration(
                    color: status == "Negotiating"
                        ? ColorConstants().primaryColor
                        : status == "Started"
                            ? ColorConstants().primaryColor.withOpacity(0.4)
                            : status == "In-Progress"
                                ? ColorConstants().sixColor
                                : ColorConstants().fifthColor,
                    borderRadius: BorderRadius.circular(10)),
                child: Text(
                  status,
                  style: TextStyle(
                      color: ColorConstants().screenColor,
                      fontSize: responsiveFontSize14,
                      fontWeight: FontWeight.w400),
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}
*/
