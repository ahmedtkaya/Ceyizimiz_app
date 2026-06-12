import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Test ortamında gerçek fontları yükler; aksi halde kare glifli test fontu
/// cihazda olmayan RenderFlex taşmaları üretir.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();

  final figtree = FontLoader('Figtree')
    ..addFont(rootBundle.load('assets/fonts/Figtree-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Figtree-Medium.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Figtree-SemiBold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Figtree-Bold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Figtree-ExtraBold.ttf'));
  final serif = FontLoader('Instrument Serif')
    ..addFont(rootBundle.load('assets/fonts/InstrumentSerif-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/InstrumentSerif-Italic.ttf'));
  await Future.wait([figtree.load(), serif.load()]);

  await testMain();
}
