import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/presentation/screens/service_detail/widgets/sub_service.dart';
import 'package:canbridge_clean/src/presentation/widgets/contact.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../main.dart';
import '../../../routes/custom_page_route.dart';
import '../../widgets/heading.dart';
import '../../widgets/text_button.dart';
import '../contract/contract.dart';

class ServiceDetailScreen extends StatelessWidget {
  ServiceDetailScreen({
    super.key,
    required this.service,
  });

  static const routeName = "/Service-Detail-Screen";
  Map service;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants().white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      title: 'Service Detail',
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                        left: responsivePadding20, right: responsivePadding20),
                    child: HeadingWidget(
                      color: ColorConstants().primaryColor,
                      title: service['title'],
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.star, // Use a star icon for the rating
                        color: Colors.yellow,
                        size: 20, // Adjust size as needed
                      ),
                      Text(
                        /*servicesData.provider?.rating
                                      ?.toStringAsFixed(1) ??*/
                        "0.0", // Assuming you have a rating field
                        style: TextStyle(
                          fontSize: responsiveFontSize14,
                          color: ColorConstants().secondaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: responsivePadding20,
                  right: responsivePadding20,
                ),
                child: Text(
                  service['description'],
                  style: TextStyle(
                    fontSize: responsiveFontSize14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: responsivePadding20,
                  right: responsivePadding20,
                ),
                child: const ContactWidget(
                  providerid: '0',
                  providerName: "dummy",
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                    left: responsivePadding20, right: responsivePadding20),
                child: HeadingWidget(
                  color: ColorConstants().secondaryColor,
                  title: 'Sub Service',
                ),
              ),
              for (int index = 0;
                  index < service['sub_services'].length;
                  index++)
                SubServiceWidget(
                  subService: service['sub_services'][index],
                ),
              const SizedBox(
                height: 10,
              ),
              Center(
                child: TextButtonWidget(
                  buttonWidth: MediaQuery.of(context).size.width * 0.35,
                  onPressed: () {
                    navigatorKey.currentState?.push(
                      CustomPageRoute(
                        child: ContractScreen(
                          service: service,
                        ),
                      ),
                    );
                  },
                  text: 'Continue',
                  fontSize: responsiveFontSize15,
                  padding: 10,
                  hasShadow: false,
                  isFilled: true,
                  buttonColor: ColorConstants().primaryColor,
                ),
              ),
              const SizedBox(
                height: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
