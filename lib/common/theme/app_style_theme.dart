import 'package:PiliPlus/models/common/theme/app_style.dart';
import 'package:material_ui/material_ui.dart';

/// Flutter adaptation of the palette and rounded surfaces in miui/miuix.
class AppStyleTheme extends ThemeExtension<AppStyleTheme> {
  const AppStyleTheme(this.style);

  final AppStyle style;

  static bool isMiuix(ThemeData theme) =>
      theme.extension<AppStyleTheme>()?.style == AppStyle.miuix;

  @override
  AppStyleTheme copyWith({AppStyle? style}) =>
      AppStyleTheme(style ?? this.style);

  @override
  AppStyleTheme lerp(covariant AppStyleTheme? other, double t) =>
      other == null || t < 0.5 ? this : other;

  static ThemeData apply(ThemeData theme, AppStyle style) {
    theme = theme.copyWith(
      extensions: [
        ...theme.extensions.values.where((item) => item is! AppStyleTheme),
        AppStyleTheme(style),
      ],
    );
    if (style == AppStyle.material) return theme;

    final dark = theme.brightness == Brightness.dark;
    final background = dark ? Colors.black : const Color(0xFFF7F7F7);
    final surface = dark ? const Color(0xFF242424) : Colors.white;
    final variant = dark ? const Color(0xFF2D2D2D) : const Color(0xFFE8E8E8);
    final colors = theme.colorScheme.copyWith(
      surface: background,
      onSurface: dark ? const Color(0xFFF2F2F2) : const Color(0xFF191919),
      onSurfaceVariant: dark ? const Color(0xFFAAAAAA) : const Color(0xFF666666),
      surfaceContainerLowest: background,
      surfaceContainerLow: surface,
      surfaceContainer: surface,
      surfaceContainerHigh: variant,
      surfaceContainerHighest: variant,
      outline: dark ? const Color(0xFFAAAAAA) : const Color(0xFF767676),
      outlineVariant: variant,
    );
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    );
    const buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
    );
    return theme.copyWith(
      colorScheme: colors,
      canvasColor: background,
      scaffoldBackgroundColor: background,
      appBarTheme: theme.appBarTheme.copyWith(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 64,
        titleTextStyle: theme.appBarTheme.titleTextStyle?.copyWith(fontSize: 20),
      ),
      cardTheme: theme.cardTheme.copyWith(
        color: surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: shape,
      ),
      dialogTheme: theme.dialogTheme.copyWith(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: shape,
      ),
      bottomSheetTheme: theme.bottomSheetTheme.copyWith(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      popupMenuTheme: theme.popupMenuTheme.copyWith(
        color: surface,
        surfaceTintColor: Colors.transparent,
        shape: shape,
        elevation: 4,
      ),
      listTileTheme: theme.listTileTheme.copyWith(
        minVerticalPadding: 14,
        horizontalTitleGap: 16,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      ),
      switchTheme: theme.switchTheme.copyWith(
        thumbIcon: const WidgetStatePropertyAll<Icon?>(null),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.disabled)
                ? Colors.white.withValues(alpha: 0.5)
                : Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          final color = states.contains(WidgetState.selected)
              ? colors.primary
              : variant;
          return states.contains(WidgetState.disabled)
              ? color.withValues(alpha: 0.4)
              : color;
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: (theme.filledButtonTheme.style ?? const ButtonStyle()).copyWith(
          shape: const WidgetStatePropertyAll(buttonShape),
          minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: (theme.outlinedButtonTheme.style ?? const ButtonStyle()).copyWith(
          shape: const WidgetStatePropertyAll(buttonShape),
          minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
        ),
      ),
      navigationBarTheme: theme.navigationBarTheme.copyWith(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colors.primary.withValues(alpha: 0.12),
      ),
      navigationRailTheme: theme.navigationRailTheme.copyWith(
        backgroundColor: background,
        indicatorColor: colors.primary.withValues(alpha: 0.12),
      ),
    );
  }
}
