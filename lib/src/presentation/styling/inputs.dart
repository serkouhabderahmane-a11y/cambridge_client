import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

class InputStyles {
  static InputDecoration primaryInputDecoration({
    required String hintText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontSize: FontSizes.medium,
        fontWeight: FontWeight.w400,
        color: Colors.grey.shade600,
      ),
      contentPadding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 20,
      ),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: const OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(
          color: AppColors.primaryGreenDark,
        ),
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      prefixIcon: Icon(
        prefixIcon,
        size: 28,
        color: AppColors.primaryGreenDark,
      ),
    );
  }

  static InputDecoration secondaryInputOutlineDecoration({
    required String hintText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontSize: FontSizes.medium,
        fontWeight: FontWeight.w400,
        color: Colors.grey.shade600,
      ),
      contentPadding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 20,
      ),
      filled: true,
      fillColor: Colors.grey.shade100,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(
          color: AppColors.primaryGreenDark,
        ),
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      prefixIcon: Icon(
        prefixIcon,
        size: 28,
        color: AppColors.primaryGreenDark,
      ),
    );
  }

  static InputDecoration cancelButton({
    required String hintText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontSize: FontSizes.medium,
        fontWeight: FontWeight.w400,
        color: Colors.grey.shade600,
      ),
      contentPadding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 20,
      ),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: const OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: Colors.red.shade900,
        ),
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      prefixIcon: Icon(
        prefixIcon,
        size: 28,
        color: Colors.red.shade900,
      ),
    );
  }
}

class AppColors {
  static const Color primaryGreenDark = Color(0xFF0E7255);
  static const Color primaryGreenLight = Color(0xFFD4F2E9);
}

WidgetStateProperty<Color?> createMaterialColor(Color color) {
  return WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
    // Return the same color for all states
    return color;
  });
}

class FontSizes {
  static const double xSmall = 10.0;
  static const double small = 12.0;
  static const double medium = 14.0;
  static const double large = 16.0;
  static const double xLarge = 20.0;
  static const double x2Large = 24.0;
  static const double x3Large = 28.0;
  static const double x4Large = 32.0;
  static const double x5Large = 36.0;
  static const double x6Large = 40.0;
}

class BtnStyles {
  static ButtonStyle primaryBtn({
    double? paddingX,
    double? paddingY,
    double? borderRadius,
  }) {
    return ButtonStyle(
      padding: WidgetStateProperty.all(
        EdgeInsets.symmetric(
            vertical: paddingY ?? 16, horizontal: paddingX ?? 16),
      ),
      backgroundColor: WidgetStateProperty.all(AppColors.primaryGreenDark),
      foregroundColor: WidgetStateProperty.all(
        Colors.white,
      ),
      textStyle: WidgetStateProperty.all(
        const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 999),
        ),
      ),
    );
  }

  static ButtonStyle greybutton({
    double? paddingX,
    double? paddingY,
    double? borderRadius,
  }) {
    return ButtonStyle(
      padding: WidgetStateProperty.all(
        EdgeInsets.symmetric(
            vertical: paddingY ?? 16, horizontal: paddingX ?? 16),
      ),
      backgroundColor:
          WidgetStateProperty.all(const Color.fromARGB(255, 154, 154, 154)),
      foregroundColor: WidgetStateProperty.all(
        Colors.white,
      ),
      textStyle: WidgetStateProperty.all(
        const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 999),
        ),
      ),
    );
  }

  // ghost button
  static ButtonStyle ghostBtn(
      {double? paddingX, double? paddingY, double? borderRadius}) {
    return ButtonStyle(
      padding: WidgetStateProperty.all(
        EdgeInsets.symmetric(
            vertical: paddingY ?? 16, horizontal: paddingX ?? 16),
      ),
      backgroundColor: WidgetStateProperty.all(Colors.grey.shade100),
      foregroundColor: WidgetStateProperty.all(
        Colors.black87,
      ),
      overlayColor: WidgetStateColor.resolveWith((states) {
        return Colors.grey.shade200;
      }),
      textStyle: WidgetStateProperty.all(
        TextStyle(
          fontSize: responsiveFontSize15,
          fontWeight: FontWeight.w500,
        ),
      ),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 999),
        ),
      ),
    );
  }

  static ButtonStyle btnDanger({
    double? paddingX,
    double? paddingY,
    double? borderRadius,
  }) {
    return ButtonStyle(
      padding: WidgetStateProperty.all(
        EdgeInsets.symmetric(
            vertical: paddingY ?? 8, horizontal: paddingX ?? 8),
      ),
      backgroundColor: WidgetStateProperty.all(Colors.red.shade900),
      foregroundColor: WidgetStateProperty.all(
        Colors.white,
      ),
      textStyle: WidgetStateProperty.all(
        TextStyle(
          fontSize: responsiveFontSize15,
          fontWeight: FontWeight.w600,
        ),
      ),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 999),
        ),
      ),
    );
  }

  static ButtonStyle iconBtn({double? paddingX, double? paddingY}) {
    return ButtonStyle(
      padding: WidgetStateProperty.all(
        EdgeInsets.symmetric(
            vertical: paddingY ?? 16, horizontal: paddingX ?? 16),
      ),
      backgroundColor: WidgetStateProperty.all(Colors.grey.shade100),
      foregroundColor: WidgetStateProperty.all(
        Colors.black87,
      ),
      overlayColor: WidgetStateColor.resolveWith((states) {
        return Colors.grey.shade200;
      }),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}
