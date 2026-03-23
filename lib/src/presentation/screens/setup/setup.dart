import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/card.dart';
import '../../widgets/heading.dart';
import '../../widgets/text_button.dart';

class SetupScreen extends StatelessWidget {
  SetupScreen({super.key, required this.service});

  Map service;
  static const routeName = "/Setup-Screen";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ColorConstants().white,
        body: SafeArea(
            child: SingleChildScrollView(
          child: Column(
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
                        padding: EdgeInsets.all(responsivePadding10),
                        decoration: BoxDecoration(
                            color: ColorConstants().secondaryColor,
                            shape: BoxShape.circle),
                        child: Icon(
                          Icons.arrow_back,
                          color: ColorConstants().white,
                        ),
                      ),
                    ),
                    HeadingWidget(
                      color: ColorConstants().secondaryColor,
                      title: 'Setup',
                    ),
                    InkWell(
                      onTap: () {},
                      child: Container(
                        padding: EdgeInsets.all(responsivePadding10),
                        decoration: BoxDecoration(
                          color: ColorConstants().secondaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.support_agent_outlined,

                          color: Colors.white, // White icon color
                        ),
                      ),
                    )
                  ],
                ),
              ),
              CardWidget(
                  title: service['title'], description: service['description']),
              Container(
                margin: EdgeInsets.only(
                    left: responsivePadding20,
                    right: responsivePadding20,
                    top: responsivePadding10,
                    bottom: responsivePadding10),
                padding: EdgeInsets.all(responsivePadding20),
                decoration: BoxDecoration(
                    color: ColorConstants().white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                          offset: const Offset(0, 0),
                          blurRadius: 9,
                          spreadRadius: 1,
                          color:
                              ColorConstants().secondaryColor.withOpacity(0.25))
                    ]),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      service['title'],
                      style: TextStyle(
                          fontSize: responsiveFontSize13,
                          fontWeight: FontWeight.w600,
                          color: ColorConstants().secondaryColor),
                    ),
                    Text(
                      "15-Oct-24",
                      style: TextStyle(
                          fontSize: responsiveFontSize13,
                          fontWeight: FontWeight.w600,
                          color: ColorConstants().secondaryColor),
                    ),
                    Text(
                      "200\$",
                      style: TextStyle(
                          fontSize: responsiveFontSize13,
                          fontWeight: FontWeight.w600,
                          color: ColorConstants().secondaryColor),
                    ),
                  ],
                ),
              ),
              // ContractDocumentWidget2(
              //   title: service['title'],
              // ),
              const SizedBox(
                height: 50,
              ),
              Center(
                child: TextButtonWidget(
                  buttonWidth: MediaQuery.of(context).size.width * 0.35,
                  onPressed: () {},
                  text: 'waiting seller approuval',
                  fontSize: responsiveFontSize16,
                  padding: 10,
                  hasShadow: false,
                  isFilled: true,
                  buttonColor: ColorConstants().sixColor,
                ),
              ),
              const SizedBox(
                height: 20,
              )
            ],
          ),
        )));
  }
}
