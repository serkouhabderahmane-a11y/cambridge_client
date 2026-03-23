import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class DateWidget extends StatelessWidget {
  DateWidget({super.key, required this.date});

  String date;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.35,
      padding: EdgeInsets.all(responsivePadding10),
      decoration: BoxDecoration(
        color: ColorConstants().fourthColor,
        border: Border(
          bottom: BorderSide(
            color: ColorConstants().primaryColor,
          ),
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            date.toString().substring(0, 10),
            style: TextStyle(
                color: ColorConstants().secondaryColor,
                fontSize: responsiveFontSize16,
                fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }
}
