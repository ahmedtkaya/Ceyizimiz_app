import 'package:flutter/material.dart';

class AppColors {
  static const cream = Color(0xFFFAF6EC);
  static const creamWarm = Color(0xFFF3EBD3);
  static const text = Color(0xFF3C4337);
  static const sage = Color(0xFF5E7857);
  static const sageDeep = Color(0xFF4C6246);
  static const sageSoft = Color(0xFF7C9471);
  static const sageChipBg = Color(0xFFE7ECDB);
  static const muted = Color(0xFF9A927C);
  static const faint = Color(0xFFB0A88F);
  static const sand = Color(0xFFC9BFA4);
  static const track = Color(0xFFF1EBDC);
  static const border = Color(0xFFE7DFC9);
  static const heart = Color(0xFFC9705C);
  static const heartIdle = Color(0xFFBDB49B);
  static const doneText = Color(0xFFA39C86);
  static const doneFaint = Color(0xFFB8B09A);
  static const doneCard = Color(0xFFF4EFE2);
  static const onboarding = Color(0xFF66805C);
  static const p1Bg = Color(0xFFEAD3C6);
  static const p1Fg = Color(0xFFA06B52);
  static const p2Bg = Color(0xFFDCE4CB);
  static const p2Fg = Color(0xFF5E7857);
  static const chipText = Color(0xFF6B6F5E);
  static const checkIdle = Color(0xFFCFC6AC);
  static const divider = Color(0xFFF4EFE2);
  static const knobOff = Color(0xFFDED5BC);
  static const tabIdle = Color(0xFFB3AB92);
  static const tabBarBg = Color(0xE0FAF6EC);
  static const tabBarBorder = Color(0xFFEFE8D8);
  static const noteText = Color(0xFF5C634F);
  static const ctaCream = Color(0xFFF8F3E7);
  static const pendingBadgeBg = Color(0xFFF3E6C8);
  static const pendingBadgeFg = Color(0xFFA07E3D);
  static const warnBg = Color(0xFFF7E9DC);
  static const warnBorder = Color(0xFFE8C8AC);
  static const warnIcon = Color(0xFFBC6B3F);
  static const warnTitle = Color(0xFFA85C32);
}

TextStyle serif(double size, {Color color = AppColors.text, FontStyle? fontStyle, double height = 1.15}) =>
    TextStyle(fontFamily: 'Instrument Serif', fontSize: size, color: color, fontStyle: fontStyle, height: height);

TextStyle body(double size,
        {Color color = AppColors.text, FontWeight weight = FontWeight.w400, double? height, double? letterSpacing, TextDecoration? decoration}) =>
    TextStyle(
        fontFamily: 'Figtree',
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        decoration: decoration,
        decorationColor: color);

const kCardShadow = [BoxShadow(color: Color(0x0F60563C), blurRadius: 12, offset: Offset(0, 2))];

ThemeData buildTheme() => ThemeData(
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.sage),
      fontFamily: 'Figtree',
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
