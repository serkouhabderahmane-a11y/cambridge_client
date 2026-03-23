import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class FilterItemWidget extends StatelessWidget {
  FilterItemWidget(
      {super.key,
      required this.onPressedFunction,
      required this.condition,
      required this.text});

  bool condition;
  String text;
  Function() onPressedFunction;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressedFunction,
      child: Container(
        padding: EdgeInsets.all(responsivePadding10),
        decoration: BoxDecoration(
            color: condition
                ? ColorConstants().primaryColor
                : ColorConstants().white,
            border: Border.all(
                color: condition
                    ? ColorConstants().primaryColor
                    : const Color(0xffD9D9D9)),
            borderRadius: BorderRadius.circular(5)),
        child: Text(
          text,
          style: TextStyle(
              fontSize: responsiveFontSize12,
              fontWeight: FontWeight.w400,
              color: condition
                  ? ColorConstants().white
                  : ColorConstants().secondaryColor),
        ),
      ),
    );
  }
}
