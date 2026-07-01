import 'package:flutter/material.dart';

/// Açık tema sabitleri. **Widget kodunda doğrudan kullanmayın** — `context.c`
/// üzerinden temaya duyarlı palete (AppPalette) erişin. Bu sınıf yalnızca açık
/// paletin kaynağı ve `const` bağlamlar için tutulur.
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

/// Temaya duyarlı renk paleti. Açık/koyu için iki örnek ThemeData'ya
/// `extensions` olarak kaydedilir; widget'lar `context.c.<token>` ile okur.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  // Zemin / yüzeyler (yeni anlamsal token'lar)
  final Color scaffoldBg; // sayfa arka planı (eski AppColors.cream)
  final Color card; // eski Colors.white kart yüzeyi
  final Color fieldFill; // eski Colors.white girdi dolgusu
  final Color knob; // switch topu / daire buton dolgusu
  final Color onSage; // yeşil (sage) yüzeyler üzerindeki metin/ikon rengi

  // Mevcut token'lar (AppColors ile aynı isimler)
  final Color cream;
  final Color creamWarm;
  final Color text;
  final Color sage;
  final Color sageDeep;
  final Color sageSoft;
  final Color sageChipBg;
  final Color muted;
  final Color faint;
  final Color sand;
  final Color track;
  final Color border;
  final Color heart;
  final Color heartIdle;
  final Color doneText;
  final Color doneFaint;
  final Color doneCard;
  final Color onboarding;
  final Color p1Bg;
  final Color p1Fg;
  final Color p2Bg;
  final Color p2Fg;
  final Color chipText;
  final Color checkIdle;
  final Color divider;
  final Color knobOff;
  final Color tabIdle;
  final Color tabBarBg;
  final Color tabBarBorder;
  final Color noteText;
  final Color ctaCream;
  final Color pendingBadgeBg;
  final Color pendingBadgeFg;
  final Color warnBg;
  final Color warnBorder;
  final Color warnIcon;
  final Color warnTitle;

  const AppPalette({
    required this.scaffoldBg,
    required this.card,
    required this.fieldFill,
    required this.knob,
    required this.onSage,
    required this.cream,
    required this.creamWarm,
    required this.text,
    required this.sage,
    required this.sageDeep,
    required this.sageSoft,
    required this.sageChipBg,
    required this.muted,
    required this.faint,
    required this.sand,
    required this.track,
    required this.border,
    required this.heart,
    required this.heartIdle,
    required this.doneText,
    required this.doneFaint,
    required this.doneCard,
    required this.onboarding,
    required this.p1Bg,
    required this.p1Fg,
    required this.p2Bg,
    required this.p2Fg,
    required this.chipText,
    required this.checkIdle,
    required this.divider,
    required this.knobOff,
    required this.tabIdle,
    required this.tabBarBg,
    required this.tabBarBorder,
    required this.noteText,
    required this.ctaCream,
    required this.pendingBadgeBg,
    required this.pendingBadgeFg,
    required this.warnBg,
    required this.warnBorder,
    required this.warnIcon,
    required this.warnTitle,
  });

  @override
  AppPalette copyWith({
    Color? scaffoldBg,
    Color? card,
    Color? fieldFill,
    Color? knob,
    Color? onSage,
    Color? cream,
    Color? creamWarm,
    Color? text,
    Color? sage,
    Color? sageDeep,
    Color? sageSoft,
    Color? sageChipBg,
    Color? muted,
    Color? faint,
    Color? sand,
    Color? track,
    Color? border,
    Color? heart,
    Color? heartIdle,
    Color? doneText,
    Color? doneFaint,
    Color? doneCard,
    Color? onboarding,
    Color? p1Bg,
    Color? p1Fg,
    Color? p2Bg,
    Color? p2Fg,
    Color? chipText,
    Color? checkIdle,
    Color? divider,
    Color? knobOff,
    Color? tabIdle,
    Color? tabBarBg,
    Color? tabBarBorder,
    Color? noteText,
    Color? ctaCream,
    Color? pendingBadgeBg,
    Color? pendingBadgeFg,
    Color? warnBg,
    Color? warnBorder,
    Color? warnIcon,
    Color? warnTitle,
  }) {
    return AppPalette(
      scaffoldBg: scaffoldBg ?? this.scaffoldBg,
      card: card ?? this.card,
      fieldFill: fieldFill ?? this.fieldFill,
      knob: knob ?? this.knob,
      onSage: onSage ?? this.onSage,
      cream: cream ?? this.cream,
      creamWarm: creamWarm ?? this.creamWarm,
      text: text ?? this.text,
      sage: sage ?? this.sage,
      sageDeep: sageDeep ?? this.sageDeep,
      sageSoft: sageSoft ?? this.sageSoft,
      sageChipBg: sageChipBg ?? this.sageChipBg,
      muted: muted ?? this.muted,
      faint: faint ?? this.faint,
      sand: sand ?? this.sand,
      track: track ?? this.track,
      border: border ?? this.border,
      heart: heart ?? this.heart,
      heartIdle: heartIdle ?? this.heartIdle,
      doneText: doneText ?? this.doneText,
      doneFaint: doneFaint ?? this.doneFaint,
      doneCard: doneCard ?? this.doneCard,
      onboarding: onboarding ?? this.onboarding,
      p1Bg: p1Bg ?? this.p1Bg,
      p1Fg: p1Fg ?? this.p1Fg,
      p2Bg: p2Bg ?? this.p2Bg,
      p2Fg: p2Fg ?? this.p2Fg,
      chipText: chipText ?? this.chipText,
      checkIdle: checkIdle ?? this.checkIdle,
      divider: divider ?? this.divider,
      knobOff: knobOff ?? this.knobOff,
      tabIdle: tabIdle ?? this.tabIdle,
      tabBarBg: tabBarBg ?? this.tabBarBg,
      tabBarBorder: tabBarBorder ?? this.tabBarBorder,
      noteText: noteText ?? this.noteText,
      ctaCream: ctaCream ?? this.ctaCream,
      pendingBadgeBg: pendingBadgeBg ?? this.pendingBadgeBg,
      pendingBadgeFg: pendingBadgeFg ?? this.pendingBadgeFg,
      warnBg: warnBg ?? this.warnBg,
      warnBorder: warnBorder ?? this.warnBorder,
      warnIcon: warnIcon ?? this.warnIcon,
      warnTitle: warnTitle ?? this.warnTitle,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t)!,
      card: Color.lerp(card, other.card, t)!,
      fieldFill: Color.lerp(fieldFill, other.fieldFill, t)!,
      knob: Color.lerp(knob, other.knob, t)!,
      onSage: Color.lerp(onSage, other.onSage, t)!,
      cream: Color.lerp(cream, other.cream, t)!,
      creamWarm: Color.lerp(creamWarm, other.creamWarm, t)!,
      text: Color.lerp(text, other.text, t)!,
      sage: Color.lerp(sage, other.sage, t)!,
      sageDeep: Color.lerp(sageDeep, other.sageDeep, t)!,
      sageSoft: Color.lerp(sageSoft, other.sageSoft, t)!,
      sageChipBg: Color.lerp(sageChipBg, other.sageChipBg, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      faint: Color.lerp(faint, other.faint, t)!,
      sand: Color.lerp(sand, other.sand, t)!,
      track: Color.lerp(track, other.track, t)!,
      border: Color.lerp(border, other.border, t)!,
      heart: Color.lerp(heart, other.heart, t)!,
      heartIdle: Color.lerp(heartIdle, other.heartIdle, t)!,
      doneText: Color.lerp(doneText, other.doneText, t)!,
      doneFaint: Color.lerp(doneFaint, other.doneFaint, t)!,
      doneCard: Color.lerp(doneCard, other.doneCard, t)!,
      onboarding: Color.lerp(onboarding, other.onboarding, t)!,
      p1Bg: Color.lerp(p1Bg, other.p1Bg, t)!,
      p1Fg: Color.lerp(p1Fg, other.p1Fg, t)!,
      p2Bg: Color.lerp(p2Bg, other.p2Bg, t)!,
      p2Fg: Color.lerp(p2Fg, other.p2Fg, t)!,
      chipText: Color.lerp(chipText, other.chipText, t)!,
      checkIdle: Color.lerp(checkIdle, other.checkIdle, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      knobOff: Color.lerp(knobOff, other.knobOff, t)!,
      tabIdle: Color.lerp(tabIdle, other.tabIdle, t)!,
      tabBarBg: Color.lerp(tabBarBg, other.tabBarBg, t)!,
      tabBarBorder: Color.lerp(tabBarBorder, other.tabBarBorder, t)!,
      noteText: Color.lerp(noteText, other.noteText, t)!,
      ctaCream: Color.lerp(ctaCream, other.ctaCream, t)!,
      pendingBadgeBg: Color.lerp(pendingBadgeBg, other.pendingBadgeBg, t)!,
      pendingBadgeFg: Color.lerp(pendingBadgeFg, other.pendingBadgeFg, t)!,
      warnBg: Color.lerp(warnBg, other.warnBg, t)!,
      warnBorder: Color.lerp(warnBorder, other.warnBorder, t)!,
      warnIcon: Color.lerp(warnIcon, other.warnIcon, t)!,
      warnTitle: Color.lerp(warnTitle, other.warnTitle, t)!,
    );
  }
}

