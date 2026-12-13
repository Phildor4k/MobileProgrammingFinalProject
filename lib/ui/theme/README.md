# `lib/ui/theme/`

## Responsibility
Provides consistent Material 3 color schemes and component styling across light and dark modes.

## Contents
- `app_theme.dart` — `AppTheme` class with `light()` and `dark()` `ThemeData` builders.

## Main Logic / Flow
Defines shared seed colors (`primaryTeal`, `accentAmber`, `uzbekBlue`) and card/input border styles consumed by `HomeServeApp`.

## Dependencies
- **Uses**: `flutter/material.dart`
- **Used by**: `lib/main.dart`
