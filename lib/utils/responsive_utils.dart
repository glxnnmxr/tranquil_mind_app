import 'package:flutter/material.dart';


class ResponsiveUtils {
  final BuildContext context;
  late final double _screenWidth;
  late final double _screenHeight;
  late final double _shortestSide;
  late final DeviceType _deviceType;
  late final Orientation _orientation;

  ResponsiveUtils(this.context) {
    final mediaQuery = MediaQuery.of(context);
    _screenWidth = mediaQuery.size.width;
    _screenHeight = mediaQuery.size.height;
    _shortestSide = mediaQuery.size.shortestSide;
    _orientation = mediaQuery.orientation;
    _deviceType = _determineDeviceType();
  }


  double get screenWidth => _screenWidth;

 
  double get screenHeight => _screenHeight;

  
  Orientation get orientation => _orientation;


  DeviceType get deviceType => _deviceType;

 
  bool get isPortrait => _orientation == Orientation.portrait;


  bool get isLandscape => _orientation == Orientation.landscape;


  bool get isSmallDevice => _screenWidth < 360 || _shortestSide < 300;

  
  bool get isMediumDevice =>
      _screenWidth >= 360 && _screenWidth < 400 && _shortestSide >= 300;


  bool get isLargeDevice => _screenWidth >= 400 && _shortestSide < 600;


  bool get isTablet => _shortestSide >= 600;

  DeviceType _determineDeviceType() {
    if (_shortestSide >= 600) return DeviceType.tablet;
    if (_screenWidth >= 400) return DeviceType.large;
    if (_screenWidth >= 360) return DeviceType.medium;
    return DeviceType.small;
  }

  
  double widthPercent(double percentage) {
    return _screenWidth * percentage;
  }


  double heightPercent(double percentage) {
    return _screenHeight * percentage;
  }


  double getFontSize(double baseFontSize) {
    if (isSmallDevice) {
      return baseFontSize * 0.85;
    } else if (isMediumDevice) {
      return baseFontSize * 0.95;
    } else if (isLargeDevice) {
      return baseFontSize;
    } else {
    
      return baseFontSize * 1.15;
    }
  }


  double getPadding(double basePadding) {
    if (isSmallDevice) {
      return basePadding * 0.75;
    } else if (isMediumDevice) {
      return basePadding * 0.9;
    } else if (isLargeDevice) {
      return basePadding;
    } else {
   
      return basePadding * 1.2;
    }
  }


  double getMargin(double baseMargin) {
    return getPadding(baseMargin);
  }


  double getIconSize(double baseIconSize) {
    if (isSmallDevice) {
      return baseIconSize * 0.85;
    } else if (isMediumDevice) {
      return baseIconSize * 0.95;
    } else if (isLargeDevice) {
      return baseIconSize;
    } else {
   
      return baseIconSize * 1.15;
    }
  }


  double getBorderRadius(double baseRadius) {
    if (isSmallDevice) {
      return baseRadius * 0.85;
    } else if (isLargeDevice || isTablet) {
      return baseRadius * 1.1;
    }
    return baseRadius;
  }


  double getSpacing(double baseSpacing) {
    if (isSmallDevice) {
      return baseSpacing * 0.75;
    } else if (isMediumDevice) {
      return baseSpacing * 0.9;
    } else if (isLargeDevice) {
      return baseSpacing;
    } else {
     
      return baseSpacing * 1.2;
    }
  }

  double getButtonHeight(double baseHeight) {
    if (isSmallDevice) {
      return baseHeight * 0.85;
    } else if (isTablet) {
      return baseHeight * 1.15;
    }
    return baseHeight;
  }

  double getElevation(double baseElevation) {
    if (isSmallDevice) {
      return baseElevation * 0.75;
    } else if (isTablet) {
      return baseElevation * 1.2;
    }
    return baseElevation;
  }


  int getGridCrossAxisCount({
    int baseCount = 2,
    int? smallCount,
    int? mediumCount,
    int? largeCount,
    int? tabletCount,
  }) {
    if (isSmallDevice && smallCount != null) return smallCount;
    if (isMediumDevice && mediumCount != null) return mediumCount;
    if (isLargeDevice && largeCount != null) return largeCount;
    if (isTablet && tabletCount != null) return tabletCount;


    if (isSmallDevice) return baseCount;
    if (isTablet) return baseCount + 1;
    return baseCount;
  }

  T getResponsiveValue<T>({
    required T defaultValue,
    T? small,
    T? medium,
    T? large,
    T? tablet,
  }) {
    switch (_deviceType) {
      case DeviceType.small:
        return small ?? defaultValue;
      case DeviceType.medium:
        return medium ?? defaultValue;
      case DeviceType.large:
        return large ?? defaultValue;
      case DeviceType.tablet:
        return tablet ?? defaultValue;
    }
  }


  EdgeInsets getResponsivePadding({
    required EdgeInsets defaultPadding,
    EdgeInsets? small,
    EdgeInsets? medium,
    EdgeInsets? large,
    EdgeInsets? tablet,
  }) {
    switch (_deviceType) {
      case DeviceType.small:
        return small ?? defaultPadding * 0.75;
      case DeviceType.medium:
        return medium ?? defaultPadding * 0.9;
      case DeviceType.large:
        return large ?? defaultPadding;
      case DeviceType.tablet:
        return tablet ?? defaultPadding * 1.2;
    }
  }


  double scaleWidth(double size, {double baseWidth = 375}) {
    return (size / baseWidth) * _screenWidth;
  }

 
  double scaleHeight(double size, {double baseHeight = 667}) {
    return (size / baseHeight) * _screenHeight;
  }


  EdgeInsets get safeAreaPadding => MediaQuery.of(context).padding;


  double get bottomSafeArea => MediaQuery.of(context).padding.bottom;

  double get topSafeArea => MediaQuery.of(context).padding.top;

 
  SizedBox verticalSpace(double height) {
    return SizedBox(height: getSpacing(height));
  }


  SizedBox horizontalSpace(double width) {
    return SizedBox(width: getSpacing(width));
  }
}


enum DeviceType {
  small, 
  medium, 
  large,
  tablet, 
}


extension ResponsiveExtension on BuildContext {
  ResponsiveUtils get responsive => ResponsiveUtils(this);
}

extension EdgeInsetsScale on EdgeInsets {
  EdgeInsets operator *(double scale) {
    return EdgeInsets.fromLTRB(
      left * scale,
      top * scale,
      right * scale,
      bottom * scale,
    );
  }
}
