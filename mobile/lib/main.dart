import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_shell.dart';
import 'core/app_store.dart';
import 'core/app_theme.dart';
import 'features/onboarding/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('vi');
  final preferences = await SharedPreferences.getInstance();
  final store = AppStore(LocalDatabase(), preferences);
  await store.initialize();
  runApp(NongSanVietApp(store: store));
}

class NongSanVietApp extends StatelessWidget {
  const NongSanVietApp({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => MaterialApp(
        title: 'Nông Sản Việt',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(brightness: Brightness.light),
        darkTheme: buildAppTheme(brightness: Brightness.dark),
        themeMode: store.themeMode,
        home: store.onboardingComplete
            ? AppShell(store: store)
            : OnboardingScreen(store: store),
      ),
    );
  }
}
