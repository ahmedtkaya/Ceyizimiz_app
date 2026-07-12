import 'package:flutter/material.dart';

class CategoryDef {
  final String name;
  final Color tint;
  final Color deep;
  final Color tintDark;
  final Color deepDark;
  const CategoryDef(
    this.name,
    this.tint,
    this.deep,
    this.tintDark,
    this.deepDark,
  );

  /// Yüzeyin parlaklığına göre uygun arka plan tonunu döndürür.
  Color tintFor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? tintDark : tint;

  /// Yüzeyin parlaklığına göre uygun ön (baş harf/ikon) rengini döndürür.
  Color deepFor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? deepDark : deep;
}

const kCats = [
  CategoryDef(
    'Mutfak',
    Color(0xFFEFDFC0),
    Color(0xFFA07E3D),
    Color(0xFF3A3323),
    Color(0xFFCBA968),
  ),
  CategoryDef(
    'Beyaz Eşya',
    Color(0xFFE2E2D8),
    Color(0xFF71776A),
    Color(0xFF33342E),
    Color(0xFFA0A594),
  ),
  CategoryDef(
    'Yatak Odası',
    Color(0xFFECD8D0),
    Color(0xFFA4705D),
    Color(0xFF3B302B),
    Color(0xFFD69A85),
  ),
  CategoryDef(
    'Banyo',
    Color(0xFFD7E3E0),
    Color(0xFF5E837C),
    Color(0xFF2C3634),
    Color(0xFF8FB3AB),
  ),
  CategoryDef(
    'Salon',
    Color(0xFFDFE6CE),
    Color(0xFF6D7F52),
    Color(0xFF33382B),
    Color(0xFFA0B37E),
  ),
  CategoryDef(
    'Elektronik',
    Color(0xFFDDDCE7),
    Color(0xFF6B6A88),
    Color(0xFF33323C),
    Color(0xFF9E9CC0),
  ),
  CategoryDef(
    'Kişisel',
    Color(0xFFECD8D0),
    Color(0xFFA4705D),
    Color(0xFF3B302B),
    Color(0xFFD69A85),
  ),
];

CategoryDef catOf(String name) =>
    kCats.firstWhere((c) => c.name == name, orElse: () => kCats.first);

class Product {
  final String id;
  final String name;
  final String cat;
  final int price;
  final String addedBy;
  final String addedByName;
  final DateTime createdAt;
  bool fav;
  bool done;
  final String store;
  final String note;

  Product({
    required this.id,
    required this.name,
    required this.cat,
    required this.price,
    required this.addedBy,
    required this.addedByName,
    required this.createdAt,
    this.fav = false,
    this.done = false,
    this.store = '—',
    this.note = '',
  });

  factory Product.fromJson(Map<String, dynamic> j) {
    final store = j['store'] as String?;
    return Product(
      id: j['id'] as String,
      name: j['name'] as String,
      cat: j['category'] as String,
      price: j['price'] as int,
      addedBy: j['added_by'] as String,
      addedByName: j['added_by_name'] as String,
      createdAt: DateTime.parse(j['created_at'] as String),
      fav: j['is_favorite'] as bool,
      done: j['is_done'] as bool,
      store: (store == null || store.isEmpty) ? '—' : store,
      note: (j['note'] as String?) ?? '',
    );
  }

  String get initial =>
      name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
}

class AuthUser {
  final String id;
  final String email;
  final String name;
  final String? coupleId;
  final bool notificationsEnabled;

  AuthUser({
    required this.id,
    required this.email,
    required this.name,
    this.coupleId,
    required this.notificationsEnabled,
  });

  factory AuthUser.fromJson(Map<String, dynamic> j) => AuthUser(
    id: j['id'] as String,
    email: j['email'] as String,
    name: j['name'] as String,
    coupleId: j['couple_id'] as String?,
    notificationsEnabled: j['notifications_enabled'] as bool,
  );
}

class CoupleInfo {
  final String id;
  final int budget;
  final DateTime? weddingDate;
  final String inviteCode;
  final String? partnerId;
  final String? partnerName;

  CoupleInfo({
    required this.id,
    required this.budget,
    this.weddingDate,
    required this.inviteCode,
    this.partnerId,
    this.partnerName,
  });

  /// `/auth/me` yanıtındaki `couple` şekli (nested `partner`).
  factory CoupleInfo.fromJson(Map<String, dynamic> j) {
    final partner = j['partner'] as Map<String, dynamic>?;
    final date = j['wedding_date'] as String?;
    return CoupleInfo(
      id: j['id'] as String,
      budget: j['budget'] as int,
      weddingDate: date == null ? null : DateTime.parse(date),
      inviteCode: j['invite_code'] as String,
      partnerId: partner?['id'] as String?,
      partnerName: partner?['name'] as String?,
    );
  }

  /// `GET/PATCH /couple` yanıtındaki şekil (`users` listesi).
  factory CoupleInfo.fromCoupleOut(Map<String, dynamic> j, String myId) {
    final users = (j['users'] as List).cast<Map<String, dynamic>>();
    Map<String, dynamic>? partner;
    for (final u in users) {
      if (u['id'] != myId) partner = u;
    }
    final date = j['wedding_date'] as String?;
    return CoupleInfo(
      id: j['id'] as String,
      budget: j['budget'] as int,
      weddingDate: date == null ? null : DateTime.parse(date),
      inviteCode: j['invite_code'] as String,
      partnerId: partner?['id'] as String?,
      partnerName: partner?['name'] as String?,
    );
  }

  CoupleInfo copyWith({
    int? budget,
    DateTime? weddingDate,
    String? inviteCode,
  }) => CoupleInfo(
    id: id,
    budget: budget ?? this.budget,
    weddingDate: weddingDate ?? this.weddingDate,
    inviteCode: inviteCode ?? this.inviteCode,
    partnerId: partnerId,
    partnerName: partnerName,
  );
}

String fmtTl(int n) {
  final s = n.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '₺$s';
}

const _trMonths = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

String fmtDateTr(DateTime d) => '${d.day} ${_trMonths[d.month - 1]} ${d.year}';

String toApiDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
