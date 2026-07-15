import 'package:ceyizimiz/api/api_client.dart';
import 'package:ceyizimiz/api/settings_store.dart';
import 'package:ceyizimiz/api/token_store.dart';
import 'package:ceyizimiz/app_state.dart';
import 'package:ceyizimiz/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeTokenStore extends TokenStore {
  String? _a;
  String? _r;

  @override
  String? get access => _a;
  @override
  String? get refresh => _r;
  @override
  bool get hasSession => _r != null;

  @override
  Future<void> load() async {}

  @override
  Future<void> save({required String access, required String refresh}) async {
    _a = access;
    _r = refresh;
  }

  @override
  Future<void> saveAccess(String access) async => _a = access;

  @override
  Future<void> clear() async {
    _a = null;
    _r = null;
  }
}

/// Bellek içi ayar deposu; testlerde secure_storage platform kanalına gitmez.
class FakeSettingsStore extends SettingsStore {
  bool _d = false;

  @override
  bool get isDark => _d;

  @override
  Future<void> load() async {}

  @override
  Future<void> save(bool value) async => _d = value;
}

/// Backend'in `/api/v1` sözleşmesini in-memory taklit eder.
class FakeApi extends ApiClient {
  FakeApi(super.tokens) : super(onSessionExpired: () {}, baseUrl: 'http://test');

  static const me = {
    'id': 'u1',
    'email': 'elif@example.com',
    'name': 'Elif',
    'couple_id': 'c1',
    'notifications_enabled': true,
  };

  int budget = 250000;
  String? weddingDate = '2026-06-14';
  int _seq = 0;

  final List<Map<String, dynamic>> products = [
    _p('pr1', 'Granit Tencere Seti', 'Mutfak', 4200, 'u1', 'Elif',
        fav: true, store: 'Karaca', note: '8 parça, krem rengi olan model.'),
    _p('pr2', 'Çay Makinesi', 'Mutfak', 1850, 'u2', 'Mert', done: true, store: 'Arzum'),
    _p('pr3', 'Havlu Seti', 'Banyo', 1250, 'u1', 'Elif', done: true, store: 'Özdilek'),
    _p('pr4', 'Koltuk Takımı', 'Salon', 58000, 'u1', 'Elif', fav: true, store: 'Enza Home'),
  ];

  static Map<String, dynamic> _p(
    String id, String name, String cat, int price, String by, String byName,
    {bool fav = false, bool done = false, String? store, String? note}) =>
      {
        'id': id,
        'name': name,
        'category': cat,
        'price': price,
        'store': store,
        'note': note,
        'is_favorite': fav,
        'is_done': done,
        'added_by': by,
        'added_by_name': byName,
        'created_at': '2026-06-01T10:00:00Z',
      };

  Map<String, dynamic> get _coupleMe => {
        'id': 'c1',
        'budget': budget,
        'wedding_date': weddingDate,
        'invite_code': 'ABCD1234',
        'partner': {'id': 'u2', 'name': 'Mert'},
      };

