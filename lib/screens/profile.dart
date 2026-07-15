import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/api_client.dart';
import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/wedding_countdown.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 130),
      children: [
        Text('Profil', style: serif(30)),
        const SizedBox(height: 16),
        SoftCard(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          radius: 24,
          child: Column(
            children: [
              SizedBox(
                width: 110,
                height: 62,
                child: Stack(
                  children: [
                    Avatar(
                        initial: state.p1Initial,
                        isP1: true,
                        size: 62,
                        fontSize: 27,
                        serifFont: true,
                        borderColor: context.c.card,
                        borderWidth: 3),
                    Positioned(
                      left: 48,
                      child: Avatar(
                          initial: state.p2Initial,
                          isP1: false,
                          size: 62,
                          fontSize: 27,
                          serifFont: true,
                          borderColor: context.c.card,
                          borderWidth: 3),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(state.coupleLabel, style: serif(24)),
              const SizedBox(height: 3),
              Text(
                state.couple?.weddingDate != null
                    ? 'Düğün · ${fmtDateTr(state.couple!.weddingDate!)}'
                    : 'Düğün tarihinizi ekleyin',
                style: body(13, color: context.c.muted),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _stat(context, '${state.totalCount}', 'Toplam ürün', context.c.sage),
                  const SizedBox(width: 10),
                  _stat(context, '${state.doneCount}', 'Alındı', context.c.sage),
                  const SizedBox(width: 10),
                  _stat(context, '${state.favCount}', 'Favori', context.c.heart),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        WeddingCountdown(
          weddingDate: state.couple?.weddingDate,
          onTap: () => _pickWeddingDate(context, state),
        ),
        if (state.p2.isEmpty && state.couple != null) ...[
          const SizedBox(height: 14),
          _inviteHint(context, state),
        ],
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
              color: context.c.card, borderRadius: BorderRadius.circular(20), boxShadow: cardShadowOf(context)),
          child: Column(
            children: [
              _row(
                context,
                iconBg: context.c.sageChipBg,
                icon: Icon(Icons.ios_share, size: 16, color: context.c.sage),
                label: 'Listeyi paylaş',
                trailing: Icon(Icons.chevron_right, size: 18, color: context.c.sand),
                onTap: () => _shareInvite(state),
                divider: true,
              ),
              _row(
                context,
                iconBg: const Color(0xFFEFE3DC),
                icon: const Icon(Icons.calendar_today_outlined, size: 16, color: Color(0xFFA4705D)),
                label: 'Düğün tarihi',
                trailing: Text(
                  state.couple?.weddingDate != null ? fmtDateTr(state.couple!.weddingDate!) : 'Tarih ekleyin',
                  style: body(13, color: context.c.muted),
                ),
                onTap: () => _pickWeddingDate(context, state),
                divider: true,
              ),
              _row(
                context,
                iconBg: const Color(0xFFDFE5E3),
                icon: const Icon(Icons.notifications_none, size: 16, color: Color(0xFF5E837C)),
                label: 'Bildirimler',
                trailing: _switch(context, state.notif),
                onTap: state.toggleNotif,
                divider: true,
              ),
              _row(
                context,
                iconBg: context.c.sageChipBg,
                icon: Icon(Icons.dark_mode_outlined, size: 16, color: context.c.sage),
                label: 'Karanlık Mod',
                trailing: _switch(context, state.isDark),
                onTap: state.toggleDarkMode,
                divider: true,
              ),
              _row(
                context,
                iconBg: context.c.warnBg,
                icon: Icon(Icons.logout, size: 16, color: context.c.warnIcon),
                label: 'Çıkış yap',
                trailing: Icon(Icons.chevron_right, size: 18, color: context.c.sand),
                onTap: () => _confirmLogout(context, state),
                divider: true,
              ),
              _row(
                context,
                iconBg: const Color(0xFFF3DEDE),
                icon: const Icon(Icons.delete_outline, size: 16, color: Color(0xFFB3504A)),
                label: 'Hesabı sil',
                labelColor: const Color(0xFFB3504A),
                trailing: Icon(Icons.chevron_right, size: 18, color: context.c.sand),
                onTap: () => _confirmDeleteAccount(context, state),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Center(child: Text('Çeyizimiz v1.0', style: body(12, color: context.c.sand))),
      ],
    );
  }

  Widget _inviteHint(BuildContext context, AppState state) {
    return SoftCard(
      padding: const EdgeInsets.all(16),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Partnerinizi davet edin', style: body(14.5, weight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            'Partneriniz kayıt olurken bu davet kodunu girerse listenizi birlikte yönetirsiniz.',
            style: body(12.5, color: context.c.muted, height: 1.45),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: state.couple!.inviteCode));
              state.showToast('Davet kodu kopyalandı');
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                color: context.c.sageChipBg,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: context.c.border),
              ),
              alignment: Alignment.center,
              child: Text(state.couple!.inviteCode,
                  style: body(17, color: context.c.sageDeep, weight: FontWeight.w800, letterSpacing: 3)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _shareInvite(AppState state) async {
    final url = await state.createInviteUrl();
    if (url == null) return;
    await Clipboard.setData(ClipboardData(text: url));
    state.showToast('Davet bağlantısı kopyalandı');
  }

  Future<void> _pickWeddingDate(BuildContext context, AppState state) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: state.couple?.weddingDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) await state.setWeddingDate(picked);
  }

  Future<void> _confirmLogout(BuildContext context, AppState state) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.c.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text('Çıkış yap', style: serif(22)),
        content: Text('Hesabınızdan çıkış yapmak istiyor musunuz?', style: body(14.5, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Vazgeç', style: body(14, color: ctx.c.muted, weight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Çıkış yap', style: body(14, color: ctx.c.warnTitle, weight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await state.logout();
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context, AppState state) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DeleteAccountDialog(state: state),
    );
  }

  Widget _stat(BuildContext context, String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(color: context.c.scaffoldBg, borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            Text(value, style: serif(22, color: color, height: 1.1)),
            const SizedBox(height: 2),
            Text(label, style: body(11, color: context.c.muted, weight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context, {
    required Color iconBg,
    required Widget icon,
    required String label,
    required Widget trailing,
    VoidCallback? onTap,
    bool divider = false,
    Color? labelColor,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: divider
            ? BoxDecoration(border: Border(bottom: BorderSide(color: context.c.divider)))
            : null,
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(11)),
              child: Center(child: icon),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: body(14.5, weight: FontWeight.w600, color: labelColor))),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _switch(BuildContext context, bool on) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 46,
      height: 28,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: on ? context.c.sage : context.c.knobOff,
        borderRadius: BorderRadius.circular(999),
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 200),
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: context.c.knob,
            shape: BoxShape.circle,
            boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 1))],
          ),
        ),
      ),
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({required this.state});

  final AppState state;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _controller = TextEditingController();
  bool _deleting = false;
  String? _error;

  bool get _canDelete => _controller.text.trim().toLowerCase() == 'delete';

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() {
      _deleting = true;
      _error = null;
    });
    try {
      await widget.state.deleteAccount();
      // Silme başarılı: token'lar temizlendi, phase loggedOut oldu.
      // Login ekranının üstünde kalmaması için dialog kapatılır.
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        // Oturum zaten sonlanmış; forceLogout tetiklendi, dialog kapansın.
        Navigator.of(context).pop();
        return;
      }
      setState(() {
        _deleting = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const danger = Color(0xFFB3504A);
    return AlertDialog(
      backgroundColor: context.c.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text('Hesabını silmek üzeresin', style: serif(22)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bu işlem geri alınamaz. Hesabın kalıcı olarak silinecek ve uygulamadan çıkış yapılacak.',
            style: body(14.5, height: 1.5),
          ),
          if (widget.state.p2.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Eklediğin ürünler partnerinin listesinde kalmaya devam edecek.',
              style: body(13, color: context.c.muted, height: 1.5),
            ),
          ],
          const SizedBox(height: 14),
          Text.rich(
            TextSpan(
              style: body(13.5, color: context.c.muted, height: 1.5),
              children: [
                const TextSpan(text: 'Devam etmek için aşağıya '),
                TextSpan(text: 'delete', style: body(13.5, weight: FontWeight.w800, color: danger)),
                const TextSpan(text: ' yaz.'),
              ],
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _controller,
            enabled: !_deleting,
            autocorrect: false,
            enableSuggestions: false,
            autofocus: true,
            style: body(15, weight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: 'delete',
              hintStyle: body(15, color: context.c.sand),
              filled: true,
              fillColor: context.c.scaffoldBg,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: body(13, color: danger, height: 1.4)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _deleting ? null : () => Navigator.of(context).pop(),
          child: Text('Vazgeç', style: body(14, color: context.c.muted, weight: FontWeight.w700)),
        ),
        TextButton(
          onPressed: _canDelete && !_deleting ? _delete : null,
          child: _deleting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: danger),
                )
              : Text(
                  'Sil',
                  style: body(14,
                      color: _canDelete ? danger : context.c.sand, weight: FontWeight.w700),
                ),
        ),
      ],
    );
  }
}
