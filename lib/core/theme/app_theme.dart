import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

/// アプリのアクセントカラー。純白・純黒・グレー・黒の細線のみで構成する
/// モノクロームなデザインのため、アクセントカラーは純黒とする。
const Color kAppAccentColor = Colors.black;

/// 補助テキスト・アイコンに使うグレー。
const Color kAppMutedGray = Color(0xFF757575);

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

    // ホバー時・押下時に使う、colorSchemeを基準にしたごく薄いオーバーレイ色。
    // Notion/Linear的な「主張しすぎない」質感を意図し、ホバーは4〜6%、
    // 押下（リップル）は8〜10%程度のopacityにとどめる（ハードコードした
    // 色コードではなくcolorScheme.primaryからの相対値にすることで、将来の
    // アクセントカラー変更にも追従できるようにしている）。
    final hoverOverlayColor = colorScheme.primary.withValues(alpha: 0.05);
    final pressedOverlayColor = colorScheme.primary.withValues(alpha: 0.09);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: Colors.white,
      // ホバー・押下時の色をアプリ全体でごく薄いグレーに統一する。
      // AppCard・AppIconButtonが使う素のInkWell/InkResponseは、自身に
      // hoverColor/splashColor/highlightColorが未指定の場合ここにフォール
      // バックするため、この2値を変更するだけで両者に反映される。
      hoverColor: hoverOverlayColor,
      highlightColor: hoverOverlayColor,
      splashColor: pressedOverlayColor,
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
      // TextButton（AppTextButton）はMaterial3のButtonStyleを使っており、
      // overlayColorを指定しない場合はforegroundColor（＝colorScheme.primary、
      // 本アプリでは純黒）に対して8〜10%のopacityを自動適用するデフォルト
      // 挙動になるため、hoverColor/splashColorへのフォールバックが効かず
      // 単独で色が濃く出ていた。ここで明示的に薄いopacityへ上書きする。
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.pressed)) {
              return pressedOverlayColor;
            }
            if (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused)) {
              return hoverOverlayColor;
            }
            return null;
          }),
        ),
      ),
    );
  }
}
