import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import 'app_durations.dart';
import 'app_effects.dart';
import 'app_interaction.dart';
import 'app_page_transitions.dart';
import 'app_palette.dart';
import 'app_shape.dart';
import 'app_sizes.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData light({
    String? fontFamily,
    List<String>? fontFamilyFallback,
    Color? primary,
    Color? secondary,
    AppPalette? palette,
    AppShape shape = const AppShape.rounded(),
    AppTypography? typography,
    AppEffects? effects,
    AppInteractionStyle interaction = const AppInteractionStyle(),
    Locale? locale,
  }) {
    return _base(
      palette ?? AppPalette.light(primary: primary, secondary: secondary),
      _typography(typography, fontFamily, fontFamilyFallback),
      locale,
      shape,
      effects,
      interaction,
    );
  }

  static ThemeData dark({
    String? fontFamily,
    List<String>? fontFamilyFallback,
    Color? primary,
    Color? secondary,
    AppPalette? palette,
    AppShape shape = const AppShape.rounded(),
    AppTypography? typography,
    AppEffects? effects,
    AppInteractionStyle interaction = const AppInteractionStyle(),
    Locale? locale,
  }) {
    return _base(
      palette ?? AppPalette.dark(primary: primary, secondary: secondary),
      _typography(typography, fontFamily, fontFamilyFallback),
      locale,
      shape,
      effects,
      interaction,
    );
  }

  static AppTypography _typography(
    AppTypography? typography,
    String? fontFamily,
    List<String>? fontFamilyFallback,
  ) {
    final base = typography ?? const AppTypography();
    if (fontFamily == null && fontFamilyFallback == null) {
      return base;
    }
    return base.copyWith(latinFamily: fontFamily, fallback: fontFamilyFallback);
  }

  static ThemeData _base(
    AppPalette p,
    AppTypography typography,
    Locale? locale,
    AppShape shape,
    AppEffects? effectsOverride,
    AppInteractionStyle interaction,
  ) {
    final brightness = p.brightness;
    final isLight = brightness == Brightness.light;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.primaryContainer,
      onPrimaryContainer: p.onPrimaryContainer,
      secondary: p.secondary,
      onSecondary: p.onSecondary,
      secondaryContainer: p.surfaceSunken,
      onSecondaryContainer: p.textPrimary,
      error: p.danger.main,
      onError: p.danger.onMain,
      errorContainer: p.danger.container,
      onErrorContainer: p.danger.onContainer,
      surface: p.surface,
      onSurface: p.textPrimary,
      onSurfaceVariant: p.textSecondary,
      surfaceContainerLowest: p.background,
      surfaceContainerLow: p.surface,
      surfaceContainer: p.surface,
      surfaceContainerHigh: p.surfaceRaised,
      surfaceContainerHighest: p.surfaceSunken,
      outline: p.borderStrong,
      outlineVariant: p.border,
      shadow: Colors.black,
      scrim: p.scrim,
      inverseSurface: p.textPrimary,
      onInverseSurface: p.surface,
      inversePrimary: p.accent,
      surfaceTint: Colors.transparent,
    );

    final textTheme = typography.textTheme(
      color: p.textPrimary,
      locale: locale,
    );
    final styles = typography.styles(locale);
    final effects = effectsOverride ?? AppEffects.from(p);
    final feedback = interaction.resolve(defaultTargetPlatform);

    final buttonShape = RoundedRectangleBorder(
      borderRadius: shape.buttonRadius,
    );

    WidgetStateProperty<Color?> overlay(Color base) {
      return WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.pressed)) {
          return base.withValues(alpha: 0.16);
        }
        if (states.contains(WidgetState.focused)) {
          return base.withValues(alpha: 0.14);
        }
        if (states.contains(WidgetState.hovered)) {
          return base.withValues(alpha: 0.08);
        }
        return null;
      });
    }

    OutlineInputBorder fieldBorder(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: shape.inputRadius,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final sheetShape = RoundedRectangleBorder(borderRadius: shape.sheetRadius);

    final menuShape = RoundedRectangleBorder(
      borderRadius: shape.buttonRadius,
      side: BorderSide(color: p.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: typography.familyFor(locale),
      fontFamilyFallback: typography.fallbackFor(locale),
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      canvasColor: p.surface,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[
        p,
        effects,
        shape,
        typography,
        interaction,
      ],
      splashFactory: feedback.ripple ? null : NoSplash.splashFactory,
      splashColor: feedback.ripple ? null : Colors.transparent,
      highlightColor: p.accent.withValues(alpha: 0.06),
      hoverColor: p.accent.withValues(alpha: 0.06),
      focusColor: p.accent.withValues(alpha: 0.14),
      iconTheme: IconThemeData(color: p.textPrimary, size: AppSizes.iconMd),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: AppPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
        },
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: p.surface,
        elevation: 0,
        indicatorColor: p.primaryContainer,
        useIndicator: true,
        selectedIconTheme: IconThemeData(
          color: p.accent,
          size: AppSizes.iconMd,
        ),
        unselectedIconTheme: IconThemeData(
          color: p.textSecondary,
          size: AppSizes.iconMd,
        ),
        selectedLabelTextStyle: styles.labelMedium.copyWith(color: p.accent),
        unselectedLabelTextStyle: styles.labelMedium.copyWith(
          color: p.textSecondary,
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        scrimColor: p.scrim,
        elevation: 0,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: p.danger.main,
        textColor: p.danger.onMain,
        textStyle: styles.labelSmall,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          textStyle: WidgetStatePropertyAll<TextStyle>(styles.labelLarge),
          side: WidgetStatePropertyAll<BorderSide>(
            BorderSide(color: p.inputBorder),
          ),
          backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            return states.contains(WidgetState.selected)
                ? p.primaryContainer
                : Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            return states.contains(WidgetState.selected)
                ? p.onPrimaryContainer
                : p.textSecondary;
          }),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.accent,
        inactiveTrackColor: p.skeletonBase,
        thumbColor: p.accent,
        overlayColor: p.accent.withValues(alpha: 0.12),
        trackHeight: 4,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll<Color>(
          p.textTertiary.withValues(alpha: 0.45),
        ),
        radius: Radius.circular(shape.pill),
        thickness: const WidgetStatePropertyAll<double>(6),
      ),
      expansionTileTheme: ExpansionTileThemeData(
        iconColor: p.accent,
        collapsedIconColor: p.textSecondary,
        textColor: p.textPrimary,
        collapsedTextColor: p.textPrimary,
        shape: const Border(),
        collapsedShape: const Border(),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: p.surface,
        foregroundColor: p.textPrimary,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: isLight
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
        titleTextStyle: styles.titleLarge.copyWith(color: p.textPrimary),
        iconTheme: IconThemeData(color: p.textPrimary, size: AppSizes.iconMd),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        backgroundColor: p.surface,
        selectedItemColor: p.accent,
        unselectedItemColor: p.textTertiary,
        elevation: 0,
        showUnselectedLabels: false,
        showSelectedLabels: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        elevation: 0,
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
          final selected = states.contains(WidgetState.selected);
          return styles.labelSmall.copyWith(
            color: selected ? p.accent : p.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? p.accent : p.textSecondary,
            size: AppSizes.iconMd,
          );
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: p.accent,
        unselectedLabelColor: p.textSecondary,
        indicatorColor: p.accent,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: p.border,
        labelStyle: styles.labelLarge,
        unselectedLabelStyle: styles.labelLarge.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, AppSizes.controlMd),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: buttonShape,
          textStyle: styles.button,
          elevation: 0,
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          disabledBackgroundColor: p.surfaceSunken,
          disabledForegroundColor: p.textTertiary,
        ).copyWith(overlayColor: overlay(p.onPrimary)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, AppSizes.controlMd),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: buttonShape,
          textStyle: styles.button,
          elevation: 0,
          backgroundColor: p.primaryContainer,
          foregroundColor: p.onPrimaryContainer,
          disabledBackgroundColor: p.surfaceSunken,
          disabledForegroundColor: p.textTertiary,
        ).copyWith(overlayColor: overlay(p.onPrimaryContainer)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, AppSizes.controlMd),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: buttonShape,
          textStyle: styles.button,
          foregroundColor: p.textPrimary,
          disabledForegroundColor: p.textTertiary,
          side: BorderSide(color: p.inputBorder, width: AppSizes.borderThin),
        ).copyWith(overlayColor: overlay(p.accent)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, AppSizes.controlSm),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: buttonShape,
          textStyle: styles.button,
          foregroundColor: p.accent,
          disabledForegroundColor: p.textTertiary,
        ).copyWith(overlayColor: overlay(p.accent)),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: p.textSecondary,
          disabledForegroundColor: p.textTertiary,
        ).copyWith(overlayColor: overlay(p.accent)),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: shape.cardRadius,
          side: BorderSide(color: p.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: styles.headlineSmall.copyWith(color: p.textPrimary),
        contentTextStyle: styles.bodyMedium.copyWith(color: p.textSecondary),
        shape: RoundedRectangleBorder(
          borderRadius: shape.dialogRadius,
          side: BorderSide(color: p.border),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surfaceRaised,
        modalBackgroundColor: p.surfaceRaised,
        modalBarrierColor: p.scrim,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: p.borderStrong,
        dragHandleSize: const Size(40, 4),
        clipBehavior: Clip.antiAlias,
        shape: sheetShape,
        constraints: const BoxConstraints(maxWidth: AppSizes.sheetMaxWidth),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isLight ? p.textPrimary : p.surfaceRaised,
        contentTextStyle: styles.bodyMedium.copyWith(
          color: isLight ? p.surface : p.textPrimary,
        ),
        actionTextColor: isLight
            ? Color.lerp(p.primary, Colors.white, 0.65)
            : p.accent,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: shape.buttonRadius),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: p.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: shape.dialogRadius),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shape: menuShape,
        textStyle: styles.bodyMedium.copyWith(color: p.textPrimary),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: styles.bodyMedium.copyWith(color: p.textPrimary),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll<Color>(p.surfaceRaised),
          surfaceTintColor: const WidgetStatePropertyAll<Color>(
            Colors.transparent,
          ),
          elevation: const WidgetStatePropertyAll<double>(4),
          shape: WidgetStatePropertyAll<OutlinedBorder>(menuShape),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surfaceSunken,
        selectedColor: p.primaryContainer,
        disabledColor: p.surfaceSunken,
        side: BorderSide(color: p.border),
        labelStyle: styles.labelMedium.copyWith(color: p.textPrimary),
        shape: RoundedRectangleBorder(borderRadius: shape.pillRadius),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (!states.contains(WidgetState.selected)) {
            return p.textSecondary;
          }
          // on dark the computed onPrimary can land on near-black, which reads
          // as an off switch; a white knob on the light track is unambiguous.
          return isLight ? p.onPrimary : const Color(0xFFFFFFFF);
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
          return states.contains(WidgetState.selected)
              ? p.primary
              : p.surfaceSunken;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((states) {
          return states.contains(WidgetState.selected)
              ? Colors.transparent
              : p.inputBorder;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        checkColor: WidgetStatePropertyAll<Color>(p.onPrimary),
        fillColor: WidgetStateProperty.resolveWith<Color?>((states) {
          return states.contains(WidgetState.selected)
              ? p.primary
              : Colors.transparent;
        }),
        side: BorderSide(color: p.inputBorder, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: shape.checkRadius),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>((states) {
          return states.contains(WidgetState.selected)
              ? p.primary
              : p.inputBorder;
        }),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.accent,
        linearTrackColor: p.skeletonBase,
        linearMinHeight: 4,
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: AppDurations.slow,
        textStyle: styles.bodySmall.copyWith(color: p.surface),
        decoration: BoxDecoration(
          color: p.textPrimary,
          borderRadius: shape.smallRadius,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.textSecondary,
        textColor: p.textPrimary,
      ),
      dividerTheme: DividerThemeData(color: p.border, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WidgetStateColor.resolveWith((states) {
          return states.contains(WidgetState.disabled)
              ? p.surfaceSunken
              : p.surface;
        }),
        hoverColor: Color.alphaBlend(
          p.textPrimary.withValues(alpha: 0.03),
          p.surface,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: styles.bodyMedium.copyWith(color: p.textTertiary),
        labelStyle: styles.bodyMedium.copyWith(color: p.textSecondary),
        floatingLabelStyle: styles.labelMedium.copyWith(color: p.accent),
        helperStyle: styles.bodySmall.copyWith(color: p.textSecondary),
        errorStyle: styles.bodySmall.copyWith(color: p.danger.main),
        prefixIconColor: WidgetStateColor.resolveWith((states) {
          return states.contains(WidgetState.focused)
              ? p.accent
              : p.textSecondary;
        }),
        suffixIconColor: WidgetStateColor.resolveWith((states) {
          return states.contains(WidgetState.focused)
              ? p.accent
              : p.textSecondary;
        }),
        enabledBorder: fieldBorder(p.inputBorder, 1.5),
        disabledBorder: fieldBorder(p.border, 1),
        focusedBorder: fieldBorder(p.accent, 2),
        errorBorder: fieldBorder(p.danger.main, 1.5),
        focusedErrorBorder: fieldBorder(p.danger.main, 2),
      ),
    );
  }
}
