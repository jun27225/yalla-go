import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'data/local_storage.dart';
import 'data/places_repository.dart';
import 'providers/navigation_provider.dart';
import 'providers/places_provider.dart';
import 'providers/user_provider.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorage.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PlacesProvider(PlacesRepository())..load()),
        ChangeNotifierProvider(create: (_) => UserProvider(storage)),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
      ],
      child: const YallaGoApp(),
    ),
  );
}

class YallaGoApp extends StatelessWidget {
  const YallaGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<UserProvider, ThemeMode>((u) => u.themeMode);
    return MaterialApp(
      title: 'Yalla Go',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: withSystemBars,
      home: const SplashScreen(),
    );
  }
}

/// Status-bar icons that stay readable in both themes: dark icons on the light
/// theme, light icons on the dark theme. Screens can still override this with
/// their own AnnotatedRegion (the splash does).
Widget withSystemBars(BuildContext context, Widget? child) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return AnnotatedRegion<SystemUiOverlayStyle>(
    value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
        .copyWith(statusBarColor: Colors.transparent),
    child: child ?? const SizedBox.shrink(),
  );
}
