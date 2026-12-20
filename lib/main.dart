import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/router.dart';
import 'core/theme/app_theme.dart';

export 'app/router.dart' show createAppRouter, appRouterProvider;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );
  final auth = Supabase.instance.client.auth;
  if (auth.currentSession?.user.isAnonymous == true) {
    await auth.signOut();
  }
  runApp(const ProviderScope(child: NunasApp()));
}

class NunasApp extends ConsumerWidget {
  final GoRouter? router;
  final String initialLocation;

  const NunasApp({
    super.key,
    this.router,
    this.initialLocation = '/',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeRouter = router ?? ref.watch(appRouterProvider(initialLocation));
    return MaterialApp.router(
      title: 'Nunas',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: activeRouter,
    );
  }
}
