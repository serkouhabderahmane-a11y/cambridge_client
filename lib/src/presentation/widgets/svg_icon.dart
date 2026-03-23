import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_svg/svg.dart';

import '../../../main.dart';
import '../../core/color_constants.dart';

class ImageIconWidget extends StatelessWidget {
  const ImageIconWidget({
    super.key,
    required this.imagePath,
    required this.onPressedFunction,
    required this.text,
  });

  final String imagePath;
  final Function() onPressedFunction;
  final String text;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressedFunction,
      child: Container(
        margin: const EdgeInsets.all(10),
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: ColorConstants().Lighprimary,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              imagePath,
              height: 24,
              width: 24,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            Text(
              text,
              style: TextStyle(
                fontSize: responsiveFontSize14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