  Map<String, dynamic> get _coupleOut => {
        'id': 'c1',
        'budget': budget,
        'wedding_date': weddingDate,
        'invite_code': 'ABCD1234',
        'users': [
          {'id': 'u1', 'name': 'Elif'},
          {'id': 'u2', 'name': 'Mert'},
        ],
      };

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    if (path == '/auth/me') return {'user': me, 'couple': _coupleMe};
    if (path == '/products') return List.of(products);
    throw ApiException(404, 'Bulunamadı: $path');
  }

  @override
  Future<dynamic> post(String path, {Object? body, bool auth = true}) async {
    final b = (body ?? const {}) as Map;
    if (path == '/auth/login') {
      if (b['email'] == 'elif@example.com' && b['password'] == 'sifre123') {
        return {'access_token': 'a', 'refresh_token': 'r', 'token_type': 'bearer', 'user': me};
      }
      throw ApiException(401, 'E-posta veya şifre hatalı');
    }
    if (path == '/products') {
      final p = _p('new${_seq++}', b['name'] as String, b['category'] as String,
          b['price'] as int, 'u1', 'Elif',
          store: b['store'] as String?, note: b['note'] as String?);
      products.insert(0, p);
      return p;
    }
    if (path == '/couple/invite') {
      return {'invite_code': 'ABCD1234', 'invite_url': 'https://ceyizimiz.app/join/ABCD1234'};
    }
    throw ApiException(404, 'Bulunamadı: $path');
  }

  @override
  Future<dynamic> patch(String path, {Object? body}) async {
    final b = (body ?? const {}) as Map;
    if (path.startsWith('/products/')) {
      final id = path.substring('/products/'.length);
      final p = products.firstWhere((x) => x['id'] == id);
      if (b.containsKey('is_done')) p['is_done'] = b['is_done'];
      if (b.containsKey('is_favorite')) p['is_favorite'] = b['is_favorite'];
      return p;
    }
    if (path == '/couple') {
      if (b.containsKey('budget')) budget = b['budget'] as int;
      if (b.containsKey('wedding_date')) weddingDate = b['wedding_date'] as String?;
      return _coupleOut;
    }
    if (path == '/users/me') {
      return {...me, 'notifications_enabled': b['notifications_enabled'] ?? true};
    }
    throw ApiException(404, 'Bulunamadı: $path');
  }

  @override
  Future<dynamic> delete(String path, {Object? body}) async {
    if (path == '/users/me') {
      final confirmation =
          ((body as Map?)?['confirmation'] as String?)?.trim().toLowerCase();
      if (confirmation != 'delete') {
        throw ApiException(400, "Onay metni hatalı. Silmek için 'delete' yazın.");
      }
      return null;
    }
    products.removeWhere((x) => 'products/${x['id']}' == path.substring(1));
    return null;
  }
}