/// Widget'lardan temaya duyarlı palete kısa erişim: `context.c.sage`.
extension AppPaletteX on BuildContext {
  AppPalette get c => Theme.of(this).extension<AppPalette>()!;
}

const _lightPalette = AppPalette(
  scaffoldBg: AppColors.cream,
  card: Colors.white,
  fieldFill: Colors.white,
  knob: Colors.white,
  onSage: AppColors.cream,
  cream: AppColors.cream,
  creamWarm: AppColors.creamWarm,
  text: AppColors.text,
  sage: AppColors.sage,
  sageDeep: AppColors.sageDeep,
  sageSoft: AppColors.sageSoft,
  sageChipBg: AppColors.sageChipBg,
  muted: AppColors.muted,
  faint: AppColors.faint,
  sand: AppColors.sand,
  track: AppColors.track,
  border: AppColors.border,
  heart: AppColors.heart,
  heartIdle: AppColors.heartIdle,
  doneText: AppColors.doneText,
  doneFaint: AppColors.doneFaint,
  doneCard: AppColors.doneCard,
  onboarding: AppColors.onboarding,
  p1Bg: AppColors.p1Bg,
  p1Fg: AppColors.p1Fg,
  p2Bg: AppColors.p2Bg,
  p2Fg: AppColors.p2Fg,
  chipText: AppColors.chipText,
  checkIdle: AppColors.checkIdle,
  divider: AppColors.divider,
  knobOff: AppColors.knobOff,
  tabIdle: AppColors.tabIdle,
  tabBarBg: AppColors.tabBarBg,
  tabBarBorder: AppColors.tabBarBorder,
  noteText: AppColors.noteText,
  ctaCream: AppColors.ctaCream,
  pendingBadgeBg: AppColors.pendingBadgeBg,
  pendingBadgeFg: AppColors.pendingBadgeFg,
  warnBg: AppColors.warnBg,
  warnBorder: AppColors.warnBorder,
  warnIcon: AppColors.warnIcon,
  warnTitle: AppColors.warnTitle,
);

