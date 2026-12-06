import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  static const String _langKey = 'spendly_language_code';
  String _languageCode = 'id';

  String get languageCode => _languageCode;
  bool get isEnglish => _languageCode == 'en';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_langKey);
    if (saved == 'en' || saved == 'id') {
      _languageCode = saved!;
    }
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (code != 'id' && code != 'en') return;
    if (_languageCode == code) return;
    _languageCode = code;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, code);
  }
}
