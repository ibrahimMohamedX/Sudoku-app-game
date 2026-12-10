import 'package:flutter/widgets.dart';

import 'device_type.dart';

abstract final class Responsive {
  static const double mobileMaxWidth = 600;
  static const double tabletMaxWidth = 1024;
  static const double designWidth = 390;

  static DeviceType getDeviceType(double width) {
    if (width < mobileMaxWidth) {
      return DeviceType.mobile;
    }
    if (width < tabletMaxWidth) {
      return DeviceType.tablet;
    }
    return DeviceType.desktop;
  }

  static DeviceType deviceType(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return getDeviceType(width);
  }

  static bool isMobile(BuildContext context) =>
      deviceType(context) == DeviceType.mobile;

  static bool isTablet(BuildContext context) =>
      deviceType(context) == DeviceType.tablet;

  static bool isDesktop(BuildContext context) =>
      deviceType(context) == DeviceType.desktop;

  static double width(BuildContext context, [double? factor]) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    return factor == null ? screenWidth : screenWidth * factor;
  }

  static double height(BuildContext context, [double? factor]) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    return factor == null ? screenHeight : screenHeight * factor;
  }

  static double scale(BuildContext context, double factor) {
    return width(context) / designWidth * factor;
  }

  static T value<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    final type = deviceType(context);
    if (type == DeviceType.desktop && desktop != null) {
      return desktop;
    }
    if (type != DeviceType.mobile && tablet != null) {
      return tablet;
    }
    return mobile;
  }

  static double fontScale(BuildContext context, double factor) {
    final ratio = (width(context) / designWidth).clamp(0.8, 1.4);
    return factor * ratio;
  }

  static int columns(BuildContext context) {
    return switch (deviceType(context)) {
      DeviceType.mobile => 4,
      DeviceType.tablet => 8,
      DeviceType.desktop => 12,
    };
  }

  static EdgeInsets pagePadding(BuildContext context) {
    return switch (deviceType(context)) {
      DeviceType.mobile => const EdgeInsets.symmetric(horizontal: 16),
      DeviceType.tablet => const EdgeInsets.symmetric(horizontal: 24),
      DeviceType.desktop => const EdgeInsets.symmetric(horizontal: 32),
    };
  }

  static bool isCompactHeight(BuildContext context) {
    return MediaQuery.sizeOf(context).height < 480;
  }
}
