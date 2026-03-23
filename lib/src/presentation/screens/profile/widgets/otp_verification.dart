import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/presentation/screens/home/home.dart';
import 'package:canbridge_clean/src/presentation/screens/home/welcomingscreen.dart';
import 'package:canbridge_clean/src/routes/Nvigation.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../widgets/text_button.dart';

class OtpVerificationWidget extends StatelessWidget {
  const OtpVerificationWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConstants().secondaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      margin: const EdgeInsets.only(top: 10, bottom: 10),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Enter Email OTP ",
            style: TextStyle(
                color: ColorConstants().primaryColor,
                fontWeight: FontWeight.w700,
                fontSize: responsiveFontSize18),
          ),
          Text(
            "Check Your Email!",
            style: TextStyle(
                fontWeight: FontWeight.w600, fontSize: responsiveFontSize14),
          ),
          Text(
            "A confirmation link has been sent to your email. Please click the link to verify your account. If you don't see it, check your spam or junk folder.",
            style: TextStyle(fontSize: responsiveFontSize12),
          ),
          const SizedBox(
            height: 20,
          ),
          OtpTextField(
              mainAxisAlignment: MainAxisAlignment.center,
              numberOfFields: 5,
              fillColor: Colors.black.withOpacity(0.1),
              filled: true,
              onSubmit: (code) => print("OTP is => $code")),
          const SizedBox(
            height: 20,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButtonWidget(
                buttonWidth: MediaQuery.of(context).size.width * 0.3,
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  navigatorKey.currentState?.pushReplacement(
                    MaterialPageRoute(builder: (context) => BottomNavWrapper()),
                  );
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => Welcomepage(
                              onConfirm: ({
                                List<int>? category,
                                List<int>? language,
                                double? latitude,
                                double? longitude,
                                double? minPrice,
                                double? maxPrice,
                              }) async {
                                return null;
                              },
                            )),
                  );
                },
                text: 'Confirm Code',
                fontSize: responsiveFontSize14,
                padding: responsivePadding5,
                hasShadow: false,
                isFilled: true,
                buttonColor: ColorConstants().primaryColor,
              ),
              TextButtonWidget(
                buttonWidth: MediaQuery.of(context).size.width * 0.3,
                onPressed: () {
                  FocusScope.of(context).unfocus();
                },
                text: 'Reset Code',
                fontSize: responsiveFontSize14,
                padding: responsivePadding5,
                hasShadow: false,
                isFilled: true,
                buttonColor: ColorConstants().primaryColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
