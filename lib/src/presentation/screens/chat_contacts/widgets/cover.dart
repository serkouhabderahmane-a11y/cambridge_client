import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

class CoverWidget extends StatelessWidget {
  CoverWidget({super.key, required this.child});

  Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: SizedBox(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      child: Stack(
        children: [
          /* Positioned(
              right: 0, child: Image.asset("assets/images/upper frame.png")),
          Positioned(
              bottom: 0,
              left: 0,
              child: Image.asset("assets/images/lower frame.png")),*/
          child
        ],
      ),
    ));
  }
}
