import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../../main.dart';

class VerificationItemWidget extends StatelessWidget {
  VerificationItemWidget(
      {super.key,
      required this.text,
      required this.buttonColor,
      required this.buttonText,
      required this.buttonFontColor,
      required this.onPressedFunction});

  String text;
  String buttonText;
  Color buttonColor;
  Color buttonFontColor;
  Function() onPressedFunction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(top: responsivePadding5, bottom: responsivePadding5),
      child: Row(
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: responsiveFontSize14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Container(
            width: MediaQuery.of(context).size.width * 0.25,
            padding: EdgeInsets.only(
              top: responsivePadding5,
              bottom: responsivePadding5,
            ),
            decoration: BoxDecoration(
                color: buttonColor, borderRadius: BorderRadius.circular(15)),
            alignment: Alignment.center,
            child: Text(
              buttonText,
              style: TextStyle(
                  color: buttonFontColor,
                  fontWeight: FontWeight.w500,
                  fontSize: responsiveFontSize14),
            ),
          )
        ],
      ),
    );
  }
}