AppState appStateOf(WidgetTester tester) =>
    (tester.widget(find.byType(AppScope)) as AppScope).notifier!;

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final tokens = FakeTokenStore();
    final state = AppState(api: FakeApi(tokens), tokens: tokens, settings: FakeSettingsStore());
    await tester.pumpWidget(CeyizimizApp(state: state));
    await tester.pumpAndSettle();
  }

  Future<void> login(WidgetTester tester) async {
    await pumpApp(tester);
    await tester.enterText(find.widgetWithText(TextField, 'ornek@eposta.com'), 'elif@example.com');
    await tester.enterText(find.widgetWithText(TextField, 'Şifreniz'), 'sifre123');
    await tester.tap(find.text('Giriş Yap').last);
    await tester.pumpAndSettle();
  }

  testWidgets('auth screen rejects wrong password then logs in', (tester) async {
    await pumpApp(tester);
    expect(find.text('Yeni yuvanızı birlikte hazırlayın', findRichText: true), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'ornek@eposta.com'), 'elif@example.com');
    await tester.enterText(find.widgetWithText(TextField, 'Şifreniz'), 'yanlis-sifre');
    await tester.tap(find.text('Giriş Yap').last);
    await tester.pumpAndSettle();
    expect(find.text('E-posta veya şifre hatalı'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Şifreniz'), 'sifre123');
    await tester.tap(find.text('Giriş Yap').last);
    await tester.pumpAndSettle();
    expect(find.text('Elif & Mert'), findsOneWidget);
    expect(find.text('Çeyiziniz hazırlanıyor'), findsOneWidget);
    expect(find.text('Kategoriler'), findsOneWidget);
  });

  testWidgets('list screen filters, toggles done with toast', (tester) async {
    await login(tester);
    await tester.tap(find.text('Çeyiz'));
    await tester.pumpAndSettle();
    expect(find.text('Çeyiz Listesi'), findsOneWidget);
    expect(find.text('4 ürün · 2 alınacak'), findsOneWidget);

    // filter by category
    await tester.tap(find.text('Mutfak').first);
    await tester.pumpAndSettle();
    expect(find.text('Granit Tencere Seti'), findsOneWidget);
    expect(find.text('Koltuk Takımı'), findsNothing);

    // back to all, mark first item done
    await tester.tap(find.text('Tümü').first);
    await tester.pumpAndSettle();
    final state = appStateOf(tester);
    expect(state.doneCount, 2);
    await state.toggleDone(state.products.firstWhere((p) => p.name == 'Granit Tencere Seti'));
    await tester.pump();
    expect(state.doneCount, 3);
    expect(find.text('"Granit Tencere Seti" alındı olarak işaretlendi'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });

  testWidgets('detail opens and toggles status', (tester) async {
    await login(tester);
    await tester.tap(find.text('Çeyiz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Granit Tencere Seti'));
    await tester.pumpAndSettle();
    expect(find.text('₺4.200'), findsOneWidget);
    expect(find.text('Karaca'), findsOneWidget);
    expect(find.text('"8 parça, krem rengi olan model."'), findsOneWidget);
    expect(find.text('Alındı olarak işaretle'), findsOneWidget);
    await tester.tap(find.text('Alındı olarak işaretle'));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Alınacak olarak işaretle'), findsOneWidget);
  });

  testWidgets('add product flows into list', (tester) async {
    await login(tester);
    await tester.tap(find.text('Çeyiz'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('Yeni ürün ekle'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'örn. Kahve makinesi'), 'Kahve Makinesi');
    await tester.enterText(find.widgetWithText(TextField, '0'), '3500');
    await tester.tap(find.text('Listeye Ekle'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('5 ürün · 3 alınacak'), findsOneWidget);
    expect(find.text('Kahve Makinesi'), findsWidgets);
  });

  testWidgets('budget screen shows totals and over-budget warning', (tester) async {
    await login(tester);
    await tester.tap(find.text('Bütçe'));
    await tester.pumpAndSettle();
    expect(find.text('₺250.000'), findsOneWidget);
    // spent = 1850 + 1250 = 3100
    expect(find.textContaining('₺3.100', findRichText: true), findsWidgets);
    // projected 65.300 < 250.000 → within budget
    expect(find.text('Planlanan toplam bütçenin içinde'), findsOneWidget);

    // lower the budget → warning
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'örn. 250000'), '50000');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Planlanan toplam bütçeyi ₺15.300 aşıyor'), findsOneWidget);
  });

  testWidgets('favorites grid and profile with invite share', (tester) async {
    // Clipboard platform kanalını mock'la (testte gerçek pano yok).
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    await login(tester);
    await tester.tap(find.text('Favoriler'));
    await tester.pumpAndSettle();
    expect(find.text('Birlikte beğendikleriniz'), findsOneWidget);
    expect(find.text('Koltuk Takımı'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Düğün · 14 Haziran 2026'), findsOneWidget);
    expect(find.text('Listeyi paylaş'), findsOneWidget);
    await tester.tap(find.text('Listeyi paylaş'));
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.text('Davet bağlantısı kopyalandı'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });

  testWidgets('dark mode toggle switches theme mode', (tester) async {
    await login(tester);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    expect(appStateOf(tester).isDark, isFalse);
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.light);

    await tester.tap(find.text('Karanlık Mod'));
    await tester.pumpAndSettle();

    expect(appStateOf(tester).isDark, isTrue);
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.dark);
  });

  testWidgets('account deletion requires confirmation text and logs out', (tester) async {
    await login(tester);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    // Satır alt navigasyonun arkasında kalmasın diye listenin sonuna kadar kaydır.
    await tester.scrollUntilVisible(find.text('Çeyizimiz v1.0'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hesabı sil'));
    await tester.pumpAndSettle();
    expect(find.text('Hesabını silmek üzeresin'), findsOneWidget);

    // Input boşken ve yanlış metinle Sil pasif.
    TextButton silButton() => tester.widget<TextButton>(find.widgetWithText(TextButton, 'Sil'));
    expect(silButton().onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'sil');
    await tester.pump();
    expect(silButton().onPressed, isNull);

    // Doğru metin (büyük/küçük harf duyarsız) butonu aktifleştirir.
    await tester.enterText(find.byType(TextField), ' Delete ');
    await tester.pump();
    expect(silButton().onPressed, isNotNull);

    await tester.tap(find.widgetWithText(TextButton, 'Sil'));
    await tester.pumpAndSettle();

    // Login ekranına dönüldü, token'lar temizlendi.
    expect(find.text('Yeni yuvanızı birlikte hazırlayın', findRichText: true), findsOneWidget);
    expect(appStateOf(tester).tokens.hasSession, isFalse);
  });
}
