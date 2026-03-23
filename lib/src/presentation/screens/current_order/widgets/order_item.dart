import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class OrderItemWidget extends StatelessWidget {
  const OrderItemWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
          left: responsivePadding20,
          right: responsivePadding20,
          top: responsivePadding10,
          bottom: responsivePadding10),
      padding: EdgeInsets.all(responsivePadding20),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: ColorConstants().white,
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
          Text(
            "Travel Service",
            style: TextStyle(
                color: ColorConstants().primaryColor,
                fontWeight: FontWeight.w600,
                fontSize: responsiveFontSize18),
          ),
          const SizedBox(
            height: 10,
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ColorConstants().secondaryColor),
              ),
              const SizedBox(
                width: 10,
              ),
              Text(
                "Travel Service",
                style: TextStyle(
                    color: ColorConstants().secondaryColor,
                    fontWeight: FontWeight.w400,
                    fontSize: responsiveFontSize14),
              ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ColorConstants().secondaryColor),
              ),
              const SizedBox(
                width: 10,
              ),
              Text(
                "Travel Service",
                style: TextStyle(
                    color: ColorConstants().secondaryColor,
                    fontWeight: FontWeight.w400,
                    fontSize: responsiveFontSize13),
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
                  Text(
                    "Milestone",
                    style: TextStyle(
                        color: ColorConstants().secondaryColor.withOpacity(0.4),
                        fontWeight: FontWeight.w400,
                        fontSize: responsiveFontSize11),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Text(
                    "Payment Pending",
                    style: TextStyle(
                        color: ColorConstants().secondaryColor,
                        fontWeight: FontWeight.w400,
                        fontSize: responsiveFontSize13),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Last Updated",
                    style: TextStyle(
                        color: ColorConstants().secondaryColor.withOpacity(0.4),
                        fontWeight: FontWeight.w400,
                        fontSize: responsiveFontSize11),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Text(
                    "Oct 12, 2024",
                    style: TextStyle(
                        color: ColorConstants().secondaryColor,
                        fontWeight: FontWeight.w400,
                        fontSize: responsiveFontSize13),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ColorConstants().primaryColor),
                child: Icon(
                  Icons.arrow_forward,
                  color: ColorConstants().white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
