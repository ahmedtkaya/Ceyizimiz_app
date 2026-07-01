import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

void showAddSheet(BuildContext context) {
  final state = AppScope.of(context);
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.c.cream,
    barrierColor: const Color(0x593C4337),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => _AddSheet(state: state),
  );
}

class _AddSheet extends StatefulWidget {
  final AppState state;
  const _AddSheet({required this.state});

  @override
  State<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<_AddSheet> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _store = TextEditingController();
  final _note = TextEditingController();
  String _cat = 'Mutfak';
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _store.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    if (_name.text.trim().isEmpty) {
      widget.state.showToast('Lütfen ürün adı girin');
      return;
    }
    setState(() => _saving = true);
    final ok = await widget.state.addProduct(
      name: _name.text.trim(),
      price: int.tryParse(_price.text) ?? 0,
      store: _store.text.trim(),
      cat: _cat,
      note: _note.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(color: context.c.knobOff, borderRadius: BorderRadius.circular(999)),
              ),
            ),
            const SizedBox(height: 14),
            Text('Yeni ürün ekle', style: serif(25)),
            const SizedBox(height: 16),
            _label(context, 'Ürün adı'),
            const SizedBox(height: 6),
            TextField(controller: _name, style: body(15), decoration: fieldDecoration(context, 'örn. Kahve makinesi')),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label(context, 'Fiyat (₺)'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _price,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        style: body(15),
                        decoration: fieldDecoration(context, '0'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label(context, 'Mağaza'),
                      const SizedBox(height: 6),
                      TextField(controller: _store, style: body(15), decoration: fieldDecoration(context, 'örn. Karaca')),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _label(context, 'Kategori'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in kCats)
                  SelectChip(label: c.name, active: _cat == c.name, onTap: () => setState(() => _cat = c.name)),
              ],
            ),
            const SizedBox(height: 16),
            _label(context, 'Not (opsiyonel)'),
            const SizedBox(height: 6),
            TextField(
              controller: _note,
              maxLines: 2,
              style: body(15),
              decoration: fieldDecoration(context, 'örn. Krem rengi olan model'),
            ),
            const SizedBox(height: 22),
            GestureDetector(
              onTap: _submit,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: _saving ? context.c.sageSoft : context.c.sage,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: const [BoxShadow(color: Color(0x4D5E7857), blurRadius: 16, offset: Offset(0, 6))],
                ),
                alignment: Alignment.center,
                child: _saving
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: context.c.onSage),
                      )
                    : Text('Listeye Ekle', style: body(15, color: context.c.onSage, weight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String text) =>
      Text(text, style: body(12.5, color: context.c.muted, weight: FontWeight.w700));
}
