import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loading_overlay/loading_overlay.dart';

class FullScreenLoader extends ConsumerWidget {
  FullScreenLoader({
    super.key,
    required this.child,
    required this.isLoading,
  });

  Widget child;
  bool isLoading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LoadingOverlay(
      isLoading: isLoading,
      color: Colors.black.withOpacity(0.5),
      progressIndicator: Container(
        width: 70,
        height: 70,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: CircularProgressIndicator(
          color: ColorConstants().primaryColor,
        ),
      ),
      child: child,
    );
  }
}
