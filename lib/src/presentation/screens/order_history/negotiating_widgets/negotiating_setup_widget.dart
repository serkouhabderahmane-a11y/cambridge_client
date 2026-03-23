import 'dart:convert';

import 'package:canbridge_clean/src/data/models/all_services_response_model.dart';
import 'package:canbridge_clean/src/data/models/gig_model.dart';
import 'package:canbridge_clean/src/data/models/order_detail_response_model.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/negotiating_order_details_screen.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/negotiating_widgets/negociating_subservice.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/negotiating_widgets/negotiating_contract_widget.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/order_history_controller.dart';
import 'package:canbridge_clean/src/presentation/screens/travel_service/travel_service.dart';
import 'package:canbridge_clean/src/presentation/widgets/contact.dart';
import 'package:canbridge_clean/src/presentation/widgets/heading.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_clean/src/routes/custom_page_route.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:http/http.dart' as http;

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../../data/models/add_service_response_model.dart';
import '../../../../dependency_injection/di.dart';
import '../../../widgets/card.dart';
import '../../../widgets/contract_document.dart';
import '../../service_detail_flow/service_detail_controller.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart' as pdf;

class NegotiatingSetupWidget extends StatelessWidget {
  NegotiatingSetupWidget({
    super.key,
  });
  final OrderHistoryController orderDetailsModel = Get.put(
    OrderHistoryController(
      ordersRepo: getIt(),
    ),
  );
  Map<String, dynamic>? paymentIntent;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          /* margin: EdgeInsets.only(
            left: responsivePadding20,
            right: responsivePadding20,
            top: responsivePadding10,
            bottom: responsivePadding10,
          ),*/
          padding: EdgeInsets.symmetric(
            horizontal: responsivePadding20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ContactWidget(
                providerid: orderDetailsModel
                    .orderDetailResponseModel.value.provider.id
                    .toString(),
                providerName: orderDetailsModel
                    .orderDetailResponseModel.value.provider.fullName,
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                children: [
                  Icon(
                    Icons.star, // Use any icon you prefer
                    color: ColorConstants()
                        .primaryColor, // Icon color matching your primary color
                    size: 24, // Adjust the size of the icon
                  ),
                  const SizedBox(width: 8), // Space between icon and title
                  HeadingWidget(
                    title:
                        orderDetailsModel.orderDetailResponseModel.value.title,
                    color: ColorConstants().primaryColor,
                  ),
                ],
              ),
              const SizedBox(
                height: 5,
              ),
              Text(
                orderDetailsModel.orderDetailResponseModel.value.description,
                style: TextStyle(
                  color: ColorConstants().secondaryColor,
                  fontWeight: FontWeight.w400,
                  fontSize: responsiveFontSize14,
                ),
              )
            ],
          ),
        ),
        /* CardWidget(
          title: orderDetailsModel.orderDetailResponseModel.value.title ?? "",
          description:
              orderDetailsModel.orderDetailResponseModel.value.description ??
                  "",
        ),*/
        (orderDetailsModel.orderDetailResponseModel.value.subServices == null ||
                orderDetailsModel
                        .orderDetailResponseModel.value.subServices?.isEmpty ==
                    true)
            ? const SizedBox.shrink()
            : Column(
                children: [
                  for (var subService in orderDetailsModel
                          .orderDetailResponseModel.value.subServices ??
                      [])
                    SubServiceCard(
                      subservice: subService,
                    )
                ],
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
              bottom: responsivePadding10),
          padding: EdgeInsets.all(responsivePadding20),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
            /* boxShadow: [
                BoxShadow(
                  offset: const Offset(0, 0),
                  blurRadius: 9,
                  spreadRadius: 1,
                  color: ColorConstants().secondaryColor.withOpacity(0.25),
                )
              ]*/
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeadingWidget(
                title: "Terms and Conditions",
                color: ColorConstants().primaryColor,
              ),
              const SizedBox(
                height: 5,
              ),
              for (int index = 0;
                  index <
                      (orderDetailsModel.orderDetailResponseModel.value
                              .termsAndConditions.length ??
                          0);
                  index++)
                Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: Text(
                    "${index + 1}. ${orderDetailsModel.orderDetailResponseModel.value.termsAndConditions[index].description ?? ''}",
                    style: const TextStyle(), // Optional styling
                  ),
                ),
              const SizedBox(
                height: 10,
              ),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => NegotiatingContractWidgetTerms(
                                terms: orderDetailsModel
                                    .orderDetailResponseModel
                                    .value
                                    .termsAndConditions,
                              )),
                    );
                  },
                  child: Container(
                    width: 80,
                    decoration: BoxDecoration(
                      color: ColorConstants()
                          .primaryColor, // Red background for the container
                      borderRadius: BorderRadius.circular(
                          10), // Border radius for rounded corners
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 5.0, horizontal: 10.0),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.edit, size: 18,
                            color: Colors.white, // White color for the icon
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Edit', // Placeholder text
                            style: TextStyle(
                              color: Colors.white, // Black color for the text
                              fontSize: responsiveFontSize11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              ]),
            ],
          ),
        ),
        const SizedBox(
          height: 20,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            if (orderDetailsModel.orderDetailResponseModel.value.status ==
                "approved")
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    showPaymentBottomSheet(context);
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        vertical: 15, horizontal: 20),
                    backgroundColor: ColorConstants().primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.attach_money_outlined,
                          color: Colors.white), // White icon
                      const SizedBox(width: 8),
                      Text(
                        'Pay '
                        "€${(double.parse(orderDetailsModel.orderDetailResponseModel.value.totalPrice) * 0.9).toStringAsFixed(2)}",
                        style:
                            const TextStyle(color: Colors.white), // White text
                      ),
                    ],
                  ),
                ),
              ),
            if (orderDetailsModel.orderDetailResponseModel.value.status !=
                "approved")
              Center(
                child: ElevatedButton(
                  onPressed: () async {},
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        vertical: 15, horizontal: 20),
                    backgroundColor: ColorConstants().grey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.attach_money_outlined,
                          color: Colors.white), // White icon
                      SizedBox(width: 8),
                      Text(
                        "Waiting for provider approval",
                        style: TextStyle(color: Colors.white), // White text
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  void showPaymentBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Payment Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Price breakdown
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total amount:'),
                        Text(
                          "€${(double.parse(orderDetailsModel.orderDetailResponseModel.value.totalPrice)).toStringAsFixed(2)}",
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Paid (10%):'),
                        Text(
                          "€${(double.parse(orderDetailsModel.orderDetailResponseModel.value.totalPrice) * 0.1).toStringAsFixed(2)}",
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Remaining (90%):'),
                        Text(
                          "€${(double.parse(orderDetailsModel.orderDetailResponseModel.value.totalPrice) * 0.9).toStringAsFixed(2)}",
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total to pay:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          "€${(double.parse(orderDetailsModel.orderDetailResponseModel.value.totalPrice) * 0.9).toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Card Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: const SizedBox(
                  height: 60,
                  child: CardField(
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter your card details',
                    ),
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: () async {
                      String? customerId =
                          await orderDetailsModel.getOrCreateCustomer(
                        email: "jaafar2.ahmed@example.com",
                        name: "Jaafar2 Ahmed",
                        phone: "+1234767890",
                      );

                      if (customerId != null) {
                        // Create a Payment Method
                        String? paymentMethodId =
                            await orderDetailsModel.createPaymentMethod();

                        if (paymentMethodId != null) {
                          // Make Payment directly with existing Payment Method
                          bool result = await orderDetailsModel.makePayment(
                              id: orderDetailsModel
                                  .orderDetailResponseModel.value.id);
                          if (orderDetailsModel
                                  .addServiceResponseModel.value.data !=
                              null) {
                            if (result) {
                              int tempid = orderDetailsModel
                                      .addServiceResponseModel.value.data?.id ??
                                  0;
                              Navigator.pop(context);
                              navigatorKey.currentState?.pushNamed(
                                TravelServiceScreen.routeName,
                                arguments: {
                                  "id": orderDetailsModel
                                      .orderDetailResponseModel.value.id,
                                },
                              );
                            } else {
                              return toastWidget(
                                message:
                                    "couldn't create your order , please try again",
                                isError: true,
                              );
                            }
                          } else {
                            print("❌ Failed to create payment method.");
                          }
                        }
                      } else {
                        print("❌ Failed to create customer.");
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          vertical: 15, horizontal: 20),
                      backgroundColor: ColorConstants().primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.attach_money_outlined,
                            color: Colors.white), // White icon
                        const SizedBox(width: 8),
                        Text(
                          'Pay '
                          "€${(double.parse(orderDetailsModel.orderDetailResponseModel.value.totalPrice) * 0.9).toStringAsFixed(2)}",
                          style: const TextStyle(
                              color: Colors.white), // White text
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        );
      },
    );
  }
}
