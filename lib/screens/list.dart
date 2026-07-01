import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'add_sheet.dart';

class ListScreen extends StatelessWidget {
  const ListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final items = state.filteredList;
    final chipNames = ['Tümü', ...kCats.map((c) => c.name)];
    return RefreshIndicator(
      onRefresh: state.refreshAll,
      color: context.c.sage,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 130),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Çeyiz Listesi', style: serif(30)),
                  const SizedBox(height: 2),
                  Text('${state.totalCount} ürün · ${state.remainCount} alınacak',
                      style: body(13, color: context.c.muted)),
                ],
              ),
              GestureDetector(
                onTap: () => showAddSheet(context),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: context.c.sage,
                    shape: BoxShape.circle,
                    boxShadow: const [BoxShadow(color: Color(0x595E7857), blurRadius: 16, offset: Offset(0, 6))],
                  ),
                  child: Icon(Icons.add, color: context.c.onSage, size: 22),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: chipNames.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) => SelectChip(
              label: chipNames[i],
              active: state.activeCat == chipNames[i],
              onTap: () => state.setActiveCat(chipNames[i]),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _content(context, state, items),
        ),
      ],
      ),
    );
  }

  Widget _content(BuildContext context, AppState state, List<Product> items) {
    if (state.loadingProducts && state.products.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 80),
        child: Center(child: CircularProgressIndicator(color: context.c.sage, strokeWidth: 2.5)),
      );
    }
    if (state.loadError != null && state.products.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Column(
          children: [
            Text(state.loadError!, textAlign: TextAlign.center, style: body(14, color: context.c.muted, height: 1.5)),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: state.loadProducts,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 11),
                decoration: BoxDecoration(color: context.c.sage, borderRadius: BorderRadius.circular(999)),
                child: Text('Tekrar dene', style: body(14, color: context.c.onSage, weight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      );
    }
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Column(
          children: [
            Icon(Icons.inventory_2_outlined, size: 38, color: context.c.faint),
            const SizedBox(height: 10),
            Text(
              state.activeCat == 'Tümü'
                  ? 'Henüz ürün eklemediniz.\nSağ üstteki + ile başlayın.'
                  : 'Bu kategoride ürün yok.',
              textAlign: TextAlign.center,
              style: body(14, color: context.c.muted, height: 1.5),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        for (final item in items) ...[
          _ItemRow(item: item),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _ItemRow extends StatelessWidget {
  final Product item;
  const _ItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final cat = catOf(item.cat);
    final byName = state.nameOf(item);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: context.c.card, borderRadius: BorderRadius.circular(18), boxShadow: cardShadowOf(context)),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => state.toggleDone(item),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: item.done ? context.c.sage : context.c.card,
                shape: BoxShape.circle,
                border: Border.all(color: item.done ? context.c.sage : context.c.checkIdle, width: 2),
              ),
              child: item.done ? Icon(Icons.check, size: 15, color: context.c.onSage) : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => state.openDetail(item.id),
              child: Row(
                children: [
                  CategoryTile(tint: cat.tintFor(context), deep: cat.deepFor(context), initial: item.initial, size: 52, radius: 14, fontSize: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: body(15,
                              weight: FontWeight.w600,
                              color: item.done ? context.c.doneText : context.c.text,
                              decoration: item.done ? TextDecoration.lineThrough : TextDecoration.none),
                        ),
                        const SizedBox(height: 3),
                        Text('${item.cat} · ${fmtTl(item.price)}', style: body(12.5, color: context.c.muted)),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Avatar(
                                initial: state.initialOf(byName, '?'),
                                isP1: state.isMine(item),
                                size: 16,
                                fontSize: 9),
                            const SizedBox(width: 5),
                            Text('$byName ekledi', style: body(11, color: context.c.faint, weight: FontWeight.w500)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: () => state.toggleFav(item),
            child: SizedBox(
              width: 36,
              height: 36,
              child: Icon(
                item.fav ? Icons.favorite : Icons.favorite_border,
                size: 21,
                color: item.fav ? context.c.heart : context.c.heartIdle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
