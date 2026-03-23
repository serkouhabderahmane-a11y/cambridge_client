import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class PriceTextFieldWidget extends StatelessWidget {
  const PriceTextFieldWidget({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.25,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: TextStyle(color: ColorConstants().primaryColor),
        decoration: InputDecoration(
          hintText: '10',
          contentPadding: EdgeInsets.only(
              left: responsivePadding10,
              top: responsivePadding5,
              bottom: responsivePadding5,
              right: responsivePadding10),
          hintStyle: TextStyle(color: ColorConstants().primaryColor),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(color: ColorConstants().fourthColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(
                color: ColorConstants().primaryColor,
                width: 2.0), // Active border color
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide:
                BorderSide(color: ColorConstants().fourthColor, width: 2.0),
          ),
        ),
      ),
    );
  }
}
