import 'dart:async';

import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';

/// Profil ekranındaki düğün geri sayım kartı. Tarih yoksa tarih eklemeye
/// davet eder; tarih geldiğinde/geçtiğinde kutlama durumuna geçer.
class WeddingCountdown extends StatefulWidget {
  final DateTime? weddingDate;
  final VoidCallback onTap;

  const WeddingCountdown({super.key, required this.weddingDate, required this.onTap});

  @override
  State<WeddingCountdown> createState() => _WeddingCountdownState();
}

class _WeddingCountdownState extends State<WeddingCountdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(WeddingCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.weddingDate != widget.weddingDate) _syncTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  DateTime? get _weddingDay {
    final d = widget.weddingDate;
    return d == null ? null : DateTime(d.year, d.month, d.day);
  }

  void _syncTimer() {
    _timer?.cancel();
    _timer = null;
    final day = _weddingDay;
    if (day != null && DateTime.now().isBefore(day)) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() {});
        if (!DateTime.now().isBefore(day)) _syncTimer();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c.sage, c.sageDeep],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: cardShadowOf(context),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned(
                right: -26,
                top: -22,
                child: Icon(Icons.favorite, size: 130, color: c.onSage.withValues(alpha: 0.08)),
              ),
              Positioned(
                left: -14,
                bottom: -30,
                child: Icon(Icons.favorite, size: 90, color: c.onSage.withValues(alpha: 0.06)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                child: _content(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final day = _weddingDay;
    if (day == null) return _emptyState(context);

    final now = DateTime.now();
    if (!now.isBefore(day)) {
      final daysMarried = DateTime(now.year, now.month, now.day).difference(day).inDays;
      return _celebration(context, daysMarried);
    }

    final left = day.difference(now);
    final days = left.inDays;
    final hours = left.inHours % 24;
    final mins = left.inMinutes % 60;
    final secs = left.inSeconds % 60;
    final c = context.c;

    return Column(
      children: [
        _caption(context, 'DÜĞÜNE KALAN'),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('$days', style: serif(54, color: c.onSage, height: 1)),
            const SizedBox(width: 8),
            Text('gün', style: serif(24, color: c.onSage.withValues(alpha: 0.85), height: 1)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _unit(context, hours, 'SAAT'),
            const SizedBox(width: 8),
            _unit(context, mins, 'DAKİKA'),
            const SizedBox(width: 8),
            _unit(context, secs, 'SANİYE'),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today_outlined, size: 12, color: c.onSage.withValues(alpha: 0.8)),
            const SizedBox(width: 6),
            Text(fmtDateTr(widget.weddingDate!),
                style: body(12.5, color: c.onSage.withValues(alpha: 0.85), weight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  Widget _emptyState(BuildContext context) {
    final c = context.c;
    return Column(
      children: [
        Icon(Icons.favorite_border, size: 30, color: c.onSage.withValues(alpha: 0.9)),
        const SizedBox(height: 10),
        Text('Düğününüze ne kadar kaldı?', style: serif(22, color: c.onSage)),
        const SizedBox(height: 5),
        Text(
          'Tarihinizi ekleyin, birlikte gün sayalım.',
          style: body(12.5, color: c.onSage.withValues(alpha: 0.85)),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
          decoration: BoxDecoration(
            color: c.onSage.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: c.onSage.withValues(alpha: 0.35)),
          ),
          child: Text('Tarih ekle', style: body(13, color: c.onSage, weight: FontWeight.w700)),
        ),
      ],
    );
  }

  Widget _celebration(BuildContext context, int daysMarried) {
    final c = context.c;
    final isToday = daysMarried == 0;
    return Column(
      children: [
        _caption(context, isToday ? 'BÜYÜK GÜN' : 'MUTLULUKLAR'),
        const SizedBox(height: 8),
        Text('💍', style: TextStyle(fontSize: 30)),
        const SizedBox(height: 8),
        Text(
          isToday ? 'Bugün düğün gününüz!' : '$daysMarried gündür evlisiniz',
          style: serif(24, color: c.onSage),
        ),
        const SizedBox(height: 4),
        Text(fmtDateTr(widget.weddingDate!),
            style: body(12.5, color: c.onSage.withValues(alpha: 0.85), weight: FontWeight.w600)),
      ],
    );
  }

  Widget _caption(BuildContext context, String text) {
    return Text(text,
        style: body(11, color: context.c.onSage.withValues(alpha: 0.75), weight: FontWeight.w700, letterSpacing: 2.5));
  }

  Widget _unit(BuildContext context, int value, String label) {
    final c = context.c;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: c.onSage.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.onSage.withValues(alpha: 0.12)),
        ),
        child: Column(
          children: [
            Text(value.toString().padLeft(2, '0'), style: serif(21, color: c.onSage, height: 1)),
            const SizedBox(height: 3),
            Text(label,
                style: body(9.5, color: c.onSage.withValues(alpha: 0.75), weight: FontWeight.w700, letterSpacing: 1.2)),
          ],
        ),
      ),
    );
  }
}
