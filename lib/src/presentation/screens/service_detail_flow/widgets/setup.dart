import 'package:canbridge_clean/src/data/models/all_services_response_model.dart';
import 'package:canbridge_clean/src/data/models/gig_model.dart';
import 'package:canbridge_clean/src/presentation/widgets/heading.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../../data/models/service_details_response_model.dart';
import '../../../../dependency_injection/di.dart';
import '../../../widgets/card.dart';
import '../../../widgets/contract_document.dart';
import '../service_detail_controller.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart' as pdf;

class SetupWidget extends StatelessWidget {
  SetupWidget({
    super.key,
  });

  final ServiceDetailController serviceDetailController = Get.put(
    ServiceDetailController(
      serviceDetailRepo: getIt(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Obx(
      () {
        return Column(
          children: [
            CardWidget(
              title: serviceDetailController
                      .addServiceResponseModel.value.data?.title ??
                  "",
              description: serviceDetailController
                      .addServiceResponseModel.value.data?.description ??
                  "",
            ),
            (serviceDetailController
                            .addServiceResponseModel.value.data?.subServices ==
                        null ||
                    serviceDetailController.addServiceResponseModel.value.data
                            ?.subServices?.isEmpty ==
                        true)
                ? const SizedBox.shrink()
                : Column(
                    children: [
                      for (int index = 0;
                          index <
                              (serviceDetailController.addServiceResponseModel
                                      .value.data?.subServices?.length ??
                                  0);
                          index++)
                        Column(
                          children: [
                            Container(
                              margin: EdgeInsets.only(
                                left: responsivePadding20,
                                right: responsivePadding20,
                                top: responsivePadding10,
                                bottom: responsivePadding10,
                              ),
                              padding: EdgeInsets.all(
                                responsivePadding20,
                              ),
                              decoration: BoxDecoration(
                                color: ColorConstants().white,
                                borderRadius: BorderRadius.circular(10),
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
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    serviceDetailController
                                            .addServiceResponseModel
                                            .value
                                            .data
                                            ?.subServices?[index]
                                            .title ??
                                        "",
                                    style: TextStyle(
                                      fontSize: responsiveFontSize13,
                                      fontWeight: FontWeight.w600,
                                      color: ColorConstants().secondaryColor,
                                    ),
                                  ),
                                  Text(
                                    (serviceDetailController
                                                    .addServiceResponseModel
                                                    .value
                                                    .data
                                                    ?.subServices?[index]
                                                    .price !=
                                                null &&
                                            (serviceDetailController
                                                    .addServiceResponseModel
                                                    .value
                                                    .data
                                                    ?.subServices?[index]
                                                    .price!
                                                    .isNotEmpty ??
                                                false))
                                        ? "\$ ${double.parse(serviceDetailController.addServiceResponseModel.value.data?.subServices?[index].price ?? '0').toInt().toString()}"
                                        : "\$0",
                                    style: TextStyle(
                                      fontSize: responsiveFontSize13,
                                      fontWeight: FontWeight.w600,
                                      color: ColorConstants().secondaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            /*ContractDocumentWidget(
                              // proof: serviceDetailController
                              //         .addServiceResponseModel
                              //         .value
                              //         .data
                              //         ?.proof ??
                              //     "",
                              status: subService?.status ?? "",
                              // Ensure this passes the correct data
                              title: subService?.title ?? "",
                              // Substituted with subService's title
                              completionDate: serviceDetailController
                                      .addServiceResponseModel
                                      .value
                                      .data
                                      ?.endDate ??
                                  "", // Adjust this accordingly
                            ),*/
                          ],
                        )
                    ],
                  ),
            const SizedBox(
              height: 20,
            ),
            // Navigation controls for multi-service flow (previous/next/finalise)
            Obx(() {
              final len = serviceDetailController.selectedSubServices.length;
              final idx = serviceDetailController.currentServiceIndex.value;
              if (len <= 1) return const SizedBox.shrink();
              if (!(serviceDetailController.activeStep.value == 1 ||
                  serviceDetailController.activeStep.value == 2 ||
                  serviceDetailController.activeStep.value == 3)) {
                return const SizedBox.shrink();
              }

              return Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: responsivePadding20, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: idx > 0
                          ? () {
                              serviceDetailController.currentServiceIndex.value--;
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: ColorConstants().secondaryColor),
                      child: const Text('Previous service'),
                    ),
                    ElevatedButton(
                      onPressed: idx < len - 1
                          ? () {
                              serviceDetailController.currentServiceIndex.value++;
                            }
                          : () {
                              // last -> finalize booking
                              serviceDetailController.activeStep.value++;
                            },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: ColorConstants().primaryColor),
                      child: Text(idx < len - 1 ? 'Next service' : 'Finalise booking'),
                    ),
                  ],
                ),
              );
            }),
            serviceDetailController.addServiceResponseModel.value.data?.proof
                            ?.isEmpty ==
                        true ||
                    serviceDetailController
                            .addServiceResponseModel.value.data?.proof ==
                        "" ||
                    serviceDetailController
                            .addServiceResponseModel.value.data?.proof ==
                        null
                ? Center(
                    child: Text(
                      "No proof has been shared",
                      style: TextStyle(
                          color: ColorConstants().secondaryColor,
                          fontSize: responsiveFontSize12,
                          fontWeight: FontWeight.w400),
                    ),
                  )
                : Container(
                    height: 200,
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                    ),
                    margin: const EdgeInsets.only(top: 10),
                    child: serviceDetailController
                            .addServiceResponseModel.value.data!.proof
                            .toString()
                            .endsWith('.pdf')
                        ? pdf.PDFView(
                            filePath: serviceDetailController
                                .addServiceResponseModel.value.data!.proof,
                            enableSwipe: true,
                            swipeHorizontal: true,
                            autoSpacing: false,
                            pageFling: true,
                          )
                        // Show image if proof is not a PDF
                        : Image.network(
                            serviceDetailController.addServiceResponseModel
                                    .value.data!.proof ??
                                "",
                            fit: BoxFit.cover,
                          ),
                  ),
            const SizedBox(
              height: 20,
            ),
            Container(
              width: MediaQuery.of(context).size.width,
              margin: EdgeInsets.only(
                left: responsivePadding20,
                right: responsivePadding20,
                top: responsivePadding10,
                bottom: responsivePadding10,
              ),
              padding: EdgeInsets.all(
                responsivePadding20,
              ),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HeadingWidget(
                    title: "Terms and Conditions",
                    color: ColorConstants().primaryColor,
                  ),
                  if (serviceDetailController.addServiceResponseModel.value.data
                          ?.termsAndConditions !=
                      null)
                    for (int index = 0;
                        index <
                            (serviceDetailController.addServiceResponseModel
                                    .value.data?.termsAndConditions?.length ??
                                0);
                        index++)
                      Text(
                        serviceDetailController.addServiceResponseModel.value
                                .data?.termsAndConditions?[index].description ??
                            "",
                      ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
