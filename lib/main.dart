import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ui/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ProviderScope(
      overrides: [],
      child: const HomeServeApp(),
    ),
  );
}

/// Root application widget configuring Material 3 theme and GoRouter.
class HomeServeApp extends ConsumerWidget {
  const HomeServeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return MaterialApp.router(
      title: 'HomeServe Uzbekistan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
    );
  }
}