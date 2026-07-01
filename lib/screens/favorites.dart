import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final favs = state.favItems;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 130),
      children: [
        Text('Favoriler', style: serif(30)),
        const SizedBox(height: 2),
        Text('Birlikte beğendikleriniz', style: body(13, color: context.c.muted)),
        if (favs.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 90, 30, 0),
            child: Column(
              children: [
                const Icon(Icons.favorite_border, size: 52, color: Color(0xFFD8CFB6)),
                const SizedBox(height: 16),
                Text('Henüz favori yok', style: serif(21)),
                const SizedBox(height: 6),
                Text(
                  'Listenizden kalbe dokunarak beğendiğiniz ürünleri burada toplayın.',
                  textAlign: TextAlign.center,
                  style: body(13.5, color: context.c.muted, height: 1.5),
                ),
              ],
            ),
          )
        else ...[
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.82,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [for (final item in favs) _FavCard(item: item)],
          ),
        ],
      ],
    );
  }
}

class _FavCard extends StatelessWidget {
  final Product item;
  const _FavCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final cat = catOf(item.cat);
    return GestureDetector(
      onTap: () => state.openDetail(item.id),
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration:
            BoxDecoration(color: context.c.card, borderRadius: BorderRadius.circular(20), boxShadow: cardShadowOf(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(color: cat.tintFor(context), borderRadius: BorderRadius.circular(14)),
                    alignment: Alignment.center,
                    child: Text(item.initial, style: serif(40, color: cat.deepFor(context), height: 1)),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => state.toggleFav(item),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(color: context.c.card, shape: BoxShape.circle),
                        child: Icon(Icons.favorite, size: 16, color: context.c.heart),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(5, 8, 5, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 35,
                    child: Text(item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: body(13.5, weight: FontWeight.w600, height: 1.3)),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(fmtTl(item.price), style: body(13, color: context.c.sage, weight: FontWeight.w700)),
                      Text(item.cat, style: body(11, color: context.c.faint)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
