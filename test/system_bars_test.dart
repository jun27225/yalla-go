import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yalla_go/main.dart';
import 'package:yalla_go/theme/app_theme.dart';

/// Found on the emulator: after the splash (which asks for dark status-bar
/// icons) the dark-theme Home kept dark icons on a dark background.
void main() {
  Future<SystemUiOverlayStyle?> styleFor(
    WidgetTester tester,
    ThemeMode mode,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        builder: withSystemBars,
        home: const Scaffold(body: Text('Home')),
      ),
    );
    await tester.pumpAndSettle();
    return SystemChrome.latestStyle;
  }

  testWidgets('dark theme gets light status-bar icons', (tester) async {
    final style = await styleFor(tester, ThemeMode.dark);
    expect(style?.statusBarIconBrightness, Brightness.light);
  });

  testWidgets('light theme gets dark status-bar icons', (tester) async {
    final style = await styleFor(tester, ThemeMode.light);
    expect(style?.statusBarIconBrightness, Brightness.dark);
  });
}
