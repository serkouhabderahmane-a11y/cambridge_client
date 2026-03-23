import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

class TextButtonWidget extends StatelessWidget {
  String text;
  VoidCallback onPressed;
  double buttonWidth;
  double fontSize;
  double padding;
  bool hasShadow;
  bool isFilled;
  Color buttonColor;

  TextButtonWidget({
    super.key,
    required this.text,
    required this.onPressed,
    required this.buttonWidth,
    required this.fontSize,
    required this.padding,
    required this.hasShadow,
    required this.isFilled,
    required this.buttonColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: buttonWidth,
        padding: EdgeInsets.all(padding),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: !isFilled ? ColorConstants().white : buttonColor,
          border: Border.all(
              color: isFilled
                  ? Colors.transparent
                  : ColorConstants().primaryColor),
          borderRadius: const BorderRadius.all(Radius.circular(20)),
          boxShadow: hasShadow
              ? [
                  BoxShadow(
                    color: buttonColor.withOpacity(0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 10), // Shadow position
                  ),
                ]
              : [],
        ),
        child: FittedBox(
          child: Text(
            text,
            style: TextStyle(
                color: !isFilled ? buttonColor : Colors.white,
                fontSize: fontSize,
                fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
