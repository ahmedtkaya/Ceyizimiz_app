import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class DetailScreen extends StatelessWidget {
  final Product item;
  const DetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final cat = catOf(item.cat);
    final byName = state.nameOf(item);
    return Container(
      color: context.c.cream,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _circleButton(
                  context,
                  onTap: state.closeDetail,
                  child: Icon(Icons.arrow_back_ios_new, size: 18, color: context.c.text),
                ),
                Row(
                  children: [
                    _circleButton(
                      context,
                      onTap: () => _confirmDelete(context, state),
                      child: Icon(Icons.delete_outline, size: 19, color: context.c.warnIcon),
                    ),
                    const SizedBox(width: 10),
                    _circleButton(
                      context,
                      onTap: () => state.toggleFav(item),
                      child: Icon(item.fav ? Icons.favorite : Icons.favorite_border,
                          size: 19, color: item.fav ? context.c.heart : context.c.heartIdle),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 230,
              decoration: BoxDecoration(color: cat.tintFor(context), borderRadius: BorderRadius.circular(26)),
              alignment: Alignment.center,
              child: Text(item.initial, style: serif(86, color: cat.deepFor(context), height: 1)),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _badge(context, item.cat, context.c.sageChipBg, context.c.sage),
                const SizedBox(width: 8),
                _badge(
                  context,
                  item.done ? 'Alındı' : 'Alınacak',
                  item.done ? context.c.sage : context.c.pendingBadgeBg,
                  item.done ? context.c.onSage : context.c.pendingBadgeFg,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(item.name, style: serif(30, height: 1.15)),
            const SizedBox(height: 8),
            Text(fmtTl(item.price), style: body(22, color: context.c.sage, weight: FontWeight.w800)),
            const SizedBox(height: 14),
            Row(
              children: [
                Avatar(initial: state.initialOf(byName, '?'), isP1: state.isMine(item), size: 26, fontSize: 12),
                const SizedBox(width: 8),
                Text.rich(TextSpan(
                  style: body(13.5, color: context.c.muted),
                  children: [
                    TextSpan(text: byName, style: body(13.5, weight: FontWeight.w700)),
                    const TextSpan(text: ' listeye ekledi'),
                  ],
                )),
              ],
            ),
            const SizedBox(height: 18),
            SoftCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              radius: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Mağaza', style: body(13.5, color: context.c.muted)),
                        Text(item.store, style: body(13.5, weight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  if (item.note.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Divider(color: context.c.divider, height: 1),
                    const SizedBox(height: 12),
                    Text('NOT',
                        style: body(11.5, color: context.c.muted, weight: FontWeight.w700, letterSpacing: 0.58)),
                    const SizedBox(height: 5),
                    Text('"${item.note}"',
                        style: body(14, color: context.c.noteText, height: 1.55)
                            .copyWith(fontStyle: FontStyle.italic)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),
            GestureDetector(
              onTap: () => state.toggleDone(item),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: item.done ? context.c.card : context.c.sage,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: context.c.sage, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text(
                  item.done ? 'Alınacak olarak işaretle' : 'Alındı olarak işaretle',
                  style: body(15,
                      color: item.done ? context.c.sage : context.c.onSage, weight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, AppState state) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.c.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text('Ürünü sil', style: serif(22)),
        content: Text('"${item.name}" listeden kalıcı olarak silinsin mi?',
            style: body(14.5, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Vazgeç', style: body(14, color: context.c.muted, weight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Sil', style: body(14, color: context.c.warnTitle, weight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await state.deleteProduct(item);
    }
  }

  Widget _circleButton(BuildContext context, {required VoidCallback onTap, required Widget child}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: context.c.card,
          shape: BoxShape.circle,
          boxShadow: const [BoxShadow(color: Color(0x1A60563C), blurRadius: 10, offset: Offset(0, 2))],
        ),
        child: Center(child: child),
      ),
    );
  }

  Widget _badge(BuildContext context, String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: body(11.5, color: fg, weight: FontWeight.w700, letterSpacing: 0.46)),
    );
  }
}
