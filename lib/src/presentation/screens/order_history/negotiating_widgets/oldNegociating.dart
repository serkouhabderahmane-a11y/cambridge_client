/*
class NeegotiatingContractWidgetterms extends StatefulWidget {
  NeegotiatingContractWidgetterms({
    super.key,
  });

  @override
  State<NeegotiatingContractWidgetterms> createState() =>
      _NeegotiatingContractWidgettermsState();
}

class _NeegotiatingContractWidgettermsState
    extends State<NeegotiatingContractWidgetterms> {
  final OrderHistoryController controller = Get.put(
    OrderHistoryController(
      ordersRepo: getIt(),
    ),
  );
  @override
  void dispose() {
    controller.selectedFile.value = File('');

    super.dispose();
  }

  @override
  void initState() {
    controller.startDate.value =
        controller.orderDetailResponseModel.value.startDate ?? "";
    controller.completeDate.value =
        controller.orderDetailResponseModel.value.endDate ?? "";
    if (controller.negotiatingTermsController.isEmpty &&
        controller.orderDetailResponseModel.value.termsAndConditions != null) {
      // Loop through the list of terms and conditions and add each one to the controller
      for (TermsAndCondition term
          in controller.orderDetailResponseModel.value.termsAndConditions ??
              []) {
        controller.negotiatingTermsController.add(
          TextEditingController(
            text: term.description,
          ),
        );
      }
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Container(
          margin: EdgeInsets.only(
            left: responsivePadding20,
            right: responsivePadding20,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey, width: 1.0), // Thin border
            borderRadius: BorderRadius.circular(20.0), // Border radius
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 20,
              ),
              Container(
                margin: EdgeInsets.only(
                  left: responsivePadding20,
                  right: responsivePadding20,
                ),
                child: Row(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(
                          Icons
                              .description, // Icon related to terms and conditions
                          color: ColorConstants().primaryColor,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Terms and Conditions",
                          style: TextStyle(
                            color: ColorConstants().primaryColor,
                            fontWeight: FontWeight.w500,
                            fontSize: responsiveFontSize14,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),

                    /*if (controller.negotiatingTermsController.length > 1)
                  SizedBox(
                    width: 10,
                  ),
                if (controller.negotiatingTermsController.length > 1)
                  InkWell(
                    onTap: () {
                      controller.negotiatingTermsController.removeLast();
                    },
                    child: Container(
                      padding: EdgeInsets.all(
                        responsivePadding5,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color: ColorConstants().primaryColor,
                      ),
                      child: Icon(
                        Icons.remove,
                        color: ColorConstants().white,
                      ),
                    ),
                  ),*/
                  ],
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              Container(
                  margin: EdgeInsets.only(
                    left: responsivePadding20,
                    right: responsivePadding20,
                  ),
                  child: Column(children: [
                    // Show the terms progressively, based on visibleCount.
                    Column(
                      children: controller.negotiatingTermsController
                          .map((controllers) {
                        int termIndex = controller.negotiatingTermsController
                                .indexOf(controller) +
                            1;
                        return Stack(
                          children: [
                            Container(
                              margin:
                                  const EdgeInsets.only(top: 12, bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Title Row with "Term X" and Check Icon
                                  Row(
                                    children: [
                                      Text(
                                        "Term $termIndex", // Display "Term 1", "Term 2", etc.
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize:
                                              responsiveFontSize16,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Icon(
                                        Icons.check_circle,
                                        color: ColorConstants()
                                            .primaryColor, // You can customize the color
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 5),

                                  // TextFieldWidget for the term's text
                                  TextFieldWidget(
                                    hintText: "Terms and Conditions",
                                    controller: controllers,
                                    isPassword: false,
                                    validationFunction: (value) {
                                      return null;
                                    },
                                    textInputType: TextInputType.text,
                                    textFieldWidth:
                                        MediaQuery.of(context).size.width,
                                    onValueChange: (value) {},
                                    maxLines: 2,
                                    borderCircular: 10,
                                    icon: const Icon(Icons.password),
                                    showIcon: false,
                                    isEnabled: true,
                                    filledColor: ColorConstants().thirdColor,
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              right: 15,
                              top: 45,
                              child: InkWell(
                                onTap: () {
                                  // Delete the specific term at the current index
                                  controller.negotiatingTermsController
                                      .removeAt(controller
                                          .negotiatingTermsController
                                          .indexOf(controller));

                                  if (controller.visibleCount.value >
                                      controller
                                          .negotiatingTermsController.length) {
                                    controller.visibleCount.value = controller
                                        .negotiatingTermsController.length;
                                  }
                                },
                                child: Icon(
                                  Icons.delete,
                                  color: ColorConstants().primaryColor,
                                  size: responsiveFontSize20,
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    )
                  ])),
              const SizedBox(
                height: 10,
              ),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                InkWell(
                  onTap: () {
                    if (controller.negotiatingTermsController.length <=
                        controller.visibleCount.value) {
                      controller.negotiatingTermsController.add(
                        TextEditingController(),
                      );
                      controller.visibleCount.value++;
                    } else {
                      controller.visibleCount.value++;
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: responsivePadding10,
                      horizontal: responsivePadding20,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: ColorConstants().primaryColor,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          (controller.negotiatingTermsController.length <=
                                  controller.visibleCount.value)
                              ? Icons.add
                              : Icons.arrow_forward,
                          color: ColorConstants().white,
                          size: responsiveFontSize16,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          (controller.negotiatingTermsController.length <=
                                  controller.visibleCount.value)
                              ? "Add a New Term and Condition"
                              : "see next",
                          style: TextStyle(
                            color: ColorConstants().white,
                            fontWeight: FontWeight.w500,
                            fontSize: responsiveFontSize14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ]),
              SizedBox(
                height: 16,
              )
            ],
          ));
    });
  }

  Widget _buildDateSelector({
    required BuildContext context,
    required String label,
    required String date,
    required Function(DateTime) onDateSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label for the date field
        Text(
          label,
          style: TextStyle(
            color: ColorConstants().secondaryColor.withOpacity(0.6),
            fontWeight: FontWeight.w500,
            fontSize: responsiveFontSize12,
          ),
        ),
        const SizedBox(height: 5),

        // Date selection widget
        InkWell(
          onTap: () async {
            final DateTime? selectedDate = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (selectedDate != null) {
              onDateSelected(selectedDate);
            }
          },
          child: DateWidget(date: date),
        ),
      ],
    );
  }
}
*/
