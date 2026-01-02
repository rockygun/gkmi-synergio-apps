import 'package:flutter/material.dart';

class AppTextStyles {
  // Heading Styles
  static TextStyle heading1({required BuildContext context}) {
    return _getResponsiveTextStyle(context, 32, 28, FontWeight.w700);
  }

  static TextStyle heading2({required BuildContext context}) {
    return _getResponsiveTextStyle(context, 28, 24, FontWeight.w700);
  }

  static TextStyle heading3({required BuildContext context}) {
    return _getResponsiveTextStyle(context, 24, 20, FontWeight.w600);
  }

  static TextStyle heading4({required BuildContext context}) {
    return _getResponsiveTextStyle(context, 20, 18, FontWeight.w600);
  }

  // Body Styles
  static TextStyle bodyLarge({required BuildContext context}) {
    return _getResponsiveTextStyle(context, 18, 16, FontWeight.w500);
  }

  static TextStyle bodyMedium({required BuildContext context}) {
    return _getResponsiveTextStyle(context, 16, 14, FontWeight.w400);
  }

  static TextStyle bodySmall({required BuildContext context}) {
    return _getResponsiveTextStyle(context, 14, 12, FontWeight.w400);
  }

  // Label Styles
  static TextStyle labelLarge({required BuildContext context}) {
    return _getResponsiveTextStyle(context, 14, 12, FontWeight.w600);
  }

  static TextStyle labelMedium({required BuildContext context}) {
    return _getResponsiveTextStyle(context, 12, 11, FontWeight.w600);
  }

  static TextStyle labelSmall({required BuildContext context}) {
    return _getResponsiveTextStyle(context, 10, 9, FontWeight.w600);
  }

  // Caption Styles
  static TextStyle caption({required BuildContext context}) {
    return _getResponsiveTextStyle(context, 12, 10, FontWeight.w400);
  }

  // Button Styles
  static TextStyle button({required BuildContext context}) {
    return _getResponsiveTextStyle(context, 16, 14, FontWeight.w600);
  }

  /// Helper method to calculate responsive text size based on device height
  /// This respects system text scaling preferences for accessibility
  static TextStyle _getResponsiveTextStyle(
    BuildContext context,
    double largeScreenSize,
    double smallScreenSize,
    FontWeight weight,
  ) {
    // Get system text scale factor (accessibility setting)
    final textScaleFactor = MediaQuery.textScaleFactorOf(context);

    // Determine base font size based on screen size
    final isSmallScreen = MediaQuery.of(context).size.height < 600;
    final baseFontSize = isSmallScreen ? smallScreenSize : largeScreenSize;

    // Apply text scale factor while respecting reasonable bounds
    final finalFontSize = (baseFontSize * textScaleFactor).clamp(8.0, 40.0);

    return TextStyle(
      fontSize: finalFontSize,
      fontWeight: weight,
      fontFamily: 'Poppins',
      height: 1.5,
      color: Colors.black87,
    );
  }
}

/// Helper class to get responsive padding and spacing
class AppSpacing {
  // Standard spacing increments
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  static double getResponsivePadding(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.height < 600;
    return isSmallScreen ? md : lg;
  }

  static double getResponsiveMargin(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.height < 600;
    return isSmallScreen ? sm : md;
  }
}
