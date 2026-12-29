import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/preferences_service.dart';
import 'routing/app_router.dart';
import 'state/app_state_providers.dart';
import 'state/service_providers.dart';
import 'ui/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefsService = await PreferencesService.create();

  runApp(
    ProviderScope(
      overrides: [
        preferencesServiceProvider.overrideWithValue(prefsService),
      ],
      child: const HomeServeApp(),
    ),
  );
}

/// Root application widget configuring Material 3 theme and GoRouter.
class HomeServeApp extends ConsumerWidget {
  const HomeServeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final isDark = ref.watch(settingsProvider.select((s) => s.isDarkMode));

    return MaterialApp.router(
      title: 'HomeServe Uzbekistan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      routerConfig: router,
    );
  }
}
