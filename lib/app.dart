
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:medical_app/presentation/ui/widgets/app_theme_data.dart';

import 'controller_binder.dart';
import 'localization/app_language.dart';
import 'localization/app_translations.dart';
import 'presentation/ui/screen/auth/splash_screen.dart';

class Medblocks extends StatelessWidget {
  const Medblocks({super.key, this.locale = AppLanguage.english});

  final Locale locale;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      theme: AppThemeData.lightTheme,
      locale: locale,
      fallbackLocale: AppLanguage.english,
      translations: AppTranslations(),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
      initialBinding: ControllerBinder(),
    );
  }
}

// initialisation du thème centralisée
