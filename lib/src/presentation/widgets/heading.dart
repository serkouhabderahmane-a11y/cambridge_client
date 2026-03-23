import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../main.dart';

class HeadingWidget extends StatelessWidget {
  HeadingWidget({super.key, required this.title, required this.color});

  String title;
  Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: responsiveFontSize20,
        color: color,
      ),
    );
  }
}
