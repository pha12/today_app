import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageState extends ChangeNotifier {
  static const _kLanguageKey = 'todayonline.language';
  Locale _locale = const Locale('fr');

  Locale get locale => _locale;
  bool get isFrench => _locale.languageCode == 'fr';

  LanguageState() {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString(_kLanguageKey) ?? 'fr';
    _locale = Locale(langCode);
    notifyListeners();
  }

  Future<void> setLanguage(String languageCode) async {
    _locale = Locale(languageCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLanguageKey, languageCode);
    notifyListeners();
  }

  void toggleLanguage() {
    setLanguage(_locale.languageCode == 'fr' ? 'en' : 'fr');
  }
}

class LanguageScope extends InheritedNotifier<LanguageState> {
  const LanguageScope({
    super.key,
    required LanguageState notifier,
    required Widget child,
  }) : super(notifier: notifier, child: child);

  static LanguageState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LanguageScope>();
    assert(scope != null, 'LanguageScope not found in context');
    return scope!.notifier!;
  }
}
