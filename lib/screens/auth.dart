import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../app_state.dart';
import '../theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _inviteCode = TextEditingController();

  bool _isLogin = true;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _inviteCode.dispose();
    super.dispose();
  }

  Future<void> _submit(AppState state) async {
    if (state.busy) return;
    FocusScope.of(context).unfocus();

    final email = _email.text.trim();
    final password = _password.text;
    String? error;
    if (email.isEmpty || !email.contains('@')) {
      error = 'Geçerli bir e-posta girin';
    } else if (password.length < 6) {
      error = 'Şifre en az 6 karakter olmalı';
    } else if (!_isLogin && _name.text.trim().isEmpty) {
      error = 'Adınızı girin';
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }

    setState(() => _error = null);
    try {
      if (_isLogin) {
        await state.login(email, password);
      } else {
        await state.register(
          name: _name.text.trim(),
          email: email,
          password: password,
          inviteCode: _inviteCode.text.trim().isEmpty ? null : _inviteCode.text.trim(),
        );
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      backgroundColor: AppColors.onboarding,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned(
            top: -40,
            right: -60,
            child: IgnorePointer(
              child: Text('&',
                  style: serif(340, color: const Color(0x12FAF6EC), fontStyle: FontStyle.italic, height: 1)),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 40, 28, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ÇEYİZİMİZ',
                      style: body(13, color: const Color(0xB3FAF6EC), weight: FontWeight.w700, letterSpacing: 3.6)),
                  const SizedBox(height: 18),
                  Text.rich(
                    TextSpan(
                      style: serif(38, color: AppColors.cream, height: 1.12),
                      children: [
                        const TextSpan(text: 'Yeni yuvanızı '),
                        TextSpan(
                            text: 'birlikte',
                            style: serif(38, color: AppColors.cream, fontStyle: FontStyle.italic, height: 1.12)),
                        const TextSpan(text: ' hazırlayın'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Çeyiz listenizi oluşturun, favorilerinizi işaretleyin, satın alımları beraber takip edin.',
                    style: body(15, color: const Color(0xBFFAF6EC), height: 1.6),
                  ),
                  const SizedBox(height: 28),
                  _modeSwitch(),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0x1AFAF6EC),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0x2EFAF6EC)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!_isLogin) ...[
                          _label('ADINIZ'),
                          const SizedBox(height: 7),
                          _input(_name, 'Adınız', textInputAction: TextInputAction.next),
                          const SizedBox(height: 14),
                        ],
                        _label('E-POSTA'),
                        const SizedBox(height: 7),
                        _input(_email, 'ornek@eposta.com',
                            keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.next),
                        const SizedBox(height: 14),
                        _label('ŞİFRE'),
                        const SizedBox(height: 7),
                        _input(_password, _isLogin ? 'Şifreniz' : 'En az 6 karakter',
                            obscure: true,
                            textInputAction: _isLogin ? TextInputAction.done : TextInputAction.next,
                            onSubmitted: _isLogin ? () => _submit(state) : null),
                        if (!_isLogin) ...[
                          const SizedBox(height: 14),
                          _label('DAVET KODU (OPSİYONEL)'),
                          const SizedBox(height: 7),
                          _input(_inviteCode, 'Partneriniz davet ettiyse kodu girin',
                              textInputAction: TextInputAction.done, onSubmitted: () => _submit(state)),
                        ],
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      decoration: BoxDecoration(
                        color: const Color(0x33FFD9CC),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Text(_error!,
                          style: body(13.5, color: const Color(0xFFFFE3D6), weight: FontWeight.w600, height: 1.4)),
                    ),
                  ],
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => _submit(state),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 17),
                      decoration: BoxDecoration(
                        color: state.busy ? const Color(0xCCF8F3E7) : AppColors.ctaCream,
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 24, offset: Offset(0, 8))],
                      ),
                      alignment: Alignment.center,
                      child: state.busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.sageDeep),
                            )
                          : Text(_isLogin ? 'Giriş Yap' : 'Listemizi Oluşturalım',
                              style: body(16, color: AppColors.sageDeep, weight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeSwitch() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0x1AFAF6EC),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x2EFAF6EC)),
      ),
      child: Row(
        children: [
          _modeButton('Giriş Yap', _isLogin, () => setState(() {
                _isLogin = true;
                _error = null;
              })),
          _modeButton('Kayıt Ol', !_isLogin, () => setState(() {
                _isLogin = false;
                _error = null;
              })),
        ],
      ),
    );
  }

  Widget _modeButton(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: active ? AppColors.ctaCream : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          alignment: Alignment.center,
          child: Text(label,
              style: body(14,
                  color: active ? AppColors.sageDeep : const Color(0xBFFAF6EC),
                  weight: active ? FontWeight.w800 : FontWeight.w600)),
        ),
      ),
    );
  }

  Widget _label(String text) =>
      Text(text, style: body(12, color: const Color(0xA6FAF6EC), weight: FontWeight.w700, letterSpacing: 0.72));

  Widget _input(
    TextEditingController controller,
    String hint, {
    bool obscure = false,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    VoidCallback? onSubmitted,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autocorrect: false,
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
      style: body(15, weight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: body(15, color: AppColors.sand),
        filled: true,
        fillColor: const Color(0xF2FAF6EC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide.none),
      ),
    );
  }
}
