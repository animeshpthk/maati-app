import 'package:flutter/material.dart';

ThemeData getAppTheme(BuildContext context, {required Brightness brightness}) {
  final size = MediaQuery.of(context).size;
  final shortestSide = size.shortestSide;

  // Scale factor: base at 400px width
  final scale = (shortestSide / 400).clamp(0.75, 1.2);
  final isDark = brightness == Brightness.dark;

  const Color seedColor = Color(0xFFC8E6C9);
  final colorScheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    surface: brightness == Brightness.light ? Color(0xfffff8e1) : null,
    surfaceContainer: brightness == Brightness.light ? Color(0xfff8f0dc) : null,
    brightness: brightness,
  );

  return ThemeData(
    brightness: brightness,
    useMaterial3: true,
    colorScheme: colorScheme,

    // AppBar
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.primaryFixed,
      foregroundColor: colorScheme.onPrimaryFixed,
      elevation: 4,
      titleTextStyle: TextStyle(
        fontSize: 20 * scale,
        fontWeight: FontWeight.bold,
        color: colorScheme.onPrimaryFixed,
      ),
    ),

    // Elevated Buttons
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        iconAlignment: IconAlignment.end,
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12 * scale),
        ),
        padding: EdgeInsets.symmetric(
          vertical: 16 * scale,
          horizontal: 24 * scale,
        ),
        textStyle: TextStyle(fontSize: 18 * scale, fontWeight: FontWeight.bold),
      ),
    ),

    // Text Button
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colorScheme.primary,
        textStyle: TextStyle(fontSize: 16 * scale, fontWeight: FontWeight.w500),
      ),
    ),

    // Outlined Button
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colorScheme.primary,
        side: BorderSide(color: colorScheme.primary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12 * scale),
        ),
        padding: EdgeInsets.symmetric(
          vertical: 14 * scale,
          horizontal: 20 * scale,
        ),
      ),
    ),

    // Input fields
    inputDecorationTheme: InputDecorationTheme(
      border: const OutlineInputBorder(),
      contentPadding: EdgeInsets.symmetric(
        vertical: 12 * scale,
        horizontal: 16 * scale,
      ),
      filled: true,
      fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
    ),

    // Cards
    cardTheme: CardThemeData(
      color: isDark ? Colors.grey[850] : Colors.white,
      elevation: 4,
      margin: EdgeInsets.all(8 * scale),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16 * scale),
      ),
    ),

    // Floating Action Button
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      elevation: 6,
    ),

    // SnackBars — responsive
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark
          ? colorScheme.surfaceContainerHighest
          : colorScheme.surfaceContainerLow,
      contentTextStyle: TextStyle(
        fontSize: 14 * scale,
        color: colorScheme.onSurface,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12 * scale),
      ),
      insetPadding: EdgeInsets.symmetric(
        horizontal: 16 * scale,
        vertical: 8 * scale,
      ),
      elevation: 4,
    ),

    // Dialogs — responsive
    dialogTheme: DialogThemeData(
      backgroundColor: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16 * scale),
      ),
      titleTextStyle: TextStyle(
        fontSize: 20 * scale,
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
      contentTextStyle: TextStyle(
        fontSize: 16 * scale,
        color: colorScheme.onSurfaceVariant,
      ),
    ),

    // Bottom Sheets — responsive
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24 * scale)),
      ),
      elevation: 8,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      modalBackgroundColor: colorScheme.surface,
      modalElevation: 8,
      constraints: BoxConstraints(
        minHeight: 100 * scale,
        maxHeight: size.height * 0.85,
      ),
    ),

    // Text Scaling
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 32 * scale,
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
      displayMedium: TextStyle(
        fontSize: 28 * scale,
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      displaySmall: TextStyle(
        fontSize: 24 * scale,
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 20 * scale,
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 18 * scale,
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 16 * scale,
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      bodyLarge: TextStyle(fontSize: 16 * scale, color: colorScheme.onSurface),
      bodyMedium: TextStyle(fontSize: 14 * scale, color: colorScheme.onSurface),
      bodySmall: TextStyle(fontSize: 12 * scale, color: colorScheme.onSurface),
      labelLarge: TextStyle(
        fontSize: 16 * scale,
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 14 * scale,
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      labelSmall: TextStyle(
        fontSize: 12 * scale,
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
    ),

    // Custom Extension
    extensions: [
      ExtraButtonStyles(
        cancel: ElevatedButton.styleFrom(
          backgroundColor: isDark ? Colors.grey[700] : Colors.grey[300],
          foregroundColor: isDark ? Colors.white : Colors.black,
          padding: EdgeInsets.symmetric(
            vertical: 12 * scale,
            horizontal: 18 * scale,
          ),
        ),
        delete: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(
            vertical: 12 * scale,
            horizontal: 18 * scale,
          ),
        ),
        submit: ElevatedButton.styleFrom(
          backgroundColor: Colors.green.shade600,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(
            vertical: 12 * scale,
            horizontal: 18 * scale,
          ),
        ),
        appBarButton: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.secondaryContainer,
          foregroundColor: colorScheme.onSecondaryContainer,
          padding: EdgeInsets.symmetric(
            vertical: 10 * scale,
            horizontal: 16 * scale,
          ),
        ),
        editButton: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.tertiary,
          foregroundColor: colorScheme.onTertiary,
          padding: EdgeInsets.symmetric(
            vertical: 10 * scale,
            horizontal: 14 * scale,
          ),
        ),
      ),
    ],
  );
}

/// 🔹 Theme Extension for custom buttons
class ExtraButtonStyles extends ThemeExtension<ExtraButtonStyles> {
  final ButtonStyle? cancel;
  final ButtonStyle? delete;
  final ButtonStyle? submit;
  final ButtonStyle? appBarButton;
  final ButtonStyle? editButton;

  const ExtraButtonStyles({
    this.cancel,
    this.delete,
    this.submit,
    this.appBarButton,
    this.editButton,
  });

  @override
  ExtraButtonStyles copyWith({
    ButtonStyle? cancel,
    ButtonStyle? delete,
    ButtonStyle? submit,
    ButtonStyle? appBarButton,
    ButtonStyle? editButton,
  }) {
    return ExtraButtonStyles(
      cancel: cancel ?? this.cancel,
      delete: delete ?? this.delete,
      submit: submit ?? this.submit,
      appBarButton: appBarButton ?? this.appBarButton,
      editButton: editButton ?? this.editButton,
    );
  }

  @override
  ExtraButtonStyles lerp(ThemeExtension<ExtraButtonStyles>? other, double t) {
    if (other is! ExtraButtonStyles) return this;
    return ExtraButtonStyles(
      cancel: ButtonStyle.lerp(cancel, other.cancel, t),
      delete: ButtonStyle.lerp(delete, other.delete, t),
      submit: ButtonStyle.lerp(submit, other.submit, t),
      appBarButton: ButtonStyle.lerp(appBarButton, other.appBarButton, t),
      editButton: ButtonStyle.lerp(editButton, other.editButton, t),
    );
  }
}

extension AppThemeContext on BuildContext {
  ExtraButtonStyles get buttons =>
      Theme.of(this).extension<ExtraButtonStyles>()!;
}
