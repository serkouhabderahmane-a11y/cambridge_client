import 'package:canbridge_clean/src/data/models/order_detail_response_model.dart';
import 'package:easy_stepper/easy_stepper.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:intl/intl.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../widgets/text_button.dart';
import '../../proof_for_milestone/proof_for_milestone.dart';

class SubServicesWidget extends StatefulWidget {
  const SubServicesWidget(
      {super.key, required this.subServices, required this.f});

  final OrderDetailSubServices? subServices;
  final Function(bool) f;

  @override
  State<SubServicesWidget> createState() => _SubServicesWidgetState();
}

class _SubServicesWidgetState extends State<SubServicesWidget> {
  int activeStep = 1;
  bool _isExpanded = false;
  int getCompletedMilestones() {
    return widget.subServices?.milestones
            .where((milestone) => milestone.proof != null)
            .length ??
        0;
  }

  int getPendingMilestones() {
    return widget.subServices?.milestones
            .where((milestone) => (milestone.proof == null))
            .length ??
        0;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(responsivePadding20),
      margin: EdgeInsets.only(
        left: responsivePadding20,
        right: responsivePadding20,
        top: responsivePadding10,
        bottom: responsivePadding10,
      ),
      decoration: BoxDecoration(
          color: ColorConstants().screenColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 0),
              blurRadius: 9,
              spreadRadius: 1,
              color: ColorConstants().secondaryColor.withOpacity(0.25),
            )
          ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
            padding: const EdgeInsets.only(top: 5, bottom: 5),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                  widget.f(_isExpanded);
                });
              },
              child: Row(
                children: [
                  Expanded(
                      child: Text(
                    widget.subServices!.title!,
                    style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: responsiveFontSize16),
                  )),

                  Text(
                    "Milestone: ${getCompletedMilestones()}/${widget.subServices?.milestones.length}",
                    style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: responsiveFontSize16,
                        color: ColorConstants().fifthColor),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  // Forward arrow icon
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.arrow_forward_ios,
                    color: ColorConstants().primaryColor,
                    size: 20,
                  ),
                ],
              ),
            )),
        if (_isExpanded) ...[
          const SizedBox(
            height: 20,
          ),
          Text(
            "Descrition",
            style: TextStyle(
                color: ColorConstants().secondaryColor,
                fontWeight: FontWeight.w500,
                fontSize: responsiveFontSize11),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 5, top: 5),
            child: Text(
              widget.subServices!.description!,
              style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: responsiveFontSize12,
                  color: ColorConstants().secondaryColor.withOpacity(0.6)),
            ),
          ),
          EasyStepper(
            activeStep: activeStep,
            stepBorderRadius: 15,
            borderThickness: 2,
            stepRadius: 10,
            finishedStepBorderColor: ColorConstants().primaryColor,
            finishedStepTextColor: ColorConstants().primaryColor,
            finishedStepBackgroundColor: ColorConstants().primaryColor,
            activeStepIconColor: ColorConstants().primaryColor,
            showLoadingAnimation: false,
            showStepBorder: false,
            steps: [
              for (int index = 0;
                  index < widget.subServices!.milestones.length;
                  index++)
                EasyStep(
                  customStep:
                      widget.subServices!.milestones[index].status != "pending"
                          ? Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: ColorConstants().primaryColor),
                                shape: BoxShape.circle,
                                color: ColorConstants().primaryColor,
                              ),
                              child: Icon(
                                Icons.check,
                                color: ColorConstants().screenColor,
                                size: 15,
                              ),
                            )
                          : Container(
                              decoration: BoxDecoration(
                                  border: Border.all(
                                      color: ColorConstants().primaryColor),
                                  shape: BoxShape.circle,
                                  color: ColorConstants().screenColor),
                            ),
                  customTitle: Text(
                    widget.subServices!.milestones[index].title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: ColorConstants().secondaryColor.withOpacity(0.3),
                        fontSize: responsiveFontSize14),
                  ),
                ),
            ],
            onStepReached: (index) => setState(() => activeStep = index),
          ),

          /*
          Text(
            "Completed Date: ${DateFormat.yMMMd().format(DateTime.parse(widget.subServices!.milestones![0].createdAt.toString()))}",
            style: TextStyle(
                color: ColorConstants().secondaryColor,
                fontWeight: FontWeight.w500,
                fontSize: responsiveFontSize11),
          ),*/
          const SizedBox(
            height: 20,
          ),
          for (int i = 0; i < widget.subServices!.milestones.length; i++)
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              widget.subServices!.milestones[i].status.toLowerCase() !=
                      "pending"
                  ? Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ColorConstants().fifthColor),
                      child: Icon(
                        Icons.check,
                        color: ColorConstants().screenColor,
                        size: 15,
                      ),
                    )
                  : const SizedBox(),
              const SizedBox(
                width: 8,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Milestone $i",
                    style: TextStyle(
                        color: ColorConstants().primaryColor,
                        fontWeight: FontWeight.w500,
                        fontSize: responsiveFontSize16),
                  ),
                  Text(
                    widget.subServices!.milestones[i].status.toLowerCase() !=
                            "pending"
                        ? "Completed Date: ${DateFormat.yMMMd().format(DateTime.parse(widget.subServices!.milestones[i].createdAt.toString()))}"
                        : "in progress",
                    style: TextStyle(
                        color: ColorConstants().secondaryColor,
                        fontWeight: FontWeight.w500,
                        fontSize: responsiveFontSize14),
                  ),
                  /*  Row(
                    children: [
                      widget.subServices!.milestones![i].status!
                                  .toLowerCase() !=
                              "pending"
                          ? Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: ColorConstants().fifthColor),
                              child: Icon(
                                Icons.check,
                                color: ColorConstants().screenColor,
                                size: 15,
                              ),
                            )
                          : const SizedBox(),
                      const SizedBox(
                        width: 10,
                      ),
                      Text(
                        widget.subServices!.milestones![i].status!,
                        style: TextStyle(
                          fontSize: responsiveFontSize14,
                          fontWeight: FontWeight.w400,
                        ),
                      )
                    ],
                  ),*/
                  const SizedBox(
                    height: 10,
                  )
                ],
              ),
            ]),
          //   const SizedBox(
          //     height: 20,
          //   ),
          //   Text(
          //     "Milestone 2",
          //     style: TextStyle(
          //         color: ColorConstants().primaryColor,
          //         fontWeight: FontWeight.w500,
          //         fontSize: responsiveFontSize16),
          //   ),
          //   Text(
          //     "Completed Date: Dec15, 2024",
          //     style: TextStyle(
          //         color: ColorConstants().secondaryColor,
          //         fontWeight: FontWeight.w500,
          //         fontSize: responsiveFontSize16),
          //   ),
          //   Text(
          //     "Encours",
          //     style: TextStyle(
          //         fontSize: responsiveFontSize14,
          //         fontWeight: FontWeight.w400),
          //   ),
          const SizedBox(
            height: 20,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Price : ${widget.subServices!.price!}\$",
                style: TextStyle(
                    color: ColorConstants().primaryColor,
                    fontWeight: FontWeight.w500,
                    fontSize: responsiveFontSize16),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButtonWidget(
                  buttonWidth: MediaQuery.of(context).size.width * 0.3,
                  onPressed: () {
                    navigatorKey.currentState?.pushNamed(
                        ProofForMilestoneScreen.routeName,
                        arguments: {
                          'subServices': widget.subServices,
                        });
                  },
                  text: 'View proof',
                  fontSize: responsiveFontSize14,
                  padding: 10,
                  hasShadow: false,
                  isFilled: true,
                  buttonColor: ColorConstants().secondaryColor,
                ),
              )
            ],
          ),
        ],
      ]),
    );
  }
}
