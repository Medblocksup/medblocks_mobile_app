import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLanguage {
  static const english = Locale('en');
  static const french = Locale('fr');
  static const _preferenceKey = 'medblocks.language';
  static final _changes = ValueNotifier<Locale>(english);

  static ValueListenable<Locale> get changes => _changes;

  static Locale get current => Get.locale?.languageCode == 'fr' ? french : english;

  static Future<Locale> load({Locale? deviceLocale}) async {
    final preferences = await SharedPreferences.getInstance();
    final language = preferences.getString(_preferenceKey) ?? deviceLocale?.languageCode;
    final locale = language == 'fr' ? french : english;
    _changes.value = locale;
    return locale;
  }

  static Future<void> save(Locale locale) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_preferenceKey, locale.languageCode);
    Get.locale = locale;
    _changes.value = locale;
    Get.appUpdate();
  }
}
