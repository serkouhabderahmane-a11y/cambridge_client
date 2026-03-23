import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../../main.dart';

class FilterItemHeadingWidget extends StatelessWidget {
  FilterItemHeadingWidget({super.key, required this.title});

  String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(top: responsivePadding5, bottom: responsivePadding5),
      child: Text(
        title,
        style: TextStyle(
            fontWeight: FontWeight.w700, fontSize: responsiveFontSize12),
      ),
    );
  }
}
