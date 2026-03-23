import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../main.dart';

class DrawerItemWidget extends StatelessWidget {
  DrawerItemWidget(
      {super.key,
      required this.iconData,
      required this.text,
      required this.isSelected,
      required this.haveCount,
      required this.count,
      required this.onPressedFunction});

  String text;
  IconData iconData;
  bool isSelected;
  bool haveCount;
  String count;
  Function() onPressedFunction;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressedFunction,
      child: Container(
        padding: EdgeInsets.all(responsivePadding15),
        margin: EdgeInsets.only(
            top: responsivePadding10, bottom: responsivePadding10),
        decoration: BoxDecoration(
            color: isSelected
                ? ColorConstants().white
                : ColorConstants().primaryColor,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                        offset: const Offset(0, 4),
                        blurRadius: 4,
                        color:
                            ColorConstants().secondaryColor.withOpacity(0.25))
                  ]
                : []),
        child: Row(
          children: [
            Icon(
              iconData,
              color: isSelected
                  ? ColorConstants().primaryColor
                  : ColorConstants().white,
            ),
            const SizedBox(
              width: 10,
            ),
            Text(
              text,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: responsiveFontSize14,
                  color: isSelected
                      ? ColorConstants().primaryColor
                      : ColorConstants().white),
            ),
            const Spacer(),
            if (haveCount)
              Container(
                padding: EdgeInsets.only(
                    top: responsivePadding5,
                    bottom: responsivePadding5,
                    left: responsivePadding10,
                    right: responsivePadding10),
                decoration: BoxDecoration(
                    color: isSelected
                        ? ColorConstants().primaryColor
                        : const Color(0xffFFBC99),
                    borderRadius: BorderRadius.circular(5)),
                child: Text(
                  count,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: responsiveFontSize12,
                      color: isSelected
                          ? ColorConstants().white
                          : ColorConstants().secondaryColor),
                ),
              )
          ],
        ),
      ),
    );
  }
}
