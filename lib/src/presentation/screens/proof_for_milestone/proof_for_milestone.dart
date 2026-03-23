import 'package:canbridge_clean/src/presentation/screens/proof_for_milestone/widgets/proof.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../../data/models/order_detail_response_model.dart';
import '../../widgets/heading.dart';

class ProofForMilestoneScreen extends StatelessWidget {
  const ProofForMilestoneScreen({
    required this.subServices,
    super.key,
  });

  static const routeName = "/Proof-Screen";
  final OrderDetailSubServices subServices;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants().white,
      body: SafeArea(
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
                    title: 'Proofs For Milestone',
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
            Padding(
              padding: EdgeInsets.only(
                  left: responsivePadding20,
                  right: responsivePadding20,
                  bottom: responsivePadding20),
              child: Text(
                "Visa Application Assistance",
                style: TextStyle(
                  color: ColorConstants().primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: responsiveFontSize18,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                shrinkWrap: true,
                itemCount: subServices.milestones.length,
                itemBuilder: (context, index) {
                  return ProofWidget(
                    subServices: subServices,
                    index: index,
                  );
                },
              ),
            ),
            // ProofWidget(
            //   proofType: "location",
            //   title: "Acceptance of Terms",
            // ),
          ],
        ),
      ),
    );
  }
}