const _darkPalette = AppPalette(
  scaffoldBg: Color(0xFF1C1A16),
  card: Color(0xFF262320),
  fieldFill: Color(0xFF302C27),
  knob: Color(0xFFEDE6D6),
  onSage: Color(0xFFFAF6EC),
  cream: Color(0xFF262320),
  creamWarm: Color(0xFFE7DCC2),
  text: Color(0xFFEDE6D6),
  sage: Color(0xFF7C9471),
  sageDeep: Color(0xFF6E8A64),
  sageSoft: Color(0xFF93AA88),
  sageChipBg: Color(0xFF33392E),
  muted: Color(0xFFA79E86),
  faint: Color(0xFF8A8371),
  sand: Color(0xFF6E6656),
  track: Color(0xFF39342D),
  border: Color(0xFF3A362E),
  heart: Color(0xFFD98675),
  heartIdle: Color(0xFF6E6656),
  doneText: Color(0xFF7E7767),
  doneFaint: Color(0xFF6E6858),
  doneCard: Color(0xFF211E1A),
  onboarding: Color(0xFF3B4A35),
  p1Bg: Color(0xFF4A3A32),
  p1Fg: Color(0xFFD8A88F),
  p2Bg: Color(0xFF3B4636),
  p2Fg: Color(0xFFA9C09C),
  chipText: Color(0xFFCFC9B6),
  checkIdle: Color(0xFF56503F),
  divider: Color(0xFF322E27),
  knobOff: Color(0xFF474133),
  tabIdle: Color(0xFF7C7563),
  tabBarBg: Color(0xE01F1C18),
  tabBarBorder: Color(0xFF322E27),
  noteText: Color(0xFFB9C0AB),
  ctaCream: Color(0xFFEDE6D6),
  pendingBadgeBg: Color(0xFF3E3626),
  pendingBadgeFg: Color(0xFFCBA968),
  warnBg: Color(0xFF3A2A20),
  warnBorder: Color(0xFF5A4230),
  warnIcon: Color(0xFFD98A5C),
  warnTitle: Color(0xFFD9895E),
);

TextStyle serif(double size, {Color? color, FontStyle? fontStyle, double height = 1.15}) =>
    TextStyle(fontFamily: 'Instrument Serif', fontSize: size, color: color, fontStyle: fontStyle, height: height);

TextStyle body(double size,
        {Color? color, FontWeight weight = FontWeight.w400, double? height, double? letterSpacing, TextDecoration? decoration}) =>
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
const kCardShadowDark = [BoxShadow(color: Color(0x40000000), blurRadius: 12, offset: Offset(0, 2))];

/// Yüzeyin parlaklığına göre uygun kart gölgesini verir.
List<BoxShadow> cardShadowOf(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? kCardShadowDark : kCardShadow;

TextTheme _textThemeWith(Color c) => Typography.material2021().black.apply(bodyColor: c, displayColor: c);

ThemeData buildTheme() => ThemeData(
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.sage),
      fontFamily: 'Figtree',
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textTheme: _textThemeWith(AppColors.text),
      extensions: const [_lightPalette],
    );

ThemeData buildDarkTheme() => ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF1C1A16),
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.sage, brightness: Brightness.dark),
      fontFamily: 'Figtree',
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textTheme: _textThemeWith(const Color(0xFFEDE6D6)),
      extensions: const [_darkPalette],
    );
