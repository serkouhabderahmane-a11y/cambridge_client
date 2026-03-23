import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class DetailItemWidget extends StatelessWidget {
  DetailItemWidget(
      {super.key,
      required this.onPressedFunction,
      required this.detailText,
      required this.buttonText});

  Function() onPressedFunction;
  String detailText;
  String buttonText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(top: responsivePadding5, bottom: responsivePadding5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            detailText,
            style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: responsiveFontSize12,
                color: ColorConstants().secondaryColor.withOpacity(0.75)),
          ),
          InkWell(
            onTap: onPressedFunction,
            child: Container(
                padding: const EdgeInsets.only(
                    left: 15, right: 15, top: 5, bottom: 5),
                decoration: BoxDecoration(
                    color: ColorConstants().secondaryColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10)),
                child: Text(
                  buttonText,
                  style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: responsiveFontSize14),
                )),
          )
        ],
      ),
    );
  }
}
