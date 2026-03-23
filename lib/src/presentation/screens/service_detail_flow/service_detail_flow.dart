import 'dart:developer';
import 'dart:io';

import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/core/question.dart';
import 'package:canbridge_clean/src/data/models/all_services_response_model.dart';
import 'package:canbridge_clean/src/data/models/gig_model.dart';
import 'package:canbridge_clean/src/dependency_injection/di.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/negotiating_order_details_screen.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/negotiating_widgets/payment_page.dart';
import 'package:canbridge_clean/src/presentation/screens/service_detail_flow/service_detail_controller.dart';
import 'package:canbridge_clean/src/presentation/screens/service_detail_flow/widgets/service_detail.dart';
import 'package:canbridge_clean/src/presentation/styling/inputs.dart';
import 'package:canbridge_clean/src/presentation/widgets/full_screen_loader.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_clean/src/routes/custom_page_route.dart';
import 'package:easy_stepper/easy_stepper.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../../main.dart';
import '../../../data/models/service_details_response_model.dart';
import '../../widgets/heading.dart';
import '../../widgets/text_button.dart';
import '../order_history/order_history.dart';
import 'widgets/contract.dart';
import 'widgets/setup.dart';

class ServiceDetailFlowScreen extends StatefulWidget {
  ServiceDetailFlowScreen({
    super.key,
    required this.id,
  });

  int id;

  @override
  State<ServiceDetailFlowScreen> createState() =>
      _ServiceDetailFlowScreenState();
}

