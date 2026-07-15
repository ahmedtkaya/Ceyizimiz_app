import 'dart:async';

import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'api/settings_store.dart';
import 'api/token_store.dart';
import 'models.dart';

enum AppTab { home, list, favs, shopping, budget, profile }

enum AuthPhase { booting, loggedOut, ready }

class AppState extends ChangeNotifier {
  AppState({ApiClient? api, TokenStore? tokens, SettingsStore? settings})
      : tokens = tokens ?? TokenStore(),
        settings = settings ?? SettingsStore() {
    this.api = api ?? ApiClient(this.tokens, onSessionExpired: forceLogout);
  }

  final TokenStore tokens;
  final SettingsStore settings;
  late final ApiClient api;

  AuthPhase phase = AuthPhase.booting;
  AuthUser? me;
  CoupleInfo? couple;
  List<Product> products = [];
  bool loadingProducts = false;
  String? loadError;
  bool busy = false;

  AppTab tab = AppTab.home;
  String? detailId;
  String activeCat = 'Tümü';
  String? toast;
  Timer? _toastTimer;

  // ── derived ──
  String get p1 => me?.name ?? '';
  String get p2 => couple?.partnerName ?? '';
  bool get notif => me?.notificationsEnabled ?? true;
  int get budget => couple?.budget ?? 0;

  // ── tema (cihazda yerel) ──
  bool get isDark => settings.isDark;
  ThemeMode get themeMode => settings.isDark ? ThemeMode.dark : ThemeMode.light;

  String get coupleLabel => '${p1.isEmpty ? 'Siz' : p1} & ${p2.isEmpty ? 'Partneriniz' : p2}';
  bool isMine(Product p) => p.addedBy == me?.id;
  String nameOf(Product p) => isMine(p) ? p1 : p.addedByName;
  String initialOf(String name, String fallback) => name.trim().isEmpty ? fallback : name.trim()[0].toUpperCase();
  String get p1Initial => initialOf(p1, 'S');
  String get p2Initial => initialOf(p2, 'P');

  int get totalCount => products.length;
  int get doneCount => products.where((p) => p.done).length;
  int get remainCount => totalCount - doneCount;
  int get favCount => products.where((p) => p.fav).length;
  double get progress => totalCount == 0 ? 0 : doneCount / totalCount;
  int get progressPct => (progress * 100).round();
  int get mineCount => products.where(isMine).length;
  int get partnerCount => totalCount - mineCount;

  int get planSum => products.where((p) => !p.done).fold(0, (a, p) => a + p.price);
  int get spent => products.where((p) => p.done).fold(0, (a, p) => a + p.price);
  int get projected => spent + planSum;
  bool get overBudget => projected > budget;
  double get budgetUsed => budget == 0 ? 0 : (spent / budget).clamp(0.0, 1.0);
  int get spentByMe => products.where((p) => p.done && isMine(p)).fold(0, (a, p) => a + p.price);
  int get spentByPartner => spent - spentByMe;

  List<Product> get filteredList =>
      activeCat == 'Tümü' ? List.of(products) : products.where((p) => p.cat == activeCat).toList();
  List<Product> get favItems => products.where((p) => p.fav).toList();
  List<Product> get planItems => products.where((p) => !p.done).toList();
  List<Product> get doneItems => products.where((p) => p.done).toList();
  // API created_at DESC döndürüyor; yeni eklenenler index 0'a giriyor.
  List<Product> get recentItems => products.take(5).toList();

  Product? get detailProduct {
    if (detailId == null) return null;
    for (final p in products) {
      if (p.id == detailId) return p;
    }
    return null;
  }

