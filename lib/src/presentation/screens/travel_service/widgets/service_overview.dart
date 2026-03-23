import 'package:canbridge_clean/src/data/models/order_detail_response_model.dart';
import 'package:canbridge_clean/src/presentation/widgets/card.dart';
import 'package:canbridge_clean/src/presentation/widgets/text_button.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class ServiceOverviewWidget extends StatelessWidget {
  const ServiceOverviewWidget({
    required this.order,
    required this.p,
    super.key,
  });

  final OrderDetailResponseModel order;
  final double p;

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
          color: ColorConstants().white,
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
                "Service overview",
                style: TextStyle(
                  color: ColorConstants().primaryColor,
                  fontSize: responsiveFontSize18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "\$ ${order.totalPrice}", // You can replace this with the dynamic pricing value
                style: TextStyle(
                  color: ColorConstants().primaryColor,
                  fontSize: responsiveFontSize18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          /*  Padding(
            padding: EdgeInsets.only(
                top: responsivePadding5,
                bottom: responsivePadding5),
            child: Text(
              order.provider?.fullName ?? "",
              style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: responsiveFontSize12),
            ),
          ),*/
          Padding(
            padding: EdgeInsets.only(bottom: responsivePadding20),
            child: Text(
              order.description ?? "",
              style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: responsiveFontSize12,
                  color: ColorConstants().secondaryColor.withOpacity(0.6)),
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(
              children: [
                /* Container(
                  padding: EdgeInsets.all(responsivePadding5),
                  decoration: BoxDecoration(
                      color: ColorConstants().fifthColor,
                      borderRadius: BorderRadius.circular(10)),
                  child: Icon(
                    Icons.check,
                    color: ColorConstants().white,
                    size: 15,
                  ),
                ),*/
                const SizedBox(
                  width: 10,
                ),
                Text(
                  "${p.toStringAsFixed(0)} % COMPLETED",
                  style: TextStyle(
                      color: ColorConstants().secondaryColor,
                      fontWeight: FontWeight.w400,
                      fontSize: responsiveFontSize12),
                ),
              ],
            ),
            TextButtonWidget(
              buttonWidth: 100,
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  builder: (BuildContext context) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(),
                        child: CardWidget(
                          title: "Terms and conditions ",
                          description: order.termsAndConditions
                                  .map(
                                    (term) => term.description,
                                  ) // Map to descriptions
                                  .join('\n\n') ??
                              "",
                        ),
                      ),
                    );
                  },
                  isScrollControlled: true,
                );
              },
              text: 'See terms',
              fontSize: responsiveFontSize14,
              padding: responsivePadding5,
              hasShadow: false,
              isFilled: true,
              buttonColor: ColorConstants().primaryColor,
            )
          ]),
        ],
      ),
    );
  }

  Milestone? getNextMilestone() {
    List<Milestone> upcomingMilestones = [];

    // Loop through each subService and its milestones
    for (OrderDetailSubServices subService in order.subServices ?? []) {
      for (Milestone milestone in subService.milestones ?? []) {
        // If the milestone is not completed (status is not 'pending')
        if (milestone.status == 'pending') {
          upcomingMilestones.add(milestone);
        }
      }
    }

    // Sort the upcoming milestones by their date (assuming there's a 'date' field in Milestones)
    // upcomingMilestones.sort((a, b) => a..compareTo(b.date));

    // Return the closest (earliest) milestone
    if (upcomingMilestones.isNotEmpty) {
      return upcomingMilestones.first; // Return the closest milestone
    } else {
      return null; // No pending milestones
    }
  }
}
