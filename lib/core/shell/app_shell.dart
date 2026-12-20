import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../widgets/app_floating_nav.dart';

/// Top-level app shell holding the single Scaffold and floating bottom navigation.
class Shell extends StatelessWidget {
  final Widget child;

  const Shell({super.key, required this.child});

  static const tabs = ['/', '/barang', '/kasir', '/laporan'];

  static int tabIndexFor(String path) {
    if (path.startsWith('/barang') ||
        path.startsWith('/restock') ||
        path.startsWith('/beli')) {
      return 1;
    }
    if (path.startsWith('/kasir') || path.startsWith('/jual')) return 2;
    if (path.startsWith('/laporan')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: child,
      ),
      bottomNavigationBar: AppFloatingNav(
        selectedIndex: tabIndexFor(path),
        onSelect: (i) {
          if (i == tabIndexFor(path) && path == tabs[i]) return;
          context.go(tabs[i]);
        },
      ),
    );
  }
}
