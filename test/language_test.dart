import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:medical_app/app.dart';
import 'package:medical_app/controller_binder.dart';
import 'package:medical_app/localization/app_language.dart';
import 'package:medical_app/localization/app_translations.dart';
import 'package:medical_app/presentation/state_holders/auth_controller.dart';
import 'package:medical_app/presentation/ui/screen/main_bottom_nav_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
    Get.locale = AppLanguage.english;
  });

  tearDown(() async {
    await AuthController.clearAuthData();
    Get.reset();
    Get.clearTranslations();
    Get.locale = AppLanguage.english;
    Get.testMode = false;
  });

  testWidgets('the profile language choice updates the visible app and is saved', (tester) async {
    AuthController.token = 'local-test-session';
    await tester.pumpWidget(GetMaterialApp(
      locale: AppLanguage.english,
      fallbackLocale: AppLanguage.english,
      translations: AppTranslations(),
      initialBinding: ControllerBinder(),
      home: const MainBottomNavScreen(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(find.text('Langue'), findsOneWidget);
    expect(find.text('Modifier le profil'), findsOneWidget);
    expect(find.text('Accueil'), findsOneWidget);
    expect(await AppLanguage.load(deviceLocale: const Locale('en')), AppLanguage.french);

    await tester.tap(find.text('Langue'));
    await tester.pumpAndSettle();
    expect(tester.widget<RadioListTile<Locale>>(
      find.widgetWithText(RadioListTile<Locale>, 'Français'),
    ).groupValue, AppLanguage.french);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(await AppLanguage.load(), AppLanguage.french);

    await tester.tap(find.text('Langue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Appliquer'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect(await AppLanguage.load(deviceLocale: const Locale('fr')), AppLanguage.english);
  });

  testWidgets('the home flag opens the language picker', (tester) async {
    await tester.pumpWidget(GetMaterialApp(
      locale: AppLanguage.english,
      fallbackLocale: AppLanguage.english,
      translations: AppTranslations(),
      initialBinding: ControllerBinder(),
      home: const MainBottomNavScreen(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Langue'), findsOneWidget);
    expect(find.text('Accueil'), findsOneWidget);
    expect(await AppLanguage.load(), AppLanguage.french);
  });

  testWidgets('a fresh app starts in its saved French locale', (tester) async {
    SharedPreferences.setMockInitialValues({'medblocks.language': 'fr'});
    final locale = await AppLanguage.load(deviceLocale: const Locale('en'));
    await tester.pumpWidget(Medblocks(locale: locale));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Accueil'), findsOneWidget);
    await tester.tap(find.text('Scanner'));
    await tester.pumpAndSettle();
    expect(find.text('Activer la caméra'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    final guest = find.widgetWithText(OutlinedButton, 'Continuer en tant qu’invité');
    await tester.ensureVisible(guest);
    await tester.tap(guest);
    await tester.pumpAndSettle();
    expect(find.text('Accueil'), findsOneWidget);
    expect(AuthController.token, isNull);
  });
}
