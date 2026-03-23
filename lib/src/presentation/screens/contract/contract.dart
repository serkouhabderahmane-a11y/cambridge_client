import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/presentation/screens/contract/widgets/date.dart';
import 'package:canbridge_clean/src/presentation/screens/setup/setup.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../main.dart';
import '../../../routes/custom_page_route.dart';
import '../../widgets/text_button.dart';
import '../../widgets/text_field.dart';

class ContractScreen extends StatelessWidget {
  ContractScreen({super.key, required this.service});

  Map service;
  static const routeName = "/Contract-Screen";

  final TextEditingController termsController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants().white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: MediaQuery.of(context).size.height * 0.2,
                width: MediaQuery.of(context).size.width,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/contract.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
                alignment: Alignment.topLeft,
                child: InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: 50,
                    height: 50,
                    margin: EdgeInsets.all(responsivePadding20),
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
              ),
              const SizedBox(
                height: 20,
              ),
              Container(
                padding: EdgeInsets.all(responsivePadding20),
                margin: EdgeInsets.only(
                    left: responsivePadding20, right: responsivePadding20),
                decoration: BoxDecoration(
                    color: ColorConstants().white,
                    borderRadius: BorderRadius.circular(5),
                    boxShadow: [
                      BoxShadow(
                          color:
                              ColorConstants().secondaryColor.withOpacity(0.25),
                          offset: const Offset(0, 0),
                          blurRadius: 9,
                          spreadRadius: 1)
                    ]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Date",
                      style: TextStyle(
                          color: ColorConstants().secondaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: responsiveFontSize18),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Start Date",
                              style: TextStyle(
                                  color: ColorConstants()
                                      .secondaryColor
                                      .withOpacity(0.5),
                                  fontSize: responsiveFontSize12),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            DateWidget(
                              date: "Oct 12, 2024",
                            )
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Completion Date",
                              style: TextStyle(
                                  color: ColorConstants()
                                      .secondaryColor
                                      .withOpacity(0.5),
                                  fontSize: responsiveFontSize12),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            DateWidget(
                              date: "Oct 12, 2024",
                            )
                          ],
                        )
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Container(
                padding: EdgeInsets.all(responsivePadding20),
                margin: EdgeInsets.only(
                    left: responsivePadding20, right: responsivePadding20),
                decoration: BoxDecoration(
                    color: ColorConstants().white,
                    borderRadius: BorderRadius.circular(5),
                    boxShadow: [
                      BoxShadow(
                          color:
                              ColorConstants().secondaryColor.withOpacity(0.25),
                          offset: const Offset(0, 0),
                          blurRadius: 9,
                          spreadRadius: 1)
                    ]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Proof",
                      style: TextStyle(
                          color: ColorConstants().secondaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: responsiveFontSize18),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Container(
                      height: 100,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: ColorConstants()
                                  .secondaryColor
                                  .withOpacity(0.4))),
                      child: Text(
                        "PDFs, images, or Word documents 1",
                        style: TextStyle(
                            color: ColorConstants()
                                .secondaryColor
                                .withOpacity(0.4),
                            fontSize: responsiveFontSize12,
                            fontWeight: FontWeight.w400),
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Container(
                margin: EdgeInsets.only(
                    left: responsivePadding20, right: responsivePadding20),
                child: Text(
                  "Terms and Conditions",
                  style: TextStyle(
                      color: ColorConstants().primaryColor,
                      fontWeight: FontWeight.w500,
                      fontSize: responsiveFontSize14),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              Container(
                margin: EdgeInsets.only(
                    left: responsivePadding20, right: responsivePadding20),
                child: TextFieldWidget(
                  filledColor: ColorConstants().thirdColor,
                  hintText: "Terms and Conditions",
                  controller: termsController,
                  isPassword: false,
                  validationFunction: (value) {
                    return null;
                  },
                  textInputType: TextInputType.text,
                  textFieldWidth: MediaQuery.of(context).size.width,
                  onValueChange: (value) {},
                  maxLines: 5,
                  borderCircular: 10,
                  icon: const Icon(Icons.password),
                  showIcon: false,
                  isEnabled: true,
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Center(
                child: TextButtonWidget(
                  buttonWidth: MediaQuery.of(context).size.width * 0.35,
                  onPressed: () {
                    navigatorKey.currentState?.push(
                      CustomPageRoute(
                        child: SetupScreen(
                          service: service,
                        ),
                      ),
                    );
                  },
                  text: 'Continue',
                  fontSize: responsiveFontSize18,
                  padding: responsivePadding10,
                  hasShadow: false,
                  isFilled: true,
                  buttonColor: ColorConstants().primaryColor,
                ),
              ),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
