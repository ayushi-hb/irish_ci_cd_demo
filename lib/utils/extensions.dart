import 'package:flutter/cupertino.dart';

import 'device_size.dart';

extension SizedBoxExtension on num {
  SizedBox get sbh => SizedBox(height: toDouble().h);

  SizedBox get sbw => SizedBox(width: toDouble().w);
}


extension HexColorExtension on String {
  Color toHexColor() {
    // Ensure the string has a valid length and add the '0xff' prefix if missing
    final hexString = startsWith('#') ? substring(1) : this;
    final colorString = hexString.length == 6 ? '0xff$hexString' : hexString;
    return Color(int.parse(colorString));
  }
}

extension SizeExtension on num {
  // Calculate height based on screen height
  double get h => this * (DeviceSize.screenHeight / 812);

  // Calculate width based on screen width
  double get w => this * (DeviceSize.screenWidth / 375);

  double get sp => this * (DeviceSize.screenWidth / 375);
}

extension StringExtension on String {
  String capitalizeFirst() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}

extension StringExtensions on String {
  String get toHideDigits {
    if (length < 4) {
      return '*' * length; // For very short strings
    }
    return '*' * (length - 4) + substring(length - 4);
  }
}


extension CustomOpacity on Color {
  Color withCustomOpacity(double opacity) {
    assert(opacity >= 0.0 && opacity <= 1.0,
        'Opacity must be between 0.0 and 1.0');
    return withValues(alpha: opacity);
  }
}
