import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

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
                        borderColor: Colors.white,
                        borderWidth: 3),
                    Positioned(
                      left: 48,
                      child: Avatar(
                          initial: state.p2Initial,
                          isP1: false,
                          size: 62,
                          fontSize: 27,
                          serifFont: true,
                          borderColor: Colors.white,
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
                style: body(13, color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _stat('${state.totalCount}', 'Toplam ürün', AppColors.sage),
                  const SizedBox(width: 10),
                  _stat('${state.doneCount}', 'Alındı', AppColors.sage),
                  const SizedBox(width: 10),
                  _stat('${state.favCount}', 'Favori', AppColors.heart),
                ],
              ),
            ],
          ),
        ),
        if (state.p2.isEmpty && state.couple != null) ...[
          const SizedBox(height: 14),
          _inviteHint(state),
        ],
        const SizedBox(height: 14),
        Container(
          decoration:
              BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: kCardShadow),
          child: Column(
            children: [
              _row(
                iconBg: AppColors.sageChipBg,
                icon: const Icon(Icons.ios_share, size: 16, color: AppColors.sage),
                label: 'Listeyi paylaş',
                trailing: const Icon(Icons.chevron_right, size: 18, color: AppColors.sand),
                onTap: () => _shareInvite(state),
                divider: true,
              ),
              _row(
                iconBg: const Color(0xFFEFE3DC),
                icon: const Icon(Icons.calendar_today_outlined, size: 16, color: Color(0xFFA4705D)),
                label: 'Düğün tarihi',
                trailing: Text(
                  state.couple?.weddingDate != null ? fmtDateTr(state.couple!.weddingDate!) : 'Tarih ekleyin',
                  style: body(13, color: AppColors.muted),
                ),
                onTap: () => _pickWeddingDate(context, state),
                divider: true,
              ),
              _row(
                iconBg: const Color(0xFFDFE5E3),
                icon: const Icon(Icons.notifications_none, size: 16, color: Color(0xFF5E837C)),
                label: 'Bildirimler',
                trailing: _switch(state.notif),
                onTap: state.toggleNotif,
                divider: true,
              ),
              _row(
                iconBg: AppColors.warnBg,
                icon: const Icon(Icons.logout, size: 16, color: AppColors.warnIcon),
                label: 'Çıkış yap',
                trailing: const Icon(Icons.chevron_right, size: 18, color: AppColors.sand),
                onTap: () => _confirmLogout(context, state),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Center(child: Text('Çeyizimiz v1.0', style: body(12, color: AppColors.sand))),
      ],
    );
  }

  Widget _inviteHint(AppState state) {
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
            style: body(12.5, color: AppColors.muted, height: 1.45),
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
                color: AppColors.sageChipBg,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: AppColors.border),
              ),
              alignment: Alignment.center,
              child: Text(state.couple!.inviteCode,
                  style: body(17, color: AppColors.sageDeep, weight: FontWeight.w800, letterSpacing: 3)),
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
        backgroundColor: AppColors.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text('Çıkış yap', style: serif(22)),
        content: Text('Hesabınızdan çıkış yapmak istiyor musunuz?', style: body(14.5, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Vazgeç', style: body(14, color: AppColors.muted, weight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Çıkış yap', style: body(14, color: AppColors.warnTitle, weight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await state.logout();
    }
  }

  Widget _stat(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            Text(value, style: serif(22, color: color, height: 1.1)),
            const SizedBox(height: 2),
            Text(label, style: body(11, color: AppColors.muted, weight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _row({
    required Color iconBg,
    required Widget icon,
    required String label,
    required Widget trailing,
    VoidCallback? onTap,
    bool divider = false,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: divider
            ? const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.divider)))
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
            Expanded(child: Text(label, style: body(14.5, weight: FontWeight.w600))),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _switch(bool on) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 46,
      height: 28,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: on ? AppColors.sage : AppColors.knobOff,
        borderRadius: BorderRadius.circular(999),
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 200),
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 1))],
          ),
        ),
      ),
    );
  }
}
