import 'dart:developer';
import 'dart:io';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/dependency_injection/di.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/negotiating_widgets/negotiating_contract_widget.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/negotiating_widgets/negotiating_order_detail_widget.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/order_history_controller.dart';
import 'package:canbridge_clean/src/presentation/widgets/full_screen_loader.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:easy_stepper/easy_stepper.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:get/get.dart';
import '../../../../main.dart';
import '../../widgets/heading.dart';
import '../../widgets/text_button.dart';
import 'negotiating_widgets/negotiating_setup_widget.dart';

class NegotiatingOrderDetailsScreen extends StatefulWidget {
  const NegotiatingOrderDetailsScreen({
    required this.id,
    super.key,
  });

  final int id;

  @override
  State<NegotiatingOrderDetailsScreen> createState() =>
      _ServiceDetailFlowScreenState();
}

class _ServiceDetailFlowScreenState
    extends State<NegotiatingOrderDetailsScreen> {
  final OrderHistoryController controller = Get.put(
    OrderHistoryController(
      ordersRepo: getIt(),
    ),
  );

  @override
  void initState() {
    controller.getOrderDetails(
      id: widget.id,
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants().white,
      body: SafeArea(
        child: Obx(() {
          return FullScreenLoader(
            isLoading: controller.loading.value,
            child: SingleChildScrollView(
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
                            Get.delete<OrderHistoryController>();
                            // serviceDetailController.fileName?.value = "";
                            // serviceDetailController.selectedFile.value =
                            //     File("");
                            // for (var controller in serviceDetailController
                            //     .termsController) {
                            //   controller.clear();
                            // }
                            // serviceDetailController.activeStep.value = 0;
                            Navigator.pop(context);
                          },
                          child: Container(
                            padding: EdgeInsets.all(
                              responsivePadding10,
                            ),
                            decoration: BoxDecoration(
                              color: ColorConstants().secondaryColor,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.arrow_back,
                              color: ColorConstants().white,
                            ),
                          ),
                        ),
                        HeadingWidget(
                          title:
                              controller.orderDetailResponseModel.value.title,
                          color: ColorConstants().secondaryColor,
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
                  /* if (controller.activeStep.value == 0)
                    NegotiatingOrderDetailWidget(
                      orderDetailsModel:
                          controller.orderDetailResponseModel.value,
                    ),
                  /*  if (controller.activeStep.value == 1)
                    NegociatingContractWidget1(),*/
                  if (controller.activeStep.value == 1)
                    NegociatingContractWidgetservices(),
                  if (controller.activeStep.value == 2)
                    NeegotiatingContractWidgetterms(),
                  if (controller.activeStep.value == 3)*/
                  NegotiatingSetupWidget(),
                  const SizedBox(
                    height: 20,
                  ),
                  /* EasyStepper(
                    activeStep: controller.activeStep.value,
                    stepBorderRadius: 15,
                    borderThickness: 2,
                    stepRadius: 20,
                    finishedStepBorderColor: ColorConstants().primaryColor,
                    finishedStepTextColor: ColorConstants().primaryColor,
                    finishedStepBackgroundColor: ColorConstants().primaryColor,
                    activeStepIconColor: ColorConstants().primaryColor,
                    showLoadingAnimation: false,
                    showStepBorder: false,
                    stepShape: StepShape.circle,
                    steps: [
                      EasyStep(
                        customStep: Container(
                            width: 80,
                            alignment: Alignment.center,
                            color: controller.activeStep.value >= 0
                                ? ColorConstants().primaryColor
                                : ColorConstants()
                                    .secondaryColor
                                    .withOpacity(0.5),
                            child: Text(
                              "1",
                              style: TextStyle(
                                color: ColorConstants().white,
                                fontSize: responsiveFontSize15,
                                fontWeight: FontWeight.bold,
                              ),
                            )),
                      ),
                      EasyStep(
                        customStep: Container(
                          width: 80,
                          alignment: Alignment.center,
                          color: controller.activeStep.value >= 1
                              ? ColorConstants().primaryColor
                              : ColorConstants()
                                  .secondaryColor
                                  .withOpacity(0.5),
                          child: Text(
                            "2",
                            style: TextStyle(
                              color: ColorConstants().white,
                              fontSize: responsiveFontSize15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      EasyStep(
                        customStep: Container(
                          width: 80,
                          alignment: Alignment.center,
                          color: controller.activeStep.value >= 2
                              ? ColorConstants().primaryColor
                              : ColorConstants()
                                  .secondaryColor
                                  .withOpacity(0.5),
                          child: Text(
                            "3",
                            style: TextStyle(
                              color: ColorConstants().white,
                              fontSize: responsiveFontSize15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      EasyStep(
                        customStep: Container(
                          width: 80,
                          alignment: Alignment.center,
                          color: controller.activeStep.value == 3
                              ? ColorConstants().primaryColor
                              : ColorConstants()
                                  .secondaryColor
                                  .withOpacity(0.5),
                          child: Text(
                            "4",
                            style: TextStyle(
                              color: ColorConstants().white,
                              fontSize: responsiveFontSize15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      /*  EasyStep(
                        customStep: Container(
                          width: 80,
                          alignment: Alignment.center,
                          color: controller.activeStep.value == 4
                              ? ColorConstants().primaryColor
                              : ColorConstants()
                                  .secondaryColor
                                  .withOpacity(0.5),
                          child: Text(
                            "5",
                            style: TextStyle(
                              color: ColorConstants().white,
                              fontSize: responsiveFontSize15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      )*/
                    ],
                    // onStepReached: (index) {
                    //   log("$index");
                    //   setState(
                    //     () => controller.activeStep.value = index,
                    //   );
                    // },
                  ),
                  Center(
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          if (controller.activeStep.value != 0)
                            TextButtonWidget(
                              buttonWidth:
                                  MediaQuery.of(context).size.width * 0.35,
                              onPressed: () async {
                                controller.activeStep.value--;
                              },
                              text: 'back',
                              fontSize: responsiveFontSize15,
                              padding: 10,
                              hasShadow: false,
                              isFilled: true,
                              buttonColor: ColorConstants().primaryColor,
                            ),
                          TextButtonWidget(
                            buttonWidth:
                                MediaQuery.of(context).size.width * 0.35,
                            onPressed: () async {
                              if (controller.activeStep.value == 3) {
                                print(controller.visibleCount.value);
                                print(controller
                                    .negotiatingTermsController.length);
                                if (controller
                                        .negotiatingTermsController.length <=
                                    controller.visibleCount.value) {
                                  return await controller.bookOrder(
                                    id: widget.id.toString(),
                                    update: true,
                                  );
                                } else {
                                  return toastWidget(
                                    message:
                                        "please read all terms and condition",
                                    isError: true,
                                  );
                                }
                                // serviceDetailController.activeStep.value++;
                                // navigatorKey.currentState?.pushReplacementNamed(
                                //   OrderHistoryScreen.routeName);
                              }

                              if (controller.activeStep.value == 4) {
                                /* navigatorKey.currentState?.pushReplacementNamed(
                            OrderHistoryScreen.routeName,
                          );*/
                              } else {
                                controller.activeStep.value++;
                              }
                              /* if (controller.activeStep.value == 1) {
                          return await controller.bookOrder(
                            id: widget.id.toString(),
                            update: true,
                          );
                        }

                        if (controller.activeStep.value == 2) {
                          controller.activeStep.value = 0;
                        } else {
                          controller.activeStep.value++;
                        }*/
                            },
                            text: controller.activeStep.value == 2
                                ? controller.orderDetailResponseModel.value
                                            .status ==
                                        "draft"
                                    ? "Confirm"
                                    : "Proceed to payment"
                                : 'Next',
                            fontSize: responsiveFontSize15,
                            padding: 10,
                            hasShadow: false,
                            isFilled: true,
                            buttonColor: ColorConstants().primaryColor,
                          )
                        ]),
                  ),*/
                  const SizedBox(
                    height: 30,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
