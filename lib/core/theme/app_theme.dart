import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

/// アプリのアクセントカラー。純白・純黒・グレー・黒の細線のみで構成する
/// モノクロームなデザインのため、アクセントカラーは純黒とする。
const Color kAppAccentColor = Colors.black;

/// 補助テキスト・アイコンに使うグレー。
const Color kAppMutedGray = Color(0xFF757575);

/// ホバー時に使う、控えめで統一されたグレーのオーバーレイ色。
const Color kAppHoverColor = Color(0x0F000000);

/// 押下（splash/highlight）時に使う、ホバーよりわずかに濃いグレー。
const Color kAppPressedColor = Color(0x1F000000);

abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme.light(
      primary: kAppAccentColor,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: Colors.black,
      onSurfaceVariant: kAppMutedGray,
      // 「黒の細線」として使うため、通常のMaterial3デフォルト（グレー系）
      // ではなく黒そのものを使う。
      outline: Colors.black,
      outlineVariant: Colors.black,
      shadow: Colors.black,
      inverseSurface: Colors.black,
      onInverseSurface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: Colors.white,
      // ホバー・押下時の色をアプリ全体で灰色に統一する。
      hoverColor: kAppHoverColor,
      splashColor: kAppPressedColor,
      highlightColor: kAppHoverColor,
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      ),
    );
  }
}