class _ServiceDetailFlowScreenState extends State<ServiceDetailFlowScreen> {
  final ServiceDetailController serviceDetailController = Get.put(
    ServiceDetailController(
      serviceDetailRepo: getIt(),
    ),
  );
  bool load = false;
  @override
  void initState() {
    super.initState();
    serviceDetailController.getServiceDetails(
      id: widget.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      //floatingActionButton: QuestionMarkFAB(),
      backgroundColor: ColorConstants().white,
      body: SafeArea(
        child: Obx(
          () {
            return FullScreenLoader(
              isLoading: serviceDetailController.bookServiceLoading.value ||
                  serviceDetailController.serviceDetailsLoading.value,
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
                              if (serviceDetailController.activeStep > 0) {
                                serviceDetailController.activeStep.value--;
                              } else {
                                Get.delete<ServiceDetailController>();
                                // serviceDetailController.fileName?.value = "";
                                // serviceDetailController.selectedFile.value =
                                //     File("");
                                // for (var controller in serviceDetailController
                                //     .termsController) {
                                //   controller.clear();
                                // }
                                // serviceDetailController.activeStep.value = 0;
                                Navigator.pop(context);
                              }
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
                            title: serviceDetailController.activeStep.value < 4
                                ? 'Service Detail'
                                : "Setup",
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
                    if (serviceDetailController.activeStep.value == 0)
                      ServiceDetailWidget(),
                    /*if (serviceDetailController.activeStep.value == 1)
                      ContractWidget1(),*/
                    if (serviceDetailController.activeStep.value == 1)
                      const ContractWidgetservices(),
                    if (serviceDetailController.activeStep.value == 2)
                      const ContractWidgetterms(),
                    if (serviceDetailController.activeStep.value == 3)
                      SetupWidget(),
                    if (serviceDetailController.activeStep.value == 2)
                      Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 6,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Selected Options',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          // Iterate through selected options and display them
                                          ...serviceDetailController
                                              .selectedSubServices
                                              .asMap() // Convert to map to access index
                                              .entries // Access entries of map (index and option)
                                              .map((entry) {
                                            int index = entry.key;
                                            var option = entry.value;

                                            double priceToDisplay =
                                                option.price ??
                                                    0.0; // Default price

                                            // Initialize priceIndex for dynamically using prices for category 1
                                            int priceIndex = 0;

                                            // Check for services with category 1
                                            /* if (option.category?.id == 1) {
                                              if (priceIndex <
                                                  serviceDetailController
                                                      .prices.length) {
                                                priceToDisplay =
                                                    serviceDetailController
                                                        .prices[priceIndex];
                                                priceIndex++; // Move to the next index for the next category 1 service
                                              }
                                            }*/

                                            // Prepare the display index to control the service ordering (you wanted index 1 as index 5)
                                            int displayIndex = index;
                                            /* if (option.category?.id == 1) {
                                              // Only for category 1, switch the position
                                              if (index == 1) {
                                                displayIndex = 4;
                                              }
                                            }*/

                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 8.0),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                        option.title ?? "",
                                                        style: TextStyle(
                                                          fontSize:
                                                              responsiveFontSize15,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                      /*  if (option.category?.id ==
                                                          1) // Check for category ID 1
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(
                                                                  top: 4.0),
                                                          child: Text(
                                                            "The price per km is €${option.price}", // Explanatory text for category 1
                                                            style: TextStyle(
                                                              fontSize:
                                                                  responsiveFontSize13,
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                        ),*/
                                                    ],
                                                  ),
                                                  Text(
                                                    serviceDetailController.selectedSubServices.length > 1
                                                        ? "Net €${priceToDisplay.toStringAsFixed(2)}"
                                                        : "€${priceToDisplay.toStringAsFixed(2)}",
                                                    style: TextStyle(
                                                      fontSize:
                                                          responsiveFontSize15,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: ColorConstants()
                                                          .primaryColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }), // Convert MapEntries to List<Widget>

                                          const SizedBox(height: 24),

                                          // Payment Breakdown Section
                                          const Divider(),
                                          const SizedBox(height: 16),
                                          const Text(
                                            'Payment Summary',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Total amount:',
                                                style: TextStyle(
                                                  fontSize:
                                                      responsiveFontSize15,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.grey[700],
                                                ),
                                              ),
                                              Text(
                                                "€${serviceDetailController.calculateTotalPrice().toStringAsFixed(2)}",
                                                style: TextStyle(
                                                  fontSize:
                                                      responsiveFontSize15,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Paid now (10%):',
                                                style: TextStyle(
                                                  fontSize:
                                                      responsiveFontSize15,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.grey[700],
                                                ),
                                              ),
                                              Text(
                                                "€${(serviceDetailController.calculateTotalPrice() * 0.1).toStringAsFixed(2)}",
                                                style: TextStyle(
                                                  fontSize:
                                                      responsiveFontSize15,
                                                  fontWeight: FontWeight.w600,
                                                  color: ColorConstants()
                                                      .primaryColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Remaining to pay (90%):',
                                                style: TextStyle(
                                                  fontSize:
                                                      responsiveFontSize15,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.grey[700],
                                                ),
                                              ),
                                              Text(
                                                "€${(serviceDetailController.calculateTotalPrice() * 0.9).toStringAsFixed(2)}",
                                                style: TextStyle(
                                                  fontSize:
                                                      responsiveFontSize15,
                                                  fontWeight: FontWeight.w600,
                                                  color: ColorConstants()
                                                      .primaryColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 24),

                                          // Total Payable Section
                                          const Divider(),
                                          const SizedBox(height: 16),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              const Text(
                                                'Total to pay now:',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 20,
                                                  color: Colors.black,
                                                ),
                                              ),
                                              Text(
                                                "€${(serviceDetailController.calculateTotalPrice() * 0.1).toStringAsFixed(2)}",
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 22,
                                                  color: ColorConstants()
                                                      .primaryColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 16),

                                          // Final Note
                                          Text(
                                            'You pay 10% of the total amount now. The remainder will be due later.',
                                            style: TextStyle(
                                              fontSize: responsiveFontSize13,
                                              color: Colors.grey,
                                            ),
                                          )
                                        ])),
                                const SizedBox(height: 16),
                                const Text(
                                  'Card Information',
                                  style: TextStyle(
                                    fontSize: FontSizes.large,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                // Stripe CardField wrapped in a container for checkout-cart styling
                                SizedBox(
                                  height: 60,
                                  child: CardField(
                                    onCardChanged: (card) {
                                      if (card != null && card.complete) {
                                        print("Stripe Card details are complete");
                                      }
                                    },
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      hintText: 'Enter your card details',
                                    ),
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontSize: responsiveFontSize16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                )
                              ])),
                    /*  Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.0),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 6,
                                offset: Offset(0, 3),
                              ),
                            ],
                            border: Border.all(
                              color:
                                  Colors.grey.withOpacity(0.3), // Border color
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12.0, vertical: 8.0),
                            child: CardField(
                              decoration: InputDecoration(
                                labelText: 'Card Details',
                                labelStyle: TextStyle(
                                  color: Colors.blueGrey[700],
                                  fontSize: responsiveFontSize14.0,
                                  fontWeight: FontWeight.w500,
                                ),
                                hintText: 'Enter your card number',
                                hintStyle: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: responsiveFontSize13.0,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.0),
                                  borderSide: BorderSide(
                                    color: Colors
                                        .transparent, // Removing default border
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.0),
                                  borderSide: BorderSide(
                                    color:
                                        Colors.blue, // Highlight color on focus
                                    width: 1.5,
                                  ),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 12.0,
                                  horizontal: 15.0,
                                ),
                              ),
                              onCardChanged: (card) {
                                if (card != null && card.complete) {
                                  print("Card details are complete");
                                }
                              },
                            ),
                          ),
                        ),
                      ),*/
                    const SizedBox(
                      height: 20,
                    ),
                    EasyStepper(
                      activeStep: serviceDetailController.activeStep.value,
                      stepBorderRadius: 15,
                      borderThickness: 2,
                      stepRadius: 20,
                      finishedStepBorderColor: ColorConstants().primaryColor,
                      finishedStepTextColor: ColorConstants().primaryColor,
                      finishedStepBackgroundColor:
                          ColorConstants().primaryColor,
                      activeStepIconColor: ColorConstants().primaryColor,
                      showLoadingAnimation: false,
                      showStepBorder: false,
                      stepShape: StepShape.circle,
                      steps: [
                        EasyStep(
                          customStep: Container(
                              width: 80,
                              alignment: Alignment.center,
                              color:
                                  serviceDetailController.activeStep.value >= 0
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
                            color: serviceDetailController.activeStep.value >= 1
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
                            color: serviceDetailController.activeStep.value >= 2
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
                      ],
                      // onStepReached: (index) {
                      //   serviceDetailController.activeStep.value = index;
                      // },
                    ),
                    Center(
                        child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (serviceDetailController.activeStep.value != 0)
                          TextButtonWidget(
                            buttonWidth:
                                MediaQuery.of(context).size.width * 0.35,
                            onPressed: () async {
                              serviceDetailController.activeStep.value--;
                            },
                            text: 'back',
                            fontSize: responsiveFontSize15,
                            padding: 10,
                            hasShadow: false,
                            isFilled: true,
                            buttonColor: ColorConstants().primaryColor,
                          ),
                        if (!load)
                          TextButtonWidget(
                            buttonWidth:
                                MediaQuery.of(context).size.width * 0.35,
                            onPressed: () async {
                              handleStep();
                              /* if (serviceDetailController.activeStep.value ==
                                  2) {
                                print(
                                    serviceDetailController.visibleCount.value);
                                print(serviceDetailController
                                    .termsController.length);
                                if (serviceDetailController
                                        .termsController.length <=
                                    serviceDetailController
                                        .visibleCount.value) {
                                  setState(() {
                                    load = true;
                                  });
                                  String? customerId =
                                      await serviceDetailController
                                          .getOrCreateCustomer(
                                    email: "jaafar2.ahmed@example.com",
                                    name: "Jaafar2 Ahmed",
                                    phone: "+1234767890",
                                  );

                                  if (customerId != null) {
                                    // Create a Payment Method
                                    String? paymentMethodId =
                                        await serviceDetailController
                                            .createPaymentMethod();

                                    if (paymentMethodId != null) {
                                      // Make Payment directly with existing Payment Method
                                      bool result =
                                          await serviceDetailController
                                              .makePayment(
                                        id: widget.id,
                                      );
                                      if (serviceDetailController
                                              .addServiceResponseModel
                                              .value
                                              .data !=
                                          null) {
                                        if (result) {
                                          int tempid = serviceDetailController
                                                  .addServiceResponseModel
                                                  .value
                                                  .data
                                                  ?.id ??
                                              0;
                                          Navigator.pop(context);
                                          navigatorKey.currentState?.push(
                                            CustomPageRoute(
                                              child:
                                                  NegotiatingOrderDetailsScreen(
                                                      id: tempid),
                                            ),
                                          );
                                        } else {
                                          setState(() {
                                            load = false;
                                          });
                                          return toastWidget(
                                            message:
                                                "couldn't create your order , please try again",
                                            isError: true,
                                          );
                                        }
                                      } else {
                                        setState(() {
                                          load = false;
                                        });
                                        toastWidget(
                                          message:
                                              "serviceDetailController.addServiceResponseModel.value.data is null",
                                          isError: true,
                                        );
                                      }
                                    } else {
                                      setState(() {
                                        load = false;
                                      });
                                      toastWidget(
                                        message:
                                            "❌ Failed to create payment method.",
                                        isError: true,
                                      );
                                      print(
                                          "❌ Failed to create payment method.");
                                    }
                                  } else {
                                    setState(() {
                                      load = false;
                                    });
                                    toastWidget(
                                      message: "❌ Failed to create customer.",
                                      isError: true,
                                    );
                                    print("❌ Failed to create customer.");
                                  }
                                } else {
                                  setState(() {
                                    load = false;
                                  });
                                  return toastWidget(
                                    message:
                                        "please read all terms and condition",
                                    isError: true,
                                  );
                                }
                                setState(() {
                                  load = false;
                                });
                              } else if (serviceDetailController
                                      .activeStep.value ==
                                  3) {
                              } else if (serviceDetailController
                                      .activeStep.value ==
                                  0) {
                                print(serviceDetailController
                                    .selectedSubServices.length);
                                if (serviceDetailController
                                        .selectedSubServices.length ==
                                    0) {
                                  toastWidget(
                                    message: "please select at least 1 service",
                                    isError: true,
                                  );
                                } else {
                                  if (serviceDetailController
                                      .hasCategoryOne()) {
                                    serviceDetailController.fetchAllPrices();
                                    serviceDetailController.activeStep.value++;
                                  }
                                  serviceDetailController.activeStep.value++;
                                }
                              } else {
                                serviceDetailController.fetchAllPrices();
                                serviceDetailController.activeStep.value++;
                              }*/
                            },
                            text: (serviceDetailController.activeStep.value == 2 &&
                                serviceDetailController.selectedSubServices.length > 1 &&
                                serviceDetailController.currentServiceIndex.value ==
                                  serviceDetailController.selectedSubServices.length -
                                    1)
                              ? 'Finalise booking'
                              : (serviceDetailController.activeStep.value == 2
                                ? 'Confirm and pay'
                                : 'Next'),
                            fontSize: responsiveFontSize15,
                            padding: 10,
                            hasShadow: false,
                            isFilled: true,
                            buttonColor:
                                (serviceDetailController.activeStep.value ==
                                            2 &&
                                        serviceDetailController
                                                .termsController.length >
                                            serviceDetailController
                                                .visibleCount.value)
                                    ? ColorConstants().grey
                                    : ColorConstants().primaryColor,
                          ),
                        if (load)
                          Center(
                            child: Container(
                                width: 100,
                                height: 40,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: ColorConstants().primaryColor,
                                      width: 2), // Red border
                                  borderRadius: BorderRadius.circular(
                                      10), // Border radius of 10
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                      top: 5,
                                      bottom: 5), // 5 padding top & bottom
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: ColorConstants()
                                          .primaryColor, // Red loading indicator
                                    ),
                                  ),
                                )),
                          )
                      ],
                    )),
                    const SizedBox(
                      height: 30,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  bool compareDates(String startDate, String completeDate) {
    try {
      // Parse the strings into DateTime objects
      DateTime start = DateTime.parse(startDate);
      DateTime complete = DateTime.parse(completeDate);

      // Compare the dates
      if (complete.isAfter(start)) {
        return true;
      } else if (complete.isBefore(start)) {
        return false;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<void> handleStep() async {
    switch (serviceDetailController.activeStep.value) {
      case 2:
        await _handleStep2();
        break;
      case 3:
        // Add the logic for Step 3 here if needed
        break;
      case 0:
        await _handleStep0();
        break;
      default:
        await _handleDefaultStep();
    }
  }

  Future<void> _handleStep2() async {
    print(serviceDetailController.visibleCount.value);
    print(serviceDetailController.termsController.length);
    if (!load) {
      if (serviceDetailController.termsController.length <=
          serviceDetailController.visibleCount.value) {
        setState(() {
          load = true;
        });

        // Create customer and handle payment process
        String? customerId = await _createCustomer();
        if (customerId != null) {
          String? paymentMethodId = await _createPaymentMethod();
          if (paymentMethodId != null) {
            bool paymentResult = await _makePayment();
            if (paymentResult) {
              await _navigateToOrderDetails();
            } else {
              _showErrorToast("Couldn't create your order, please try again.");
            }
          } else {
            _showErrorToast("❌ Failed to create payment method.");
          }
        } else {
          _showErrorToast("❌ Failed to create customer.");
        }
      } else {
        _showErrorToast("Please read all terms and conditions.");
      }

      setState(() {
        load = false;
      });
    }
  }

  Future<String?> _createCustomer() async {
    return await serviceDetailController.getOrCreateCustomer(
      email: "jaafar2.ahmed@example.com",
      name: "Jaafar2 Ahmed",
      phone: "+1234767890",
    );
  }

  Future<String?> _createPaymentMethod() async {
    return await serviceDetailController.createPaymentMethod();
  }

  Future<bool> _makePayment() async {
    return await serviceDetailController.makePayment(id: widget.id);
  }

  Future<void> _navigateToOrderDetails() async {
    int tempid =
        serviceDetailController.addServiceResponseModel.value.data?.id ?? 0;
    Navigator.pop(context);
    navigatorKey.currentState?.push(
      CustomPageRoute(
        child: NegotiatingOrderDetailsScreen(id: tempid),
      ),
    );
  }

  void _showErrorToast(String message) {
    setState(() {
      load = false;
    });
    toastWidget(
      message: message,
      isError: true,
    );
  }

  Future<void> _handleStep0() async {
    print(serviceDetailController.selectedSubServices.length);

    if (serviceDetailController.selectedSubServices.isEmpty) {
      _showErrorToast("Please select at least 1 service.");
    } else {
      if (serviceDetailController.hasCategoryOne()) {
        serviceDetailController.fetchAllPrices();
      }
      serviceDetailController.activeStep.value++;
    }
  }

  Future<void> _handleDefaultStep() async {
    serviceDetailController.fetchAllPrices();
    serviceDetailController.activeStep.value++;
  }
}
