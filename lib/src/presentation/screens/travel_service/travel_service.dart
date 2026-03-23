import 'package:canbridge_clean/src/data/models/all_services_response_model.dart';
import 'package:canbridge_clean/src/data/models/order_detail_response_model.dart';
import 'package:canbridge_clean/src/presentation/screens/travel_service/widgets/new_mission.dart';
import 'package:canbridge_clean/src/presentation/screens/travel_service/widgets/service_overview.dart';
import 'package:canbridge_clean/src/presentation/screens/travel_service/widgets/subservices.dart';
import 'package:canbridge_clean/src/presentation/widgets/full_screen_loader.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart' as pdf;
import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../../dependency_injection/di.dart';
import '../../widgets/card.dart';
import '../../widgets/contact.dart';
import '../../widgets/contract_document.dart';
import '../../widgets/heading.dart';
import '../../widgets/text_button.dart';
import '../order_history/order_history_controller.dart';
import '../review/review.dart';

class TravelServiceScreen extends StatefulWidget {
  final int id;

  const TravelServiceScreen({
    super.key,
    required this.id,
  });

  static const routeName = "/Travel-Service-Screen";

  @override
  State<TravelServiceScreen> createState() => _TravelServiceScreenState();
}

class _TravelServiceScreenState extends State<TravelServiceScreen> {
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
    List<OrderDetailSubServices> inProgressServices = controller
        .orderDetailResponseModel.value.subServices!
        .where((service) => service.status == "encours")
        .toList();
    List<OrderDetailSubServices> notStartedServices = controller
        .orderDetailResponseModel.value.subServices!
        .where((service) => service.status == "not started")
        .toList();
    List<OrderDetailSubServices> finishedServices = controller
        .orderDetailResponseModel.value.subServices!
        .where((service) => service.status == "finished")
        .toList();
    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      resizeToAvoidBottomInset: true,
      floatingActionButton: NewMissionWidget(
        order: controller.orderDetailResponseModel.value,
      ),
      backgroundColor: ColorConstants().white,
      body: SafeArea(
        child: Obx(
          () {
            return FullScreenLoader(
              isLoading: controller.loading.value,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      margin: EdgeInsets.only(
                        left: responsivePadding20,
                        right: responsivePadding20,
                        top: responsivePadding20,
                        bottom: responsivePadding10,
                      ),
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
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.arrow_back,
                                color: ColorConstants().white,
                              ),
                            ),
                          ),
                          HeadingWidget(
                            title: controller
                                    .orderDetailResponseModel.value.title ??
                                "",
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
                    Center(
                        child: Container(
                      margin:
                          const EdgeInsets.only(left: 20, right: 20, top: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "${calculateMilestonesCompletionPercentage().toStringAsFixed(0)} %",
                                    style: TextStyle(
                                        fontSize: responsiveFontSize18,
                                        fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  Text(
                                    "Milesstones has been done",
                                    style: TextStyle(
                                      fontSize: responsiveFontSize12,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                color: ColorConstants()
                                    .secondaryColor
                                    .withOpacity(0.4),
                                width: MediaQuery.of(context).size.width - 40,
                                height: 5,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    color: getProgressBarColor(
                                        calculateMilestonesCompletionPercentage()),
                                    width: (MediaQuery.of(context).size.width -
                                            40) *
                                        (calculateMilestonesCompletionPercentage() /
                                            100),
                                    height: 5,
                                  ),
                                ),
                              )
                            ],
                          ),
                          /* Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: ColorConstants().sixColor,
                            ),
                            child: SvgPicture.asset(
                              "assets/svgs/exclamation_mark.svg",
                              width: 35,
                              height: 35,
                            ),
                          ),*/
                        ],
                      ),
                    )),
                    Container(
                      margin: const EdgeInsets.only(left: 20, right: 20),
                      child: ContactWidget(
                        providerid: controller
                                .orderDetailResponseModel.value.provider.id
                                .toString() ??
                            "",
                        providerName: controller.orderDetailResponseModel.value
                                .provider.fullName ??
                            "",
                      ),
                    ),
                    ServiceOverviewWidget(
                      p: calculateMilestonesCompletionPercentage(),
                      order: controller.orderDetailResponseModel.value,
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    SubServiceTabView(
                      subServices: controller
                              .orderDetailResponseModel.value.subServices ??
                          [],
                    ),
                    /*  SingleChildScrollView(
                      child: Column(
                        children: [
                          for (int i = 0;
                              i <
                                  (controller.orderDetailResponseModel.value
                                          .subServices?.length ??
                                      0);
                              i++)
                            SubServicesWidget(
                              subServices: controller.orderDetailResponseModel
                                  .value.subServices?[i],
                            ),
                        ],
                      ),
                    ),*/
                    /* Container(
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
                                color: ColorConstants()
                                    .secondaryColor
                                    .withOpacity(0.25))
                          ]),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(
                                    responsivePadding10),
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: ColorConstants().secondaryColor),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              Text(
                                "Last Updated: Oct 15, 2024",
                                style: TextStyle(
                                    color: ColorConstants().secondaryColor,
                                    fontWeight: FontWeight.w400,
                                    fontSize: responsiveFontSize14),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              Container(
                                padding: EdgeInsets.all(
                                    responsivePadding5),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    color: ColorConstants().fifthColor),
                                child: Icon(
                                  Icons.check,
                                  size: 15,
                                  color: ColorConstants().white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(
                                    responsivePadding10),
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: ColorConstants().secondaryColor),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              Text(
                                "Future Updated: Dec15, 2024",
                                style: TextStyle(
                                    color: ColorConstants().secondaryColor,
                                    fontWeight: FontWeight.w400,
                                    fontSize: responsiveFontSize14),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),*/
                    /* ContractDocumentWidget(
                      // proof:
                      //     controller.orderDetailResponseModel.value.proof ?? "",
                      title:
                          controller.orderDetailResponseModel.value.title ?? "",
                      status:
                          controller.orderDetailResponseModel.value.status ??
                              "",
                      completionDate:
                          controller.orderDetailResponseModel.value.endDate ??
                              "",
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    controller.orderDetailResponseModel.value.proof?.isEmpty ==
                                true ||
                            controller.orderDetailResponseModel.value.proof ==
                                "" ||
                            controller.orderDetailResponseModel.value.proof ==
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
                            margin: const EdgeInsets.only(top: 10),
                            child: controller
                                    .orderDetailResponseModel.value.proof
                                    .toString()
                                    .endsWith('.pdf')
                                ? pdf.PDFView(
                                    filePath: controller
                                        .orderDetailResponseModel.value.proof,
                                    enableSwipe: true,
                                    swipeHorizontal: true,
                                    autoSpacing: false,
                                    pageFling: true,
                                  )
                                // Show image if proof is not a PDF
                                : Image.network(
                                    controller.orderDetailResponseModel.value
                                            .proof ??
                                        "",
                                    fit: BoxFit.cover,
                                  ),
                          ),
                    SizedBox(
                      height: 20,
                    ),
                    CardWidget(
                      title: "Terms and conditions ",
                      description: controller
                              .orderDetailResponseModel.value.termsAndConditions
                              .map(
                                (term) => term.description,
                              ) // Map to descriptions
                              .join('\n\n') ??
                          "",
                    ),*/
                    const SizedBox(
                      height: 10,
                    ),
                    Center(
                      child: TextButtonWidget(
                        buttonWidth: MediaQuery.of(context).size.width * 0.35,
                        onPressed: () async {
                          await controller.getProviderReviews(
                            id: widget.id.toString(),
                          );
                        },
                        text: 'Review',
                        fontSize: responsiveFontSize20,
                        padding: responsivePadding10,
                        hasShadow: false,
                        isFilled: true,
                        buttonColor: ColorConstants().primaryColor,
                      ),
                    ),
                    const SizedBox(
                      height: 150,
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

  double calculateMilestonesCompletionPercentage() {
    int totalMilestones = 0;
    int completedMilestones = 0;

    print("Starting milestone completion calculation.");

    for (OrderDetailSubServices subService
        in controller.orderDetailResponseModel.value.subServices ?? []) {
      for (Milestone milestone in subService.milestones) {
        totalMilestones++;

        // Check if the milestone is completed (assuming there's a field like 'status')
        if (milestone.status != 'pending') {
          completedMilestones++;
        }
      }
    }

    // Calculate the percentage if there are milestones
    if (totalMilestones > 0) {
      double percentage = (completedMilestones / totalMilestones) * 100;
      return percentage; // Return the percentage with two decimal places
    } else {
      return 0; // No milestones to track
    }
  }

  Color getProgressBarColor(double percentage) {
    if (percentage == 0) {
      return Colors.grey; // Grey when 0%
    } else if (percentage > 20 && percentage <= 50) {
      return Colors.yellow; // Yellow when >20%
    } else if (percentage > 50 && percentage < 100) {
      return Colors.orange; // Orange when >50%
    } else {
      return ColorConstants().fifthColor; // Green when 100%
    }
  }
}

class SubServiceTabView extends StatefulWidget {
  final List<OrderDetailSubServices> subServices;

  const SubServiceTabView({super.key, required this.subServices});

  @override
  _SubServiceTabViewState createState() => _SubServiceTabViewState();
}

class _SubServiceTabViewState extends State<SubServiceTabView> {
  double long = 0;
  @override
  Widget build(BuildContext context) {
    // Filter sub-services into categories
    List<OrderDetailSubServices> inProgressServices =
        <OrderDetailSubServices>[];
    List<OrderDetailSubServices> notStartedServices =
        <OrderDetailSubServices>[];
    List<OrderDetailSubServices> finishedServices = <OrderDetailSubServices>[];

    for (var service in widget.subServices) {
      final milestoneStatuses =
          service.milestones.map((milestone) => milestone.status).toList();

      if (milestoneStatuses.every((status) => status == 'completed')) {
        finishedServices.add(service);
      } else if (milestoneStatuses.every((status) => status != 'completed')) {
        notStartedServices.add(service);
      } else {
        inProgressServices.add(service);
      }
    }

    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 8),
        margin: const EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 16), // 16 pixels padding on left and right
        /* decoration: BoxDecoration(
          border: Border.all(
            color: ColorConstants().primaryColor, // Border color
            width: 2.0, // Border width
          ),
          borderRadius:
              BorderRadius.circular(16.0), // Border radius for rounded corners
        ),*/
        constraints: BoxConstraints(
          maxHeight: 320 + (long * 290), // Limit height to 50% of the screen
        ),
        child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 16.0), // 16 pixels padding on left and right
            child: DefaultTabController(
              length: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 10,
                  ),
                  Text(
                    "Subservices overview",
                    style: TextStyle(
                      color: ColorConstants().primaryColor,
                      fontSize: responsiveFontSize18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Material(
                    borderRadius: BorderRadius.circular(15),
                    color: ColorConstants()
                        .primaryColor, // Background color of the TabBar
                    child: TabBar(
                      indicatorColor: Colors.white, // Color of the indicator
                      indicatorWeight: 4.0,
                      labelStyle: TextStyle(
                        fontSize:
                            responsiveFontSize14, // Font size for the selected tab label
                        fontWeight:
                            FontWeight.bold, // Make the selected tab label bold
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize:
                            14.0, // Font size for the unselected tab labels
                      ),
                      labelColor:
                          Colors.white, // Color of the selected tab label
                      unselectedLabelColor: Colors
                          .grey[200], // Color of the unselected tab labels
                      tabs: const [
                        Tab(text: 'In Progress'),
                        Tab(text: 'Not Started'),
                        Tab(text: 'Finished'),
                      ],
                    ),
                  ),
                  // Use Expanded to constrain the TabBarView
                  Expanded(
                    child: TabBarView(
                      children: [
                        buildSubServiceList(inProgressServices),
                        buildSubServiceList(notStartedServices),
                        buildSubServiceList(finishedServices),
                        // In Progress Services

                        // Not Started Services

                        // Finished Services
                      ],
                    ),
                  ),
                ],
              ),
            )));
  }

  Widget buildSubServiceList(List<OrderDetailSubServices> services) {
    if (services.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline, // Error icon
              color: ColorConstants().primaryColor, // Icon color
              size: 48, // Icon size
            ),
            const SizedBox(height: 8), // Space between icon and text
            Text(
              "No Milestones available.",
              style: TextStyle(
                color: Colors.grey,
                fontSize: responsiveFontSize15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: services.length,
      itemBuilder: (context, index) {
        return SubServicesWidget(
          f: (value) {
            if (value) {
              setState(() {
                long++;
              });
            } else {
              setState(() {
                long--;
              });
            }
          },
          subServices: services[index],
        );
      },
    );
  }
}
