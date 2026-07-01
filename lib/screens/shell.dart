import 'dart:ui';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'budget.dart';
import 'detail.dart';
import 'favorites.dart';
import 'home.dart';
import 'list.dart';
import 'profile.dart';
import 'shopping.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final detail = state.detailProduct;
    return Scaffold(
      backgroundColor: context.c.cream,
      body: Stack(
        children: [
          Positioned.fill(
            child: SafeArea(bottom: false, child: _screenFor(state.tab)),
          ),
          if (detail != null)
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: DetailScreen(key: ValueKey(detail.id), item: detail),
              ),
            ),
          if (detail == null)
            Positioned(left: 0, right: 0, bottom: 0, child: _TabBar(state: state)),
          if (state.toast != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 110,
              child: Center(child: AppToast(message: state.toast!)),
            ),
        ],
      ),
    );
  }

  Widget _screenFor(AppTab tab) {
    switch (tab) {
      case AppTab.home:
        return const HomeScreen();
      case AppTab.list:
        return const ListScreen();
      case AppTab.favs:
        return const FavoritesScreen();
      case AppTab.shopping:
        return const ShoppingScreen();
      case AppTab.budget:
        return const BudgetScreen();
      case AppTab.profile:
        return const ProfileScreen();
    }
  }
}

class _TabBar extends StatelessWidget {
  final AppState state;
  const _TabBar({required this.state});

  static const _defs = [
    (AppTab.home, 'Ana Sayfa', Icons.home_outlined, Icons.home),
    (AppTab.list, 'Çeyiz', Icons.list_alt_outlined, Icons.list_alt),
    (AppTab.favs, 'Favoriler', Icons.favorite_border, Icons.favorite),
    (AppTab.shopping, 'Satın Alım', Icons.shopping_bag_outlined, Icons.shopping_bag),
    (AppTab.budget, 'Bütçe', Icons.account_balance_wallet_outlined, Icons.account_balance_wallet),
    (AppTab.profile, 'Profil', Icons.person_outline, Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: EdgeInsets.fromLTRB(14, 10, 14, bottomInset > 0 ? bottomInset : 14),
          decoration: BoxDecoration(
            color: context.c.tabBarBg,
            border: Border(top: BorderSide(color: context.c.tabBarBorder)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final (tab, label, icon, activeIcon) in _defs) _tabItem(context, tab, label, icon, activeIcon),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabItem(BuildContext context, AppTab tab, String label, IconData icon, IconData activeIcon) {
    final active = state.tab == tab;
    final color = active ? context.c.sage : context.c.tabIdle;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => state.selectTab(tab),
      child: Container(
        constraints: const BoxConstraints(minWidth: 48),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(active ? activeIcon : icon, size: 22, color: color),
            const SizedBox(height: 3),
            Text(label,
                style: body(10.5, color: color, weight: active ? FontWeight.w700 : FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
