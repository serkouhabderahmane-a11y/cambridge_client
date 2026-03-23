import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class TabWidget extends StatelessWidget {
  TabWidget(
      {super.key,
      required this.text,
      required this.onPressedFunction,
      required this.tab});

  String text;
  Function() onPressedFunction;
  String tab;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressedFunction,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.3,
        padding: EdgeInsets.only(
            top: responsivePadding15,
            bottom: responsivePadding15,
            right: responsivePadding10,
            left: responsivePadding10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            color: (text == tab)
                ? ColorConstants().primaryColor
                : Colors.transparent),
        child: Text(
          text,
          style: TextStyle(
              color: ColorConstants().white,
              fontWeight: FontWeight.w600,
              fontSize: responsiveFontSize14),
        ),
      ),
    );
  }
}
