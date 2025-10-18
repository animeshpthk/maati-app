import 'package:flutter/material.dart';

ThemeData getAppTheme({required Brightness brightness}) {
  Color seedColor = Color(0xFFC8E6C9);
  final isDark = brightness == Brightness.dark;

  final ColorScheme colorScheme = ColorScheme.fromSeed(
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
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: colorScheme.onPrimaryFixed,
      ),
    ),

    // ElevatedButton
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        iconAlignment: IconAlignment.end,
        backgroundColor: colorScheme.primary.withValues(),
        foregroundColor: colorScheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    ),

    // TextButton
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colorScheme.primary,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    ),

    // OutlinedButton
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colorScheme.primary,
        side: BorderSide(color: colorScheme.primary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      ),
    ),

    // Inputs
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(),
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      filled: true,
      fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
    ),

    // Cards
    cardTheme: CardThemeData(
      color: isDark ? Colors.grey[850] : Colors.white,
      elevation: 4,
      margin: const EdgeInsets.all(8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),

    // FAB
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      elevation: 6,
    ),

    // TextTheme
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      displaySmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      bodyLarge: TextStyle(fontSize: 16, color: colorScheme.onSurface),
      bodyMedium: TextStyle(fontSize: 14, color: colorScheme.onSurface),
      bodySmall: TextStyle(fontSize: 12, color: colorScheme.onSurface),
      labelLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      labelSmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
    ),
    extensions: [
      ExtraButtonStyles(
        cancel: ElevatedButton.styleFrom(
          backgroundColor: isDark ? Colors.grey[700] : Colors.grey[300],
          foregroundColor: isDark ? Colors.white : Colors.black,
        ),
        delete: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          padding: EdgeInsets.zero,
        ),
        submit: ElevatedButton.styleFrom(
          backgroundColor: Colors.green.shade600,
          foregroundColor: Colors.white,
        ),
        appBarButton: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.secondaryContainer,
          foregroundColor: colorScheme.onSecondaryContainer,
        ),
        editButton: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.tertiary,
          foregroundColor: colorScheme.onTertiary,
          padding: EdgeInsets.zero,
        ),
      ),
    ],
  );
}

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
      editButton: ButtonStyle.lerp(editButton, other.appBarButton, t),
    );
  }
}

extension AppThemeContext on BuildContext {
  ExtraButtonStyles get buttons =>
      Theme.of(this).extension<ExtraButtonStyles>()!;
}
