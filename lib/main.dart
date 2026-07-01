import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'screens/auth.dart';
import 'screens/shell.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CeyizimizApp());
}

class CeyizimizApp extends StatefulWidget {
  const CeyizimizApp({super.key, this.state});

  /// Testlerde fake ApiClient/TokenStore ile kurulmuş state enjekte edilir.
  final AppState? state;

  @override
  State<CeyizimizApp> createState() => _CeyizimizAppState();
}

class _CeyizimizAppState extends State<CeyizimizApp> {
  late final AppState _state = widget.state ?? AppState();

  @override
  void initState() {
    super.initState();
    _state.bootstrap();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  Widget _screenFor(AppState state) {
    switch (state.phase) {
      case AuthPhase.booting:
        return const SplashScreen();
      case AuthPhase.loggedOut:
        return const AuthScreen();
      case AuthPhase.ready:
        return const MainShell();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      notifier: _state,
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) => MaterialApp(
          title: 'Çeyizimiz',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: _state.themeMode,
          locale: const Locale('tr'),
          supportedLocales: const [Locale('tr')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _screenFor(_state),
          ),
        ),
      ),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      backgroundColor: context.c.onboarding,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('ÇEYİZİMİZ',
                style: body(15, color: const Color(0xB3FAF6EC), weight: FontWeight.w700, letterSpacing: 4)),
            const SizedBox(height: 24),
            if (state.loadError == null)
              SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: context.c.onSage),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(state.loadError!,
                    textAlign: TextAlign.center,
                    style: body(14, color: const Color(0xBFFAF6EC), height: 1.5)),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: state.retryBootstrap,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                  decoration: BoxDecoration(
                    color: context.c.ctaCream,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('Tekrar dene',
                      style: body(14, color: context.c.sageDeep, weight: FontWeight.w800)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