  // ── oturum yaşam döngüsü ──
  Future<void> bootstrap() async {
    await settings.load();
    await tokens.load();
    if (!tokens.hasSession) {
      phase = AuthPhase.loggedOut;
      notifyListeners();
      return;
    }
    try {
      await _loadMe();
      phase = AuthPhase.ready;
      notifyListeners();
      await loadProducts();
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        // ApiClient onSessionExpired ile forceLogout'u zaten tetikledi.
        phase = AuthPhase.loggedOut;
      } else {
        // Ağ hatası: token'lar duruyor, splash'te tekrar dene UI'ı gösterilir.
        loadError = e.message;
      }
      notifyListeners();
    }
  }

  Future<void> retryBootstrap() async {
    loadError = null;
    notifyListeners();
    await bootstrap();
  }

  Future<void> login(String email, String password) async {
    busy = true;
    notifyListeners();
    try {
      final data = await api.post('/auth/login',
          body: {'email': email.trim(), 'password': password}, auth: false);
      await _onAuthed(data as Map<String, dynamic>);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String? inviteCode,
  }) async {
    busy = true;
    notifyListeners();
    try {
      final data = await api.post('/auth/register',
          body: {
            'email': email.trim(),
            'password': password,
            'name': name.trim(),
            if (inviteCode != null && inviteCode.trim().isNotEmpty)
              'invite_code': inviteCode.trim(),
          },
          auth: false);
      await _onAuthed(data as Map<String, dynamic>);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> _onAuthed(Map<String, dynamic> data) async {
    await tokens.save(
      access: data['access_token'] as String,
      refresh: data['refresh_token'] as String,
    );
    me = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    await _loadMe();
    tab = AppTab.home;
    activeCat = 'Tümü';
    detailId = null;
    phase = AuthPhase.ready;
    notifyListeners();
    await loadProducts();
  }

  Future<void> _loadMe() async {
    final data = await api.get('/auth/me') as Map<String, dynamic>;
    me = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    final c = data['couple'] as Map<String, dynamic>?;
    couple = c == null ? null : CoupleInfo.fromJson(c);
  }

  Future<void> logout() async {
    await tokens.clear();
    forceLogout();
  }

  Future<void> deleteAccount() async {
    await api.delete('/users/me', body: {'confirmation': 'delete'});
    // 204 sonrası token'lar hemen temizlenmeli; aksi halde arka planda
    // atılan bir istek 401 alıp refresh döngüsüne girer.
    await tokens.clear();
    forceLogout();
  }

  void forceLogout() {
    me = null;
    couple = null;
    products = [];
    detailId = null;
    loadError = null;
    tab = AppTab.home;
    activeCat = 'Tümü';
    phase = AuthPhase.loggedOut;
    notifyListeners();
  }

  // ── veri yükleme ──
  Future<void> loadProducts() async {
    loadingProducts = true;
    loadError = null;
    notifyListeners();
    try {
      final data = await api.get('/products', query: {'limit': '500'}) as List;
      products = data
          .map((j) => Product.fromJson(j as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      loadError = e.message;
    } finally {
      loadingProducts = false;
      notifyListeners();
    }
  }

  Future<void> refreshAll() async {
    try {
      await _loadMe();
    } on ApiException catch (e) {
      showToast(e.message);
      return;
    }
    await loadProducts();
  }

  // ── navigasyon ──
  void selectTab(AppTab t) {
    tab = t;
    detailId = null;
    notifyListeners();
  }

  void openCategory(String cat) {
    tab = AppTab.list;
    activeCat = cat;
    notifyListeners();
  }

  void setActiveCat(String cat) {
    activeCat = cat;
    notifyListeners();
  }

  void openDetail(String id) {
    detailId = id;
    notifyListeners();
  }

  void closeDetail() {
    detailId = null;
    notifyListeners();
  }

  // ── mutasyonlar ──
  Future<void> toggleFav(Product p) async {
    p.fav = !p.fav;
    notifyListeners();
    try {
      await api.patch('/products/${p.id}', body: {'is_favorite': p.fav});
    } on ApiException catch (e) {
      p.fav = !p.fav;
      showToast(e.message);
    }
  }

  Future<void> toggleDone(Product p) async {
    p.done = !p.done;
    showToast(p.done ? '"${p.name}" alındı olarak işaretlendi' : '"${p.name}" alınacaklara taşındı');
    try {
      await api.patch('/products/${p.id}', body: {'is_done': p.done});
    } on ApiException catch (e) {
      p.done = !p.done;
      showToast(e.message);
    }
  }

  Future<bool> addProduct({
    required String name,
    required int price,
    required String store,
    required String cat,
    String note = '',
  }) async {
    busy = true;
    notifyListeners();
    try {
      final data = await api.post('/products', body: {
        'name': name,
        'category': cat,
        'price': price,
        'store': store.trim().isEmpty ? null : store.trim(),
        'note': note.trim().isEmpty ? null : note.trim(),
      });
      products.insert(0, Product.fromJson(data as Map<String, dynamic>));
      tab = AppTab.list;
      activeCat = 'Tümü';
      showToast('"$name" listeye eklendi');
      return true;
    } on ApiException catch (e) {
      showToast(e.message);
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> deleteProduct(Product p) async {
    busy = true;
    notifyListeners();
    try {
      await api.delete('/products/${p.id}');
      products.removeWhere((x) => x.id == p.id);
      if (detailId == p.id) detailId = null;
      showToast('"${p.name}" listeden silindi');
    } on ApiException catch (e) {
      showToast(e.message);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<bool> setBudget(int v) async {
    busy = true;
    notifyListeners();
    try {
      final data = await api.patch('/couple', body: {'budget': v});
      couple = CoupleInfo.fromCoupleOut(data as Map<String, dynamic>, me!.id);
      showToast('Bütçe güncellendi');
      return true;
    } on ApiException catch (e) {
      showToast(e.message);
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> setWeddingDate(DateTime d) async {
    try {
      final data = await api.patch('/couple', body: {'wedding_date': toApiDate(d)});
      couple = CoupleInfo.fromCoupleOut(data as Map<String, dynamic>, me!.id);
      showToast('Düğün tarihi güncellendi');
    } on ApiException catch (e) {
      showToast(e.message);
    }
    notifyListeners();
  }

  Future<void> toggleNotif() async {
    try {
      final data = await api.patch('/users/me',
          body: {'notifications_enabled': !notif});
      me = AuthUser.fromJson(data as Map<String, dynamic>);
    } on ApiException catch (e) {
      showToast(e.message);
    }
    notifyListeners();
  }

  // Tema tercihi yalnızca cihazda saklanır (backend'e gitmez).
  Future<void> setDarkMode(bool value) async {
    if (settings.isDark == value) return;
    await settings.save(value);
    notifyListeners();
  }

  Future<void> toggleDarkMode() => setDarkMode(!settings.isDark);

  Future<String?> createInviteUrl() async {
    try {
      final data = await api.post('/couple/invite') as Map<String, dynamic>;
      couple = couple?.copyWith(inviteCode: data['invite_code'] as String);
      notifyListeners();
      return data['invite_url'] as String;
    } on ApiException catch (e) {
      showToast(e.message);
      return null;
    }
  }

  void showToast(String msg) {
    _toastTimer?.cancel();
    toast = msg;
    notifyListeners();
    _toastTimer = Timer(const Duration(milliseconds: 1900), () {
      toast = null;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState super.notifier, required super.child});

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
