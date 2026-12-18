import 'package:flutter/foundation.dart';

/// Bottom navigation tabs of the main shell.
enum AppTab { home, explore, favorites, profile }

class NavigationProvider extends ChangeNotifier {
  AppTab _tab = AppTab.home;

  AppTab get tab => _tab;

  void goTo(AppTab tab) {
    if (_tab == tab) return;
    _tab = tab;
    notifyListeners();
  }
}
