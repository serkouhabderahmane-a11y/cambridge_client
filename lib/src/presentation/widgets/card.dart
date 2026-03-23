import 'package:canbridge_clean/src/presentation/widgets/heading.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../main.dart';
import '../../core/color_constants.dart';

class CardWidget extends StatelessWidget {
  CardWidget({super.key, required this.title, required this.description});

  String title;
  String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(
        left: responsivePadding20,
        right: responsivePadding20,
        top: responsivePadding10,
        bottom: responsivePadding10,
      ),
      padding: EdgeInsets.all(
        responsivePadding20,
      ),
      decoration: BoxDecoration(
        color: ColorConstants().white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 0),
            blurRadius: 9,
            spreadRadius: 1,
            color: ColorConstants().secondaryColor.withOpacity(0.25),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.star, // Use any icon you prefer
                color: ColorConstants()
                    .primaryColor, // Icon color matching your primary color
                size: 24, // Adjust the size of the icon
              ),
              const SizedBox(width: 8), // Space between icon and title
              HeadingWidget(
                title: title,
                color: ColorConstants().primaryColor,
              ),
            ],
          ),
          const SizedBox(
            height: 5,
          ),
          Text(
            description,
            style: TextStyle(
              color: ColorConstants().secondaryColor,
              fontWeight: FontWeight.w400,
              fontSize: responsiveFontSize14,
            ),
          )
        ],
      ),
    );
  }
}
