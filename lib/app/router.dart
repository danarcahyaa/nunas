import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/shell/app_shell.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/screens/auth_page.dart';
import '../features/cashier/screens/kasir_page.dart';
import '../features/dashboard/screens/beranda_page.dart';
import '../features/inventory/screens/barang_page.dart';
import '../features/inventory/screens/restock_page.dart';
import '../features/reports/screens/laporan_page.dart';
import '../features/scanner/screens/scan_page.dart';

GoRouter createAppRouter({
  String initialLocation = '/',
  bool Function()? isLoggedIn,
  Listenable? refreshListenable,
}) {
  var activeTabIndex = Shell.tabIndexFor(initialLocation);
  var slideDirection = 1;

  Page<void> horizontalTabPage(
    GoRouterState state,
    int tabIndex,
    Widget child,
  ) {
    if (tabIndex != activeTabIndex) {
      slideDirection = tabIndex > activeTabIndex ? 1 : -1;
      activeTabIndex = tabIndex;
    }
    final enterFromX = slideDirection.toDouble();

    return CustomTransitionPage<void>(
      key: state.pageKey,
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (MediaQuery.disableAnimationsOf(context)) return child;

        final enterCurve = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        final exitCurve = CurvedAnimation(
          parent: secondaryAnimation,
          curve: Curves.easeOutCubic,
        );

        return SlideTransition(
          position: Tween<Offset>(
            begin: Offset.zero,
            end: Offset(-slideDirection * 0.25, 0),
          ).animate(exitCurve),
          child: FadeTransition(
            opacity: Tween<double>(begin: 1.0, end: 0.6).animate(exitCurve),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset(enterFromX, 0),
                end: Offset.zero,
              ).animate(enterCurve),
              child: child,
            ),
          ),
        );
      },
    );
  }

  Page<void> horizontalPushPage(GoRouterState state, Widget child) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (MediaQuery.disableAnimationsOf(context)) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    );
  }

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      if (isLoggedIn == null) return null;
      final loggedIn = isLoggedIn();
      final onAuth = state.matchedLocation == '/auth';
      if (!loggedIn && !onAuth) return '/auth';
      if (loggedIn && onAuth) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth',
        builder: (_, _) => const AuthPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => Shell(child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (_, state) =>
                horizontalTabPage(state, 0, const BerandaPage()),
          ),
          GoRoute(
            path: '/barang',
            pageBuilder: (_, state) => horizontalTabPage(
              state,
              1,
              BarangPage(
                initialLowOnly: state.uri.queryParameters['filter'] == 'low',
              ),
            ),
          ),
          GoRoute(
            path: '/restock',
            pageBuilder: (_, state) => horizontalPushPage(
              state,
              RestockPage(initialItemId: state.uri.queryParameters['id']),
            ),
          ),
          GoRoute(
            path: '/beli',
            pageBuilder: (_, state) => horizontalPushPage(
              state,
              RestockPage(initialItemId: state.uri.queryParameters['id']),
            ),
          ),
          GoRoute(
            path: '/kasir',
            pageBuilder: (_, state) =>
                horizontalTabPage(state, 2, const KasirPage()),
          ),
          GoRoute(
            path: '/jual',
            pageBuilder: (_, state) =>
                horizontalTabPage(state, 2, const KasirPage()),
          ),
          GoRoute(
            path: '/laporan',
            pageBuilder: (_, state) =>
                horizontalTabPage(state, 3, const LaporanPage()),
          ),
        ],
      ),
      GoRoute(
        path: '/scan',
        builder: (_, _) => const ScanPage(),
      ),
    ],
  );
}

final appRouterProvider = Provider.family<GoRouter, String>((
  ref,
  initialLocation,
) {
  final authNotifier = ValueNotifier<AppAuthUser?>(ref.read(authUserProvider));
  ref.listen<AppAuthUser?>(authUserProvider, (_, next) {
    authNotifier.value = next;
  });
  ref.onDispose(authNotifier.dispose);

  final router = createAppRouter(
    initialLocation: initialLocation,
    isLoggedIn: () => authNotifier.value != null,
    refreshListenable: authNotifier,
  );
  ref.onDispose(router.dispose);
  return router;
});
