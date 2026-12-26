import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'language.dart';
import 'restaurant.dart';
import 'strings.dart';
import 'ui/common.dart';
import 'ui/home_screen.dart';
import 'ui/menu_screen.dart';
import 'ui/order_screen.dart';
import 'ui/orders_screen.dart';
import 'ui/settings_screen.dart';
import 'ui/theme.dart';
import 'ui/visit_screen.dart';

final _routerProvider = Provider<GoRouter>((ref) {
  final root = GlobalKey<NavigatorState>();
  StatefulShellBranch tab(String path, Widget Function(GoRouterState state) screen) =>
      StatefulShellBranch(
        routes: [GoRoute(path: path, builder: (_, state) => screen(state))],
      );
  final router = GoRouter(
    navigatorKey: root,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, tabs) => _Shell(tabs),
        branches: [
          tab('/', (_) => const HomeScreen()),
          tab(
            '/menu',
            (s) => MenuScreen(section: s.uri.queryParameters['section'], visit: s.extra),
          ),
          tab('/orders', (_) => const OrdersScreen()),
          tab('/visit', (_) => const VisitScreen()),
        ],
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: root,
        builder: (_, _) => const SettingsScreen(),
      ),
      GoRoute(path: '/order', parentNavigatorKey: root, builder: (_, _) => const OrderScreen()),
      GoRoute(
        path: '/orders/:number',
        parentNavigatorKey: root,
        builder: (_, state) => OrderStatusScreen(state.pathParameters['number']!),
      ),
    ],
    // An unknown link opens the home screen instead of an error page.
    onException: (_, _, router) => router.go('/'),
  );
  ref.onDispose(router.dispose);
  return router;
});

class ElChalanApp extends ConsumerWidget {
  const ElChalanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: Restaurant.name,
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    locale: ref.watch(languageProvider).locale,
    supportedLocales: [for (final l in AppLanguage.values) l.locale],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    routerConfig: ref.watch(_routerProvider),
  );
}

class _Shell extends ConsumerWidget {
  const _Shell(this.tabs);

  final StatefulNavigationShell tabs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    void open(int i) => tabs.goBranch(i, initialLocation: i == tabs.currentIndex);
    final items = [
      (Icons.home_outlined, Icons.home_rounded, strings.home),
      (Icons.restaurant_menu_outlined, Icons.restaurant_menu_rounded, strings.menu),
      (Icons.receipt_long_outlined, Icons.receipt_long_rounded, strings.orders),
      (Icons.place_outlined, Icons.place_rounded, strings.visit),
    ];
    final side = Layout.sideTabs(context);
    return Scaffold(
      appBar: brandBar(),
      body: Row(
        children: [
          if (side)
            SafeArea(
              right: false,
              child: NavigationRail(
                backgroundColor: Palette.panel,
                indicatorColor: Palette.red,
                labelType: NavigationRailLabelType.all,
                scrollable: true,
                selectedIndex: tabs.currentIndex,
                onDestinationSelected: open,
                selectedIconTheme: const IconThemeData(color: Colors.white),
                unselectedIconTheme: const IconThemeData(color: Palette.muted),
                destinations: [
                  for (final (icon, selected, label) in items)
                    NavigationRailDestination(
                      icon: Icon(icon),
                      selectedIcon: Icon(selected),
                      label: Text(label),
                    ),
                ],
              ),
            ),
          Expanded(key: const ValueKey('tabs'), child: tabs),
        ],
      ),
      // The order sits here, not in the body, so that notes never cover it.
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          OrderBar(last: side),
          if (!side)
            NavigationBar(
              selectedIndex: tabs.currentIndex,
              onDestinationSelected: open,
              destinations: [
                for (final (icon, selected, label) in items)
                  NavigationDestination(
                    icon: Icon(icon),
                    selectedIcon: Icon(selected),
                    label: label,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
