import 'package:canbridge_clean/src/presentation/widgets/heading.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../widgets/text_button.dart';
import '../../../widgets/text_field.dart';

class EditMilestoneDialog extends StatefulWidget {
  EditMilestoneDialog(
      {super.key, required this.title, required this.description});

  String title;
  String description;

  @override
  State<EditMilestoneDialog> createState() => _EditMilestoneDialogState();
}

const List<String> proofs = <String>[
  'Location',
  'Image',
  'Text',
];

class _EditMilestoneDialogState extends State<EditMilestoneDialog> {
  final TextEditingController titleController = TextEditingController();

  final TextEditingController descriptionController = TextEditingController();

  final TextEditingController priceController = TextEditingController();
  String proof = proofs.first;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    titleController.text = widget.title;
    descriptionController.text = widget.description;
  }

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
            HeadingWidget(
              title: "Edit Milestone",
              color: ColorConstants().primaryColor,
            ),
            const SizedBox(
              height: 20,
            ),
            TextFieldWidget(
              filledColor: ColorConstants().thirdColor,
              hintText: "Title",
              controller: titleController,
              isPassword: false,
              validationFunction: (value) {
                return null;
              },
              textInputType: TextInputType.text,
              textFieldWidth: MediaQuery.of(context).size.width,
              onValueChange: (value) {},
              maxLines: 1,
              borderCircular: 10,
              icon: const Icon(Icons.password),
              showIcon: false,
              isEnabled: true,
            ),
            const SizedBox(
              height: 10,
            ),
            TextFieldWidget(
              filledColor: ColorConstants().thirdColor,
              hintText: "Description",
              controller: descriptionController,
              isPassword: false,
              validationFunction: (value) {
                return null;
              },
              textInputType: TextInputType.text,
              textFieldWidth: MediaQuery.of(context).size.width,
              onValueChange: (value) {},
              maxLines: 5,
              borderCircular: 10,
              icon: const Icon(Icons.password),
              showIcon: false,
              isEnabled: true,
            ),
            const SizedBox(
              height: 10,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Proof",
                  style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: responsiveFontSize14),
                ),
                DropdownButton<String>(
                  value: proof,
                  icon: null,
                  elevation: 16,
                  dropdownColor: Colors.white,
                  style: TextStyle(color: ColorConstants().primaryColor),
                  underline: null,
                  onChanged: (String? value) {
                    setState(() {
                      proof = value!;
                    });
                  },
                  items: proofs.map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ],
            ),
            const SizedBox(
              height: 10,
            ),
            TextButtonWidget(
              buttonWidth: MediaQuery.of(context).size.width,
              onPressed: () async {
                FocusScope.of(context).unfocus();
              },
              text: 'Save',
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
