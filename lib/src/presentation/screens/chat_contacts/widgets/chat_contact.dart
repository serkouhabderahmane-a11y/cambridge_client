import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class ChatContactWidget extends StatelessWidget {
  const ChatContactWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipOval(
          child: SizedBox.fromSize(
            size: const Size.fromRadius(30), // Image radius
            child: Image.asset('assets/images/profile.jpg', fit: BoxFit.cover),
          ),
        ),
        const SizedBox(
          width: 10,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Layla B",
              style: TextStyle(
                  fontWeight: FontWeight.w700, fontSize: responsiveFontSize17),
            ),
            const SizedBox(
              height: 5,
            ),
            Text(
              "The reviews are very good, I guess we .....",
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: responsiveFontSize12,
                  color: ColorConstants().secondaryColor.withOpacity(0.2)),
            ),
          ],
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "16:48",
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: responsiveFontSize12,
                  color: ColorConstants().secondaryColor.withOpacity(0.2)),
            ),
            const SizedBox(
              height: 5,
            ),
            Icon(
              Icons.check,
              color: ColorConstants().primaryColor,
            ),
          ],
        ),
      ],
    );
  }
}
