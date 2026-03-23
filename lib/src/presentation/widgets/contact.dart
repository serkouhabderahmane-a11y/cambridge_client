import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/data/models/all_services_response_model.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../main.dart';
import '../screens/chat/chat.dart';
import 'text_button.dart';

class ContactWidget extends StatelessWidget {
  const ContactWidget({
    required this.providerName,
    required this.providerid,
    super.key,
  });

  final String providerName;
  final String providerid;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
          top: responsivePadding20, bottom: responsivePadding20),
      padding: EdgeInsets.all(responsivePadding20),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: ColorConstants().primaryColor),
      child: Row(
        children: [
          ClipOval(
            child: SizedBox.fromSize(
              size: const Size.fromRadius(20), // Image radius
              child:
                  Image.asset('assets/images/profile.jpg', fit: BoxFit.cover),
            ),
          ),
          const SizedBox(
            width: 10,
          ),
          Text(
            providerName,
            style: TextStyle(
                color: ColorConstants().white,
                fontWeight: FontWeight.w600,
                fontSize: responsiveFontSize16),
          ),
          const Spacer(),
          TextButtonWidget(
            buttonWidth: MediaQuery.of(context).size.width * 0.25,
            onPressed: () {
              /* navigatorKey.currentState?.push(
                MaterialPageRoute(
                  builder: (context) => ChatScreen(id: providerid),
                ),
              );*/
            },
            text: 'Contact',
            fontSize: responsiveFontSize14,
            padding: responsivePadding10,
            hasShadow: false,
            isFilled: false,
            buttonColor: ColorConstants().primaryColor,
          ),
        ],
      ),
    );
  }
}
