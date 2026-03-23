import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../main.dart';
import '../../core/color_constants.dart';

class TextFieldWidget extends StatefulWidget {
  final TextEditingController controller;

  String hintText;
  bool isPassword;
  String? Function(String?) validationFunction;
  bool isEnabled;
  TextInputType textInputType;
  double textFieldWidth;
  Function(String?) onValueChange;
  int maxLines;
  Icon icon;
  double borderCircular;
  bool showIcon;
  Color filledColor;

  TextFieldWidget(
      {super.key,
      required this.controller,
      required this.hintText,
      required this.isPassword,
      required this.validationFunction,
      required this.textInputType,
      required this.textFieldWidth,
      required this.onValueChange,
      required this.maxLines,
      required this.icon,
      required this.borderCircular,
      required this.showIcon,
      required this.isEnabled,
      required this.filledColor});

  @override
  State<TextFieldWidget> createState() => _TextFieldWidgetState();
}

class _TextFieldWidgetState extends State<TextFieldWidget> {
  bool viewPassword = false;

  @override
  void initState() {
    super.initState();
    viewPassword = !widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.textFieldWidth,
      /*  margin: EdgeInsets.only(
          left: responsivePadding20,
          right: responsivePadding20),*/
      child: Column(
        children: [
          TextFormField(
            controller: widget.controller,
            textInputAction: TextInputAction.done,
            keyboardType: widget.textInputType,
            obscureText: !viewPassword,
            onChanged: widget.onValueChange,
            maxLines: viewPassword ? widget.maxLines : 1,
            enabled: widget.isEnabled,
            style: TextStyle(
                fontSize: responsiveFontSize16, fontWeight: FontWeight.w400),
            decoration: InputDecoration(
                fillColor: widget.filledColor,
                filled: true,
                prefixIcon: widget.showIcon
                    ? widget.isPassword
                        ? IconButton(
                            icon: Icon(
                              viewPassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: ColorConstants().primaryColor,
                            ),
                            onPressed: () {
                              if (viewPassword == true) {
                                viewPassword = false;
                              } else {
                                viewPassword = true;
                              }
                              setState(() {});
                            },
                          )
                        : widget.icon
                    : null,
                isDense: true,
                contentPadding: EdgeInsets.all(responsivePadding20),
                hintText: widget.hintText,
                hintStyle: TextStyle(
                    color: ColorConstants().Greytext,
                    fontSize: responsiveFontSize16,
                    fontWeight: FontWeight.w400),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      width: 0.5, color: ColorConstants().borderColor),
                  borderRadius: BorderRadius.circular(widget.borderCircular),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      width: 1.5, color: ColorConstants().borderColor),
                  borderRadius: BorderRadius.circular(widget.borderCircular),
                ),
                disabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      width: 0.5,
                      color: !widget.isEnabled
                          ? ColorConstants().borderColor
                          : Colors.black12),
                  borderRadius: BorderRadius.circular(widget.borderCircular),
                ),
                errorBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      width: 1.5, color: ColorConstants().errorColor),
                  borderRadius: BorderRadius.circular(widget.borderCircular),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      width: 1.50, color: ColorConstants().errorColor),
                  borderRadius: BorderRadius.circular(widget.borderCircular),
                )),
            validator: widget.validationFunction,
          ),
        ],
      ),
    );
  }
}
