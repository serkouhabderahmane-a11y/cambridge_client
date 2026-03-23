import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

class CheckBoxWidget extends StatefulWidget {
  CheckBoxWidget(
      {super.key, required this.isChecked, required this.onPressedFunction});

  bool? isChecked;
  Function(bool?) onPressedFunction;

  @override
  State<CheckBoxWidget> createState() => _CheckBoxWidgetState();
}

class _CheckBoxWidgetState extends State<CheckBoxWidget> {
  @override
  Widget build(BuildContext context) {
    return Checkbox(
      isError: true,
      tristate: false,
      value: widget.isChecked,
      onChanged: (bool? value) {
        setState(() {
          widget.isChecked = value;
        });
        widget.onPressedFunction(value);
      },
    );
  }
}
