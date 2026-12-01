import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'strings.dart';

class SettingsController extends ChangeNotifier {
  String _lang = 'fr';
  ThemeMode _mode = ThemeMode.light;

  String get lang => _lang;
  ThemeMode get themeMode => _mode;
  bool get isRtl => _lang == 'ar';
  Locale get locale => Locale(_lang);

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _lang = p.getString('lang') ?? 'fr';
    _mode = (p.getString('theme') ?? 'light') == 'dark'
        ? ThemeMode.dark
        : ThemeMode.light;
    notifyListeners();
  }

  Future<void> setLang(String l) async {
    _lang = l;
    notifyListeners();
    (await SharedPreferences.getInstance()).setString('lang', l);
  }

  Future<void> setTheme(ThemeMode m) async {
    _mode = m;
    notifyListeners();
    (await SharedPreferences.getInstance())
        .setString('theme', m == ThemeMode.light ? 'light' : 'dark');
  }

  String t(String key) => kStrings[_lang]?[key] ?? kStrings['en']![key] ?? key;
}

extension TranslateX on BuildContext {
  /// Translate [key] and rebuild when the language changes.
  String t(String key) => watch<SettingsController>().t(key);
  SettingsController get settings => read<SettingsController>();
}
