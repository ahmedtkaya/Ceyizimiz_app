import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return RefreshIndicator(
      onRefresh: state.refreshAll,
      color: context.c.sage,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 130),
        children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('HOŞ GELDİNİZ',
                      style: body(13, color: context.c.muted, weight: FontWeight.w600, letterSpacing: 0.52)),
                  const SizedBox(height: 2),
                  Text(state.coupleLabel,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: serif(32, height: 1.1)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 66,
              height: 38,
              child: Stack(
                children: [
                  Avatar(initial: state.p1Initial, isP1: true, borderColor: context.c.scaffoldBg, borderWidth: 2),
                  Positioned(
                    left: 28,
                    child: Avatar(initial: state.p2Initial, isP1: false, borderColor: context.c.scaffoldBg, borderWidth: 2),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _progressCard(context, state),
        const SizedBox(height: 26),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text('Kategoriler', style: serif(22))),
            GestureDetector(
              onTap: () => state.openCategory('Tümü'),
              child: Text('Tümünü gör', style: body(12.5, color: context.c.sageSoft, weight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.32,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [for (final cat in kCats) _categoryCard(context, state, cat)],
        ),
        const SizedBox(height: 26),
        Text('Son eklenenler', style: serif(22)),
        const SizedBox(height: 12),
        if (state.recentItems.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text('Henüz ürün eklemediniz.', style: body(13.5, color: context.c.muted)),
            ),
          )
        else
          SizedBox(
            height: 178,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: state.recentItems.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) => _recentCard(context, state, state.recentItems[i]),
            ),
          ),
      ],
      ),
    );
  }

  Widget _progressCard(BuildContext context, AppState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.c.sage,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Color(0x405E7857), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            height: 96,
            child: CustomPaint(
              painter: _RingPainter(state.progress, context.c.creamWarm),
              child: Center(
                child: Text('%${state.progressPct}', style: serif(26, color: context.c.onSage, height: 1)),
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Çeyiziniz hazırlanıyor', style: serif(21, color: context.c.onSage, height: 1.2)),
                const SizedBox(height: 6),
                Text('${state.doneCount} ürün alındı · ${state.remainCount} ürün kaldı',
                    style: body(13, color: const Color(0xBFFAF6EC), height: 1.5)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Flexible(child: _countPill(context, state.p1Initial, true, state.mineCount)),
                    const SizedBox(width: 6),
                    Flexible(child: _countPill(context, state.p2Initial, false, state.partnerCount)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _countPill(BuildContext context, String initial, bool isP1, int count) {
    return Container(
      padding: const EdgeInsets.fromLTRB(5, 4, 10, 4),
      decoration: BoxDecoration(color: const Color(0x24FAF6EC), borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Avatar(initial: initial, isP1: isP1, size: 18, fontSize: 10),
          const SizedBox(width: 5),
          Flexible(
            child: Text('$count ürün',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: body(11.5, color: context.c.onSage, weight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _categoryCard(BuildContext context, AppState state, CategoryDef cat) {
    final items = state.products.where((p) => p.cat == cat.name).toList();
    final done = items.where((p) => p.done).length;
    final pct = items.isEmpty ? 0.0 : done / items.length;
    return GestureDetector(
      onTap: () => state.openCategory(cat.name),
      child: SoftCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CategoryTile(
                tint: cat.tintFor(context),
                deep: cat.deepFor(context),
                initial: cat.name[0],
                size: 40,
                radius: 13,
                fontSize: 20),
            const Spacer(),
            Text(cat.name, style: body(14, weight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text('$done / ${items.length} alındı', style: body(12, color: context.c.muted)),
            const SizedBox(height: 9),
            ProgressTrack(value: pct, color: cat.deepFor(context), height: 5),
          ],
        ),
      ),
    );
  }

  Widget _recentCard(BuildContext context, AppState state, Product item) {
    final cat = catOf(item.cat);
    return GestureDetector(
      onTap: () => state.openDetail(item.id),
      child: Container(
        width: 132,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: context.c.card, borderRadius: BorderRadius.circular(18), boxShadow: cardShadowOf(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 92,
              width: double.infinity,
              decoration: BoxDecoration(color: cat.tintFor(context), borderRadius: BorderRadius.circular(12)),
              alignment: Alignment.center,
              child: Text(item.initial, style: serif(34, color: cat.deepFor(context), height: 1)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: Text(item.name,
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: body(13, weight: FontWeight.w600, height: 1.3)),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 2, 4, 4),
              child: Text(fmtTl(item.price), style: body(12.5, color: context.c.muted)),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color arcColor;
  _RingPainter(this.progress, this.arcColor);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.2
      ..color = const Color(0x33FAF6EC);
    canvas.drawCircle(center, radius, track);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.2
      ..strokeCap = StrokeCap.round
      ..color = arcColor;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -math.pi / 2, 2 * math.pi * progress, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.arcColor != arcColor;
}
