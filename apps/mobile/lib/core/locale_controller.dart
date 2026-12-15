import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// يتحكم في لغة الواجهة ويحفظ اختيار المستخدم.
class LocaleController extends ChangeNotifier {
  static const String _storageKey = 'app_language';
  static const List<String> supportedLanguageCodes = ['ar', 'en'];

  Locale? _locale;

  /// عند null يتبع التطبيق لغة الجهاز.
  Locale? get locale => _locale;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_storageKey);
    if (code == null || !supportedLanguageCodes.contains(code)) {
      return;
    }
    _locale = Locale(code);
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (!supportedLanguageCodes.contains(code)) {
      return;
    }
    _locale = Locale(code);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, code);
  }
}

/// نسخة واحدة يستخدمها التطبيق كله.
final LocaleController localeController = LocaleController();
