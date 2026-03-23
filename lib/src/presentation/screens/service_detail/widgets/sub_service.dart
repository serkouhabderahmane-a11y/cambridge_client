import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../../main.dart';
import '../../../widgets/text_button.dart';
import '../../../widgets/text_field.dart';
import 'edit_milestone.dart';

class SubServiceWidget extends StatefulWidget {
  SubServiceWidget({super.key, required this.subService});

  Map subService;

  @override
  State<SubServiceWidget> createState() => _SubServiceWidgetState();
}

class _SubServiceWidgetState extends State<SubServiceWidget> {
  bool showDetails = false;

  final TextEditingController priceController =
      TextEditingController(text: "200");
  bool isPriceActive = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(responsivePadding20),
          margin: EdgeInsets.only(
              top: responsivePadding10,
              bottom: responsivePadding10,
              left: responsivePadding20,
              right: responsivePadding20),
          decoration: BoxDecoration(
              color: ColorConstants().white,
              boxShadow: [
                BoxShadow(
                    offset: const Offset(0, 0),
                    spreadRadius: 1,
                    blurRadius: 9,
                    color: ColorConstants().secondaryColor.withOpacity(0.25)),
              ],
              borderRadius: BorderRadius.circular(10)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.subService['title'],
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: responsiveFontSize14,
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Pricee",
                    style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: responsiveFontSize13,
                        color: ColorConstants().secondaryColor),
                  ),
                  InkWell(
                    onTap: () {
                      if (isPriceActive) {
                        isPriceActive = false;
                      } else {
                        isPriceActive = true;
                      }
                      setState(() {});
                    },
                    child: Icon(
                      isPriceActive ? Icons.check : Icons.edit,
                      color: ColorConstants().primaryColor,
                    ),
                  )
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              TextFieldWidget(
                filledColor: ColorConstants().thirdColor,
                hintText: "Price",
                controller: priceController,
                isPassword: false,
                validationFunction: (value) {
                  return null;
                },
                textInputType: TextInputType.emailAddress,
                textFieldWidth: MediaQuery.of(context).size.width,
                onValueChange: (value) {},
                maxLines: 1,
                borderCircular: 10,
                icon: Icon(
                  Icons.email_outlined,
                  color: ColorConstants().secondaryColor,
                ),
                showIcon: false,
                isEnabled: isPriceActive,
              ),
              const SizedBox(
                height: 10,
              ),
              Text(
                "Deadline",
                style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: responsiveFontSize13,
                    color: ColorConstants().secondaryColor),
              ),
              Text(
                "Oct 12, 2024",
                style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: responsiveFontSize13,
                    color: ColorConstants().fifthColor),
              ),
              Container(
                margin: const EdgeInsets.only(top: 5),
                child: Text(
                  widget.subService['description'],
                  style: TextStyle(
                      fontSize: responsiveFontSize12,
                      fontWeight: FontWeight.w400,
                      color: ColorConstants().secondaryColor.withOpacity(0.6)),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              if (showDetails)
                const SizedBox(
                  height: 10,
                ),
              if (showDetails)
                for (int index = 0;
                    index < widget.subService["mile_stone"].length;
                    index++)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.subService["mile_stone"][index]['title'],
                            style: TextStyle(
                                color: ColorConstants().primaryColor,
                                fontWeight: FontWeight.w500,
                                fontSize: responsiveFontSize14),
                          ),
                          InkWell(
                            onTap: () {
                              showDialog(
                                  context: navigatorKey.currentContext!,
                                  builder: (context) => Dialog(
                                        child: EditMilestoneDialog(
                                          title: widget.subService["mile_stone"]
                                              [index]['title'],
                                          description:
                                              widget.subService["mile_stone"]
                                                  [index]['description'],
                                        ),
                                      ));
                            },
                            child: Container(
                              padding: EdgeInsets.all(responsivePadding5),
                              decoration: BoxDecoration(
                                  color: ColorConstants().primaryColor,
                                  borderRadius: BorderRadius.circular(5)),
                              child: Icon(
                                Icons.edit,
                                color: ColorConstants().white,
                              ),
                            ),
                          )
                        ],
                      ),
                      /* Text(
                        "Completed Date: Dec15, 2024",
                        style: TextStyle(
                            color: ColorConstants().secondaryColor,
                            fontWeight: FontWeight.w500,
                            fontSize: responsiveFontSize14),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: ColorConstants().fifthColor),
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
                                fontWeight: FontWeight.w400),
                          )
                        ],
                      ),*/
                    ],
                  ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () {
                      if (showDetails == true) {
                        showDetails = false;
                      } else {
                        showDetails = true;
                      }
                      setState(() {});
                    },
                    child: Text(
                      "See Milesstones",
                      style: TextStyle(
                        color: ColorConstants().primaryColor,
                        fontSize: responsiveFontSize12,
                        decoration: TextDecoration.underline,
                        decorationColor: ColorConstants().primaryColor,
                      ),
                    ),
                  ),
                  TextButtonWidget(
                    buttonWidth: MediaQuery.of(context).size.width * 0.3,
                    onPressed: () {},
                    text: 'See Original',
                    fontSize: responsiveFontSize13,
                    padding: 5,
                    hasShadow: false,
                    isFilled: true,
                    buttonColor: ColorConstants().primaryColor,
                  )
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
