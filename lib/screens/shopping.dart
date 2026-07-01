import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 130),
      children: [
        Text('Satın Alım', style: serif(30)),
        const SizedBox(height: 2),
        Text('Alışveriş planınız', style: body(13, color: context.c.muted)),
        const SizedBox(height: 16),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${state.doneCount} / ${state.totalCount} tamamlandı',
                      style: body(14, weight: FontWeight.w700)),
                  Text.rich(TextSpan(
                    style: body(12.5, color: context.c.muted),
                    children: [
                      const TextSpan(text: 'Kalan: '),
                      TextSpan(
                          text: fmtTl(state.planSum),
                          style: body(12.5, color: context.c.sage, weight: FontWeight.w700)),
                    ],
                  )),
                ],
              ),
              const SizedBox(height: 10),
              ProgressTrack(value: state.progress, color: context.c.sage, height: 8),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _sectionLabel(context, 'ALINACAKLAR'),
        const SizedBox(height: 10),
        if (state.planItems.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('Alınacak ürün kalmadı.', style: body(13, color: context.c.faint)),
          ),
        for (final item in state.planItems) ...[
          _PlanRow(item: item),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 14),
        _sectionLabel(context, 'ALINANLAR'),
        const SizedBox(height: 10),
        if (state.doneItems.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('Henüz alınan ürün yok.', style: body(13, color: context.c.faint)),
          ),
        for (final item in state.doneItems) ...[
          _DoneRow(item: item),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _sectionLabel(BuildContext context, String text) =>
      Text(text, style: body(12.5, color: context.c.muted, weight: FontWeight.w700, letterSpacing: 0.75));
}

class _PlanRow extends StatelessWidget {
  final Product item;
  const _PlanRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: context.c.card, borderRadius: BorderRadius.circular(16), boxShadow: cardShadowOf(context)),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => state.toggleDone(item),
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: context.c.card,
                shape: BoxShape.circle,
                border: Border.all(color: context.c.checkIdle, width: 2),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => state.openDetail(item.id),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: body(14.5, weight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(item.store, style: body(12, color: context.c.muted)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(fmtTl(item.price), style: body(13.5, color: context.c.sage, weight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _DoneRow extends StatelessWidget {
  final Product item;
  const _DoneRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: context.c.doneCard, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => state.toggleDone(item),
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(color: context.c.sage, shape: BoxShape.circle),
              child: Icon(Icons.check, size: 14, color: context.c.onSage),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => state.openDetail(item.id),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: body(14.5,
                          weight: FontWeight.w600,
                          color: context.c.doneText,
                          decoration: TextDecoration.lineThrough)),
                  const SizedBox(height: 2),
                  Text(item.store, style: body(12, color: context.c.doneFaint)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(fmtTl(item.price), style: body(13.5, color: context.c.doneFaint, weight: FontWeight.w700)),
        ],
      ),
    );
  }
}
