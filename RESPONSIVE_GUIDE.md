# Responsive Design Guide for Tranquil App

This guide explains how the Tranquil application has been made responsive to work seamlessly across all mobile device screen sizes using the `ResponsiveUtils` utility.

## Overview

The app now includes a comprehensive responsive utility system located at `lib/utils/responsive_utils.dart` that automatically adapts UI elements based on device screen size.

### Supported Device Types

The utility classifies devices into 4 categories:

- **Small**: < 360px width (older/smaller phones)
- **Medium**: 360-400px width (most modern phones)
- **Large**: > 400px width, < 600px shortest side (larger phones)
- **Tablet**: >= 600px shortest side (tablets)

## How to Use

### 1. Import the Utility

```dart
import 'package:tranquil/utils/responsive_utils.dart';
```

### 2. Access ResponsiveUtils

Use the context extension for easy access:

```dart
final responsive = context.responsive;
```

## Core Features

### Font Sizing

Automatically scales fonts based on device size:

```dart
Text(
  'Hello World',
  style: GoogleFonts.poppins(
    fontSize: responsive.getFontSize(16), // Base size: 16
  ),
)
```

- Small devices: 85% of base size
- Medium devices: 95% of base size
- Large devices: 100% of base size
- Tablets: 115% of base size

### Padding & Margins

Responsive padding and margins:

```dart
Padding(
  padding: EdgeInsets.all(responsive.getPadding(20.0)),
  child: YourWidget(),
)
```

### Icon Sizing

Responsive icons:

```dart
Icon(
  Icons.home,
  size: responsive.getIconSize(24),
)
```

### Border Radius

Responsive border radius:

```dart
BorderRadius.circular(responsive.getBorderRadius(16))
```

### Spacing

Convenient spacing widgets:

```dart
Column(
  children: [
    Widget1(),
    responsive.verticalSpace(16),  // Responsive vertical spacing
    Widget2(),
  ],
)

Row(
  children: [
    Widget1(),
    responsive.horizontalSpace(12),  // Responsive horizontal spacing
    Widget2(),
  ],
)
```

### Grid Layouts

Responsive grid column counts:

```dart
GridView(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: responsive.getGridCrossAxisCount(
      baseCount: 2,
      smallCount: 2,
      tabletCount: 3,
    ),
    mainAxisSpacing: responsive.getSpacing(16),
    crossAxisSpacing: responsive.getSpacing(16),
  ),
  children: [...],
)
```

### Conditional Values

Get different values based on device type:

```dart
final height = responsive.getResponsiveValue(
  defaultValue: 100.0,
  small: 80.0,
  tablet: 120.0,
);
```

### Elevation

Responsive shadows and elevation:

```dart
BoxShadow(
  blurRadius: responsive.getElevation(8),
  offset: Offset(0, 2),
)
```

## Complete Example

Here's a complete example of a responsive card:

```dart
Widget buildResponsiveCard(BuildContext context) {
  final responsive = context.responsive;
  
  return Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(responsive.getBorderRadius(16)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: responsive.getElevation(8),
          offset: Offset(0, 2),
        ),
      ],
    ),
    padding: EdgeInsets.all(responsive.getPadding(16)),
    child: Column(
      children: [
        Icon(
          Icons.star,
          size: responsive.getIconSize(32),
          color: Colors.amber,
        ),
        responsive.verticalSpace(8),
        Text(
          'Responsive Card',
          style: GoogleFonts.poppins(
            fontSize: responsive.getFontSize(18),
            fontWeight: FontWeight.bold,
          ),
        ),
        responsive.verticalSpace(4),
        Text(
          'This card adapts to all screen sizes',
          style: GoogleFonts.poppins(
            fontSize: responsive.getFontSize(14),
          ),
        ),
      ],
    ),
  );
}
```

## Best Practices

1. **Always use responsive values for UI dimensions** - Use `getFontSize()`, `getPadding()`, `getIconSize()`, etc. instead of hard-coded values.

2. **Wrap Builder widgets when needed** - If you need to access responsive within a deeply nested widget tree:

   ```dart
   Builder(
     builder: (context) {
       final responsive = context.responsive;
       return YourWidget();
     },
   )
   ```

3. **Test on multiple screen sizes** - Use Flutter's device preview or test on physical devices of different sizes.

4. **Use spacing widgets** - Prefer `responsive.verticalSpace()` and `responsive.horizontalSpace()` over SizedBox for consistent spacing.

5. **Consider orientation** - Check `responsive.isPortrait` or `responsive.isLandscape` for orientation-specific layouts.

## Advanced Features

### Screen Dimensions

```dart
final width = responsive.screenWidth;
final height = responsive.screenHeight;
```

### Percentage-based Sizing

```dart
final halfScreenWidth = responsive.widthPercent(0.5);  // 50% of screen width
final quarterHeight = responsive.heightPercent(0.25);   // 25% of screen height
```

### Device Type Checking

```dart
if (responsive.isSmallDevice) {
  // Show simplified UI
} else if (responsive.isTablet) {
  // Show expanded UI
}
```

### Scaled Values

Scale values proportionally to screen size:

```dart
// Scale based on iPhone 8 dimensions (375x667)
final scaledWidth = responsive.scaleWidth(200);  // Scales 200px proportionally
final scaledHeight = responsive.scaleHeight(100); // Scales 100px proportionally
```

### Safe Area Insets

```dart
final topPadding = responsive.topSafeArea;      // Status bar height
final bottomPadding = responsive.bottomSafeArea;  // Bottom safe area (notches, etc.)
```

## Pages Updated

The following pages have been updated to use ResponsiveUtils:

1. ✅ **home_page.dart** - Fully responsive with adaptive grids, text, spacing, and icons
2. More pages can be updated following the same pattern

## Migration Guide

To make an existing page responsive:

1. Import ResponsiveUtils
2. Replace hardcoded sizes with responsive methods:
   - `fontSize: 16` → `fontSize: responsive.getFontSize(16)`
   - `padding: EdgeInsets.all(20)` → `padding: EdgeInsets.all(responsive.getPadding(20))`
   - `SizedBox(height: 16)` → `responsive.verticalSpace(16)`
   - `Icon(size: 24)` → `Icon(size: responsive.getIconSize(24))`
3. Update grid layouts to use `getGridCrossAxisCount()`
4. Test on multiple device sizes

## Testing

To test responsiveness:

1. **Flutter DevTools**: Use device preview in Flutter DevTools
2. **Emulators**: Test on emulators of different sizes
3. **Physical Devices**: Test on actual devices ranging from small phones to tablets

## Support

For questions or issues related to responsive design, please refer to this guide or check the `ResponsiveUtils` class documentation in `lib/utils/responsive_utils.dart`.

---

**Note**: This responsive system ensures that Tranquil provides an optimal user experience across all mobile device screen sizes, from compact phones to large tablets.
