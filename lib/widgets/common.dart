import 'package:flutter/material.dart';

import '../theme.dart';

class Avatar extends StatelessWidget {
  final String initial;
  final bool isP1;
  final double size;
  final double fontSize;
  final Color? borderColor;
  final double borderWidth;
  final bool serifFont;

  const Avatar({
    super.key,
    required this.initial,
    required this.isP1,
    this.size = 38,
    this.fontSize = 15,
    this.borderColor,
    this.borderWidth = 0,
    this.serifFont = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isP1 ? context.c.p1Bg : context.c.p2Bg,
        shape: BoxShape.circle,
        border: borderColor != null ? Border.all(color: borderColor!, width: borderWidth) : null,
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: serifFont
            ? serif(fontSize, color: isP1 ? context.c.p1Fg : context.c.p2Fg, height: 1)
            : body(fontSize, color: isP1 ? context.c.p1Fg : context.c.p2Fg, weight: FontWeight.w700, height: 1),
      ),
    );
  }
}

class CategoryTile extends StatelessWidget {
  final Color tint;
  final Color deep;
  final String initial;
  final double size;
  final double radius;
  final double fontSize;

  const CategoryTile({
    super.key,
    required this.tint,
    required this.deep,
    required this.initial,
    required this.size,
    required this.radius,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(radius)),
      alignment: Alignment.center,
      child: Text(initial, style: serif(fontSize, color: deep, height: 1)),
    );
  }
}

class ProgressTrack extends StatelessWidget {
  final double value;
  final Color color;
  final Color? trackColor;
  final double height;

  const ProgressTrack({
    super.key,
    required this.value,
    required this.color,
    this.trackColor,
    this.height = 6,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Container(color: trackColor ?? context.c.track),
            FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;

  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
          color: color ?? context.c.card,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: cardShadowOf(context)),
      child: child,
    );
  }
}

class SelectChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const SelectChip({super.key, required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: active ? context.c.sage : context.c.card,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: active ? context.c.sage : context.c.border),
        ),
        child: Text(label,
            style: body(13, color: active ? context.c.onSage : context.c.chipText, weight: FontWeight.w600)),
      ),
    );
  }
}

class AppToast extends StatelessWidget {
  final String message;

  const AppToast({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    // Toast arka planı normalde koyu (AppColors.text); koyu temada bu ton
    // metinle karışacağından ayrı bir koyu çip rengi kullanılır.
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = dark ? const Color(0xFF3A3630) : context.c.text;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: Text(message, style: body(13.5, color: context.c.onSage, weight: FontWeight.w600)),
    );
  }
}

InputDecoration fieldDecoration(BuildContext context, String hint) => InputDecoration(
      hintText: hint,
      hintStyle: body(15, color: context.c.sand),
      filled: true,
      fillColor: context.c.fieldFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: context.c.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: context.c.sage),
      ),
    );
