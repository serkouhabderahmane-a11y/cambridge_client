import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class OtpTextFieldWidget extends StatelessWidget {
  const OtpTextFieldWidget({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      textInputAction: TextInputAction.done,
      keyboardType: TextInputType.number,
      style: TextStyle(
          fontSize: responsiveFontSize15, fontWeight: FontWeight.w400),
      decoration: InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.all(responsivePadding10),
          hintStyle: TextStyle(
              color: ColorConstants().secondaryColor,
              fontSize: responsiveFontSize15,
              fontWeight: FontWeight.w400),
          enabledBorder: OutlineInputBorder(
            borderSide:
                BorderSide(width: 0.5, color: ColorConstants().thirdColor),
            borderRadius: BorderRadius.circular(5),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide:
                BorderSide(width: 1.5, color: ColorConstants().secondaryColor),
            borderRadius: BorderRadius.circular(5),
          ),
          disabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(width: 0.5, color: Colors.black12),
            borderRadius: BorderRadius.circular(5),
          ),
          errorBorder: OutlineInputBorder(
            borderSide:
                BorderSide(width: 1.5, color: ColorConstants().errorColor),
            borderRadius: BorderRadius.circular(5),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide:
                BorderSide(width: 1.50, color: ColorConstants().errorColor),
            borderRadius: BorderRadius.circular(5),
          )),
    );
  }
}
