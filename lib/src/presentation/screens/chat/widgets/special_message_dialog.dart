import 'package:canbridge_clean/src/core/constants.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../core/color_constants.dart';
import '../../../widgets/text_button.dart';
import '../../../widgets/text_field.dart';

class SpecialMessageDialog extends StatelessWidget {
  SpecialMessageDialog({
    super.key,
  });

  final TextEditingController specialMessageController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(responsivePadding20),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(10)),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Add New Terms & Condition",
              style: TextStyle(
                  fontWeight: FontWeight.w500, fontSize: responsiveFontSize18),
            ),
            const SizedBox(
              height: 20,
            ),
            TextFieldWidget(
              hintText: "Share Your Experience",
              controller: specialMessageController,
              isPassword: false,
              validationFunction: (value) {
                return null;
              },
              textInputType: TextInputType.text,
              textFieldWidth: MediaQuery.of(context).size.width,
              onValueChange: (value) {},
              maxLines: 8,
              borderCircular: 10,
              icon: const Icon(Icons.password),
              showIcon: false,
              isEnabled: true,
              filledColor: ColorConstants().thirdColor,
            ),
            const SizedBox(
              height: 20,
            ),
            TextButtonWidget(
              buttonWidth: MediaQuery.of(context).size.width,
              onPressed: () async {
                FocusScope.of(context).unfocus();
              },
              text: 'Send',
              fontSize: responsiveFontSize20,
              padding: responsivePadding15,
              hasShadow: false,
              isFilled: true,
              buttonColor: ColorConstants().primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}
