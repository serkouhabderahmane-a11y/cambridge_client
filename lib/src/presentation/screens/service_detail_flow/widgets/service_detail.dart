import 'package:canbridge_clean/src/data/models/all_services_response_model.dart';
import 'package:canbridge_clean/src/data/models/sub_service_model.dart';
import 'package:canbridge_clean/src/presentation/screens/service_detail_flow/widgets/sub_service.dart';
import 'package:custom_rating_bar/custom_rating_bar.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../../data/models/service_details_response_model.dart';
import '../../../../dependency_injection/di.dart';
import '../../../widgets/contact.dart';
import '../../../widgets/heading.dart';
import '../service_detail_controller.dart';

class ServiceDetailWidget extends StatelessWidget {
  ServiceDetailWidget({
    super.key,
  });

  final ServiceDetailController serviceDetailController = Get.put(
    ServiceDetailController(
      serviceDetailRepo: getIt(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    /* int feedbacksLength = serviceDetailController.serviceDetailsResponseModel
            .value.data?.provider?.feedbacks?.length ??
        0;*/
    return serviceDetailController.serviceDetailsResponseModel.value.data ==
            null
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: MediaQuery.of(context).size.height * 0.65,
                padding: EdgeInsets.all(responsivePadding20),
                decoration: BoxDecoration(
                    color: ColorConstants().fourthColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    )),
                alignment: Alignment.center,
                child: Image.asset(
                  "assets/images/no-record-found.png",
                  width: 300,
                  height: 300,
                ),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      left: responsivePadding20,
                      right: responsivePadding20,
                    ),
                    child: HeadingWidget(
                      title: serviceDetailController
                              .serviceDetailsResponseModel.value.data?.title ??
                          "",
                      color: ColorConstants().secondaryColor,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        /*servicesData.provider?.rating
                                      ?.toStringAsFixed(1) ??*/
                        "( 0.0 ", // Assuming you have a rating field
                        style: TextStyle(
                          fontSize: responsiveFontSize16,
                          color: ColorConstants().secondaryColor,
                        ),
                      ),
                      Icon(
                        Icons.star, // Use a star icon for the rating
                        color: ColorConstants().primaryColor,
                        size: 20, // Adjust size as needed
                      ),
                      Text(
                        /*servicesData.provider?.rating
                                      ?.toStringAsFixed(1) ??*/
                        " )", // Assuming you have a rating field
                        style: TextStyle(
                          fontSize: responsiveFontSize16,
                          color: ColorConstants().secondaryColor,
                        ),
                      ),
                      const SizedBox(
                        width: 16,
                      )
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
                  serviceDetailController.serviceDetailsResponseModel.value.data
                          ?.description ??
                      "",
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
                child: ContactWidget(
                  providerid: /*serviceDetailController
                      .serviceDetailsResponseModel.value.data!.provider!.id
                      .toString()*/
                      "1",
                  providerName: serviceDetailController
                          .serviceDetailsResponseModel
                          .value
                          .data!
                          .provider
                          ?.fullName ??
                      "",
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: responsivePadding20,
                  right: responsivePadding20,
                ),
                child: HeadingWidget(
                  title: 'Choose the services you need:',
                  color: ColorConstants().secondaryColor,
                ),
              ),
              for (int index = 0;
                  index <
                      serviceDetailController.serviceDetailsResponseModel.value
                          .data!.subServices!.length;
                  index++)
                SubServiceWidget(
                  subService: serviceDetailController
                      .serviceDetailsResponseModel
                      .value
                      .data!
                      .subServices![index],
                  index: index,
                ),
            ],
          );
  }
}
/*
   Container(
                margin: EdgeInsets.only(
                  left: responsivePadding20,
                  right: responsivePadding20,
                  top: responsivePadding10,
                ),
                padding: EdgeInsets.all(responsivePadding20),
                decoration: BoxDecoration(
                    color: ColorConstants().white,
                    boxShadow: [
                      BoxShadow(
                        offset: const Offset(0, 0),
                        spreadRadius: 1,
                        blurRadius: 9,
                        color:
                            ColorConstants().secondaryColor.withOpacity(0.25),
                      ),
                    ],
                    borderRadius: BorderRadius.circular(10)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Review",
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: responsiveFontSize18,
                          color: ColorConstants().secondaryColor),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Container(
                      padding: EdgeInsets.all(responsivePadding15),
                      decoration: BoxDecoration(
                          color:
                              ColorConstants().secondaryColor.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(5)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          RatingBar.readOnly(
                            filledIcon: Icons.star,
                            size: 24,
                            emptyIcon: Icons.star_border,
                            initialRating: serviceDetailController
                                    .serviceDetailsResponseModel
                                    .value
                                    .data
                                    ?.provider
                                    ?.feedbackAvgRating
                                    ?.toDouble() ??
                                0.0,
                            maxRating: 5,
                          ),
                          const SizedBox(
                            width: 20,
                          ),
                          Text(
                            "$feedbacksLength Review",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: responsiveFontSize14,
                              color: ColorConstants().secondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    for (int index = 0; index < feedbacksLength; index++)
                      Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipOval(
                                child: SizedBox.fromSize(
                                  size:
                                      const Size.fromRadius(20), // Image radius
                                  child: serviceDetailController
                                              .serviceDetailsResponseModel
                                              .value
                                              .data
                                              ?.provider
                                              ?.profilePicture ==
                                          null
                                      ? Image.asset(
                                          'assets/images/profile.jpg',
                                          fit: BoxFit.cover,
                                        )
                                      : Image.network(
                                          serviceDetailController
                                                  .serviceDetailsResponseModel
                                                  .value
                                                  .data
                                                  ?.provider
                                                  ?.profilePicture ??
                                              "",
                                          fit: BoxFit.cover,
                                        ),
                                ),
                              ),
                              const SizedBox(
                                width: 20,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    serviceDetailController
                                            .serviceDetailsResponseModel
                                            .value
                                            .data
                                            ?.provider
                                            ?.fullName ??
                                        "",
                                    style: TextStyle(
                                      fontSize: responsiveFontSize14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(
                                    width:
                                        MediaQuery.of(context).size.width * 0.4,
                                    child: Text(
                                      serviceDetailController
                                              .serviceDetailsResponseModel
                                              .value
                                              .data
                                              ?.provider
                                              ?.feedbacks?[index]
                                              .content ??
                                          "",
                                      style: TextStyle(
                                        fontSize:
                                            responsiveFontSize12,
                                      ),
                                    ),
                                  )
                                ],
                              ),
                              const Spacer(),
                              RatingBar.readOnly(
                                filledIcon: Icons.star,
                                emptyIcon: Icons.star_border,
                                size: 20,
                                initialRating: serviceDetailController
                                        .serviceDetailsResponseModel
                                        .value
                                        .data
                                        ?.provider
                                        ?.feedbacks?[index]
                                        .rating
                                        ?.toDouble() ??
                                    0.0,
                                maxRating: 5,
                              ),
                            ],
                          ),
                          Divider(
                            height: 20,
                            color: ColorConstants()
                                .secondaryColor
                                .withOpacity(0.1),
                          )
                        ],
                      )
                  ],
                ),
              ),
              */
