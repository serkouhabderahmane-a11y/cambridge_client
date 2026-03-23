import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/presentation/screens/current_order/widgets/order_item.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../core/color_constants.dart';
import '../../widgets/heading.dart';

class CurrentOrderScreen extends StatelessWidget {
  const CurrentOrderScreen({super.key});

  static const routeName = "/Current-Service-Screen";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ColorConstants().white,
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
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
                      title: 'Current Service',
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
              for (int index = 0; index < 3; index++) const OrderItemWidget()
            ],
          ),
        ));
  }
}
