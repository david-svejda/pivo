import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/auth_provider.dart';
import 'screens/setup_screen.dart';
import 'screens/login_screen.dart';
import 'screens/beverage_screen.dart';
import 'screens/my_summary_screen.dart';
import 'screens/admin/stock_screen.dart';
import 'screens/admin/reports_screen.dart';
import 'screens/admin/users_screen.dart';
import 'screens/admin/settings_screen.dart';
import 'screens/statistics_screen.dart';
import 'config/app_config.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) async {
      final hasUrl = await AppConfig.hasStoredUrl();
      if (!hasUrl && state.uri.path != '/setup') return '/setup';
      return null;
    },
    routes: [
      GoRoute(path: '/setup', builder: (_, _) => const SetupScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/stats', builder: (_, _) => const StatisticsScreen()),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
              path: '/beverages',
              builder: (_, _) => const BeverageScreen()),
          GoRoute(
              path: '/my-summary',
              builder: (_, _) => const MySummaryScreen()),
          GoRoute(
              path: '/admin/stock',
              builder: (_, _) => const StockScreen()),
          GoRoute(
              path: '/admin/reports',
              builder: (_, _) => const ReportsScreen()),
          GoRoute(
              path: '/admin/users',
              builder: (_, _) => const AdminUsersScreen()),
          GoRoute(
              path: '/admin/settings',
              builder: (_, _) => const AdminSettingsScreen()),
        ],
      ),
    ],
  );
});

class MainShell extends ConsumerWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final location = GoRouterState.of(context).uri.path;

    final userTabs = ['/beverages', '/my-summary'];
    final adminTabs = [
      '/beverages',
      '/my-summary',
      '/admin/stock',
      '/admin/reports',
      '/admin/users',
      '/admin/settings',
    ];
    final tabs = user?.isAdmin == true ? adminTabs : userTabs;

    int currentIndex = tabs.indexOf(location);
    if (currentIndex < 0) currentIndex = 0;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (i) => context.go(tabs[i]),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.local_bar), label: 'Nápoje'),
          const NavigationDestination(
              icon: Icon(Icons.receipt_long), label: 'Můj účet'),
          if (user?.isAdmin == true) ...[
            const NavigationDestination(
                icon: Icon(Icons.inventory_2), label: 'Sklad'),
            const NavigationDestination(
                icon: Icon(Icons.bar_chart), label: 'Přehled'),
            const NavigationDestination(
                icon: Icon(Icons.people), label: 'Lidé'),
            const NavigationDestination(
                icon: Icon(Icons.tune), label: 'Nastavení'),
          ],
        ],
      ),
    );
  }
}
