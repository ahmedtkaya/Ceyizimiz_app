import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  bool _editing = false;
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 130),
      children: [
        Text('Bütçe', style: serif(30)),
        const SizedBox(height: 2),
        Text('Harcamalarınızı birlikte takip edin', style: body(13, color: context.c.muted)),
        const SizedBox(height: 16),
        _budgetCard(state),
        const SizedBox(height: 12),
        _planCard(state),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _spenderCard(state, isP1: true)),
            const SizedBox(width: 10),
            Expanded(child: _spenderCard(state, isP1: false)),
          ],
        ),
        const SizedBox(height: 24),
        Text('Kategori dağılımı', style: serif(22)),
        const SizedBox(height: 12),
        for (final cat in kCats) ...[
          _categoryRow(state, cat),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _budgetCard(AppState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.c.sage,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Color(0x405E7857), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('TOPLAM BÜTÇE',
                  style: body(11.5, color: const Color(0xB3FAF6EC), weight: FontWeight.w700, letterSpacing: 0.92)),
              GestureDetector(
                onTap: () => setState(() {
                  _editing = !_editing;
                  _controller.text = state.budget.toString();
                }),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(color: Color(0x26FAF6EC), shape: BoxShape.circle),
                  child: Icon(Icons.edit_outlined, size: 14, color: context.c.onSage),
                ),
              ),
            ],
          ),
          if (_editing) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: body(16, weight: FontWeight.w700),
                    decoration: InputDecoration(
                      hintText: 'örn. 250000',
                      hintStyle: body(16, color: context.c.sand, weight: FontWeight.w700),
                      filled: true,
                      fillColor: const Color(0xF2FAF6EC),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () async {
                    final v = int.tryParse(_controller.text);
                    if (v == null || v == 0) {
                      state.showToast('Geçerli bir tutar girin');
                      return;
                    }
                    final ok = await state.setBudget(v);
                    if (ok && mounted) setState(() => _editing = false);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                    decoration: BoxDecoration(color: context.c.onSage, borderRadius: BorderRadius.circular(13)),
                    child: Text('Kaydet', style: body(14, color: context.c.sageDeep, weight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 6),
            Text(fmtTl(state.budget), style: serif(38, color: context.c.onSage, height: 1)),
          ],
          const SizedBox(height: 16),
          ProgressTrack(
              value: state.budgetUsed, color: context.c.creamWarm, trackColor: const Color(0x33FAF6EC), height: 8),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statText('Harcanan ', fmtTl(state.spent)),
              _statText('Kalan ', fmtTl((state.budget - state.spent).clamp(0, state.budget))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statText(String label, String value) {
    return Text.rich(TextSpan(
      style: body(12.5, color: const Color(0xBFFAF6EC)),
      children: [
        TextSpan(text: label),
        TextSpan(text: value, style: body(12.5, color: context.c.onSage, weight: FontWeight.w700)),
      ],
    ));
  }

  Widget _planCard(AppState state) {
    final over = state.overBudget;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: over ? context.c.warnBg : context.c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: over ? context.c.warnBorder : context.c.card),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 20, color: over ? context.c.warnIcon : context.c.sageSoft),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  over
                      ? 'Planlanan toplam bütçeyi ${fmtTl(state.projected - state.budget)} aşıyor'
                      : 'Planlanan toplam bütçenin içinde',
                  style: body(13.5,
                      weight: FontWeight.w700, color: over ? context.c.warnTitle : context.c.text),
                ),
                const SizedBox(height: 2),
                Text.rich(TextSpan(
                  style: body(12.5, color: context.c.muted, height: 1.45),
                  children: [
                    const TextSpan(text: 'Listenizin tamamı (alınanlar + alınacaklar) '),
                    TextSpan(
                        text: fmtTl(state.projected),
                        style: body(12.5, color: context.c.muted, weight: FontWeight.w700, height: 1.45)),
                    const TextSpan(text: ' tutuyor.'),
                  ],
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _spenderCard(AppState state, {required bool isP1}) {
    final name = isP1
        ? (state.p1.isEmpty ? 'Siz' : state.p1)
        : (state.p2.isEmpty ? 'Partneriniz' : state.p2);
    final spent = isP1 ? state.spentByMe : state.spentByPartner;
    return SoftCard(
      padding: const EdgeInsets.all(14),
      radius: 18,
      child: Row(
        children: [
          Avatar(initial: isP1 ? state.p1Initial : state.p2Initial, isP1: isP1, size: 32, fontSize: 13),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$name harcadı',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: body(11, color: context.c.muted, weight: FontWeight.w600)),
                const SizedBox(height: 1),
                Text(fmtTl(spent), style: body(15, weight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryRow(AppState state, CategoryDef cat) {
    final items = state.products.where((p) => p.cat == cat.name).toList();
    final total = items.fold(0, (a, p) => a + p.price);
    final spent = items.where((p) => p.done).fold(0, (a, p) => a + p.price);
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      radius: 18,
      child: Column(
        children: [
          Row(
            children: [
              CategoryTile(tint: cat.tintFor(context), deep: cat.deepFor(context), initial: cat.name[0], size: 32, radius: 10, fontSize: 16),
              const SizedBox(width: 10),
              Expanded(child: Text(cat.name, style: body(14, weight: FontWeight.w700))),
              Text.rich(TextSpan(
                style: body(12.5, color: context.c.muted),
                children: [
                  TextSpan(text: fmtTl(spent), style: body(12.5, weight: FontWeight.w700)),
                  TextSpan(text: ' / ${fmtTl(total)}'),
                ],
              )),
            ],
          ),
          const SizedBox(height: 11),
          ProgressTrack(value: total == 0 ? 0 : spent / total, color: cat.deepFor(context), height: 6),
        ],
      ),
    );
  }
}
