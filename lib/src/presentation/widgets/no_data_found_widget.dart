import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../main.dart';
import '../../core/color_constants.dart';

class NoDataFoundWidget extends StatelessWidget {
  const NoDataFoundWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      padding: EdgeInsets.all(responsivePadding20),
      decoration: BoxDecoration(
          color: ColorConstants().fourthColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          )),
      alignment: Alignment.center,
      child: Image.asset(
        "assets/images/no-record-found.png",
        width: 300,
        height: 300,
      ),
    );
  }
}
