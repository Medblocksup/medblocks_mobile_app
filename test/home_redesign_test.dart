import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:medical_app/controller_binder.dart';
import 'package:medical_app/localization/app_translations.dart';
import 'package:medical_app/presentation/ui/screen/main_bottom_nav_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Learn more opens and closes the pharmacy sheet on a narrow phone', (tester) async {
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
    addTearDown(() {
      Get.reset();
      Get.clearTranslations();
      Get.testMode = false;
    });
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(GetMaterialApp(
      locale: const Locale('en'),
      translations: AppTranslations(),
      initialBinding: ControllerBinder(),
      home: const MainBottomNavScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Products verified'), findsOneWidget);
    expect(find.text('Flagged'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(390, 1700));
    await tester.pumpAndSettle();
    for (final (initials, color) in [
      ('CM', const Color(0xFFF4A261)),
      ('NB', const Color(0xFF5B8DEF)),
    ]) {
      final avatar = tester.widget<CircleAvatar>(
        find.widgetWithText(CircleAvatar, initials),
      );
      expect(avatar.backgroundColor, color);
    }
    final sections = [
      'Recent scans',
      'How it works',
      'Suspicious product?',
      'See all',
      'E-pharmacy',
    ];
    final positions = [
      for (final label in sections) tester.getTopLeft(find.text(label)).dy,
    ];
    for (var i = 1; i < positions.length; i++) {
      expect(positions[i], greaterThan(positions[i - 1]), reason: sections[i]);
    }
    await tester.binding.setSurfaceSize(const Size(320, 640));
    await tester.pumpAndSettle();

    final learnMore = find.text('Learn more');
    await tester.scrollUntilVisible(learnMore, 160);
    await tester.ensureVisible(learnMore);
    await tester.pumpAndSettle();
    await tester.tap(learnMore);
    await tester.pumpAndSettle();

    expect(find.text('E-pharmacy is on its way'), findsOneWidget);
    expect(find.text('Book a doctor and get an e-prescription'), findsOneWidget);
    expect(find.text('Check the source of your medicine before ordering'), findsOneWidget);
    expect(find.text('Order from a partner pharmacy'), findsOneWidget);

    final dismiss = find.text('Got it');
    await tester.ensureVisible(dismiss);
    await tester.tap(dismiss);
    await tester.pumpAndSettle();
    expect(find.text('E-pharmacy is on its way'), findsNothing);

    final report = find.text('Report');
    await tester.scrollUntilVisible(report, -160);
    await tester.ensureVisible(report);
    await tester.pumpAndSettle();
    await tester.tap(report);
    await tester.pumpAndSettle();
    expect(find.text('Report a product'), findsOneWidget);
    expect(find.text('Your email'), findsOneWidget);
    expect(find.text('What is the problem?'), findsOneWidget);
    expect(find.text('Attach a photo'), findsOneWidget);
    final send = find.text('Send report');
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please describe the problem.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
