import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:medical_app/controller_binder.dart';
import 'package:medical_app/data/models/product_model.dart';
import 'package:medical_app/data/services/network_caller.dart';
import 'package:medical_app/data/services/medicine_verification.dart';
import 'package:medical_app/presentation/state_holders/auth_controller.dart';
import 'package:medical_app/presentation/state_holders/bottom_nav_controller.dart';
import 'package:medical_app/presentation/state_holders/complete_profile_controller.dart';
import 'package:medical_app/presentation/ui/screen/auth/complete_profile_screen.dart';
import 'package:medical_app/presentation/ui/screen/auth/verify_email_screen.dart';
import 'package:medical_app/presentation/ui/screen/home_screen.dart';
import 'package:medical_app/presentation/ui/screen/main_bottom_nav_screen.dart';
import 'package:medical_app/presentation/ui/screen/scanner_screen.dart';
import 'package:medical_app/presentation/ui/screen/medicine_result_screen.dart';
import 'package:medical_app/presentation/ui/screen/privacy_policy_screen.dart';
import 'package:medical_app/presentation/ui/screen/profile_screen.dart';
import 'package:medical_app/presentation/ui/utility/app_colors.dart';
import 'package:medical_app/presentation/ui/widgets/product_card.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('support contact can be copied from Profile', (tester) async {
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String?;
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    final support = find.text('Support');
    await tester.ensureVisible(support);
    await tester.tap(support);
    await tester.pumpAndSettle();

    expect(find.text('support@medblocks.eu'), findsOneWidget);
    await tester.tap(find.text('Copy email'));
    await tester.pumpAndSettle();
    expect(copied, 'support@medblocks.eu');
  });

  testWidgets('demo scan result opens the declared batch journey', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MedicineResultScreen(
          result: (
            status: MedicineStatus.demo,
            batch: <String, dynamic>{
              'name': 'Demo product',
              'lot': 'DEMO-A24',
              'journey': [
                {'stage': 'Manufacturer', 'date': '2026-06-15', 'city': 'Paris'},
              ],
            },
          ),
          package: {'format': 'qr', 'code': 'medblocks:batch:09999990000019:DEMO-A24'},
        ),
      ),
    );

    expect(find.text('Demo record'), findsOneWidget);
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        AppColors.bgColor);
    final journey = find.text('Medicine journey');
    await tester.ensureVisible(journey);
    await tester.tap(journey);
    await tester.pumpAndSettle();

    expect(find.text('Batch DEMO-A24'), findsOneWidget);
    expect(find.text('2026-06-15 · Paris'), findsOneWidget);
    expect(find.text('Demo route'), findsOneWidget);
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        AppColors.bgColor);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MedicineJourneyScreen), findsNothing);
    expect(find.byType(MedicineResultScreen), findsOneWidget);
  });

  testWidgets('privacy policy opens from Profile and copies the App Store link', (tester) async {
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String?;
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    final policy = find.text('Privacy Policy');
    await tester.ensureVisible(policy);
    await tester.tap(policy);
    await tester.pumpAndSettle();

    expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Copy link'));
    await tester.pumpAndSettle();
    expect(copied, 'https://sites.google.com/view/medblocks/home');
    expect(tester.takeException(), isNull);
  });

  testWidgets('product cards fit a narrow grid at normal and large text sizes', (tester) async {
    for (final scale in [1.0, 2.0]) {
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: Builder(builder: (context) {
                  return GridView(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisExtent: ProductCard.heightFor(context),
                    ),
                    children: List.generate(3, (i) => ProductCard(
                      productModel: ProductModel(
                        id: i + 1,
                        title: 'Omron Upper Arm Blood Pressure Monitor',
                        price: '39.90',
                        stock: 1,
                      ),
                    )),
                  );
                }),
              ),
            ),
          ),
        ),
      ));
      expect(find.byType(ProductCard), findsNWidgets(3));
      expect(tester.takeException(), isNull, reason: 'text scale $scale');
    }
  });

  testWidgets('denying camera permission does not reopen the request', (tester) async {
    const channel = MethodChannel('medblocks/camera_permission');
    final messenger = tester.binding.defaultBinaryMessenger;
    final decision = Completer<bool>();
    var requests = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'isGranted') return false;
      expect(call.method, 'request');
      requests++;
      return decision.future;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(const MaterialApp(home: ScannerScreen()));
    await tester.pump();
    expect(find.byType(QRView), findsNothing);
    expect(requests, 0);

    await tester.tap(find.text('Enable camera'));
    await tester.pump();
    expect(requests, 1);
    expect(tester.widget<FilledButton>(find.byWidgetPredicate((widget) => widget is FilledButton)).onPressed, isNull);
    decision.complete(false);
    await tester.pumpAndSettle();

    expect(find.text('Allow camera access in Settings to scan the package.'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.tap(find.text('Barcode'));
    await tester.pumpAndSettle();
    expect(requests, 1);
    expect(find.byType(QRView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('email sign-in can be skipped to Home as a guest', (tester) async {
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
    addTearDown(() async {
      Get.reset();
      Get.testMode = false;
      await AuthController.clearAuthData();
    });

    await tester.pumpWidget(GetMaterialApp(
      initialBinding: ControllerBinder(),
      home: const MainBottomNavScreen(),
    ));
    await tester.pumpAndSettle();
    final nav = find.byType(BottomNavigationBar);
    await tester.tap(find.descendant(of: nav, matching: find.text('Doctors')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: nav, matching: find.text('Profile')));
    await tester.pumpAndSettle();
    expect(find.byType(VerifyEmailScreen), findsOneWidget);

    final guest = find.widgetWithText(OutlinedButton, 'Continue as guest');
    await tester.ensureVisible(guest);
    await tester.tap(guest);
    await tester.pumpAndSettle();

    expect(find.byType(VerifyEmailScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(Get.find<BottomNavController>().selectedIndex, 0);
    expect(AuthController.token, isNull);
  });

  testWidgets('Android back returns from Scan to its previous tab', (tester) async {
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
    addTearDown(() {
      Get.reset();
      Get.testMode = false;
    });

    await tester.pumpWidget(GetMaterialApp(
      initialBinding: ControllerBinder(),
      home: const MainBottomNavScreen(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
      of: find.byType(BottomNavigationBar),
      matching: find.text('Doctors'),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();

    expect(find.byType(ScannerScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MainBottomNavScreen), findsOneWidget);
    expect(find.byType(ScannerScreen), findsNothing);
    expect(Get.find<BottomNavController>().selectedIndex, 2);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('scanner has an opaque surface and an in-app back button', (tester) async {
    var returned = false;
    await tester.pumpWidget(MaterialApp(
      home: ScannerScreen(onBack: () => returned = true),
    ));
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, AppColors.bgColor);
    expect(AppColors.bgColor.a, 1);
    await tester.tap(find.byType(BackButton));
    expect(returned, isTrue);
  });

  testWidgets('scan controls fit on a small screen with large text', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)),
        child: child!,
      ),
      home: const ScannerScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Enable camera'), findsOneWidget);
    await tester.tap(find.text('Barcode'));
    await tester.pumpAndSettle();
    expect(tester.widget<SegmentedButton<bool>>(find.byType(SegmentedButton<bool>)).selected, {false});
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile reports a server validation error and then completes successfully', (tester) async {
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
    addTearDown(() async {
      Get.reset();
      Get.testMode = false;
      await AuthController.clearAuthData();
    });
    var submissions = 0;
    final client = MockClient((request) async {
      submissions++;
      expect(request.method, 'POST');
      expect(request.headers['token'], 'session-token');
      final data = jsonDecode(request.body) as Map<String, dynamic>;
      expect(data['cus_name'], 'Alice Test');
      expect(data['ship_add'], '12 Main Street');
      expect(data['ship_city'], 'Lyon');
      if (submissions == 1) {
        return http.Response(
          '{"message":"Validation failed.","errors":{"ship_phone":["Enter a valid phone number."]}}', 422,
        );
      }
      return http.Response('{"msg":"success","data":{"id":7,"cus_name":"Alice Test"}}', 200);
    });

    await tester.pumpWidget(GetMaterialApp(
      initialBinding: BindingsBuilder(() {
        Get.put(CompleteProfileController(network: NetworkCaller(client: client)));
        ControllerBinder().dependencies();
      }),
      home: const CompleteProfileScreen(token: 'session-token'),
    ));
    await tester.pumpAndSettle();

    Get.find<BottomNavController>().changeIndex(2);
    final complete = find.widgetWithText(FilledButton, 'Complete');
    await tester.ensureVisible(complete);
    await tester.tap(complete);
    await tester.pumpAndSettle();
    expect(find.text('Fill in the highlighted fields to continue.'), findsOneWidget);
    expect(submissions, 0);

    for (final field in {
      'name': 'Alice Test',
      'address': '12 Main Street',
      'city': 'Lyon',
      'state': 'Auvergne-Rhône-Alpes',
      'phone': '1234567890',
    }.entries) {
      final input = find.byKey(ValueKey('contact-${field.key}'));
      await tester.ensureVisible(input);
      await tester.enterText(input, field.value);
    }
    await tester.ensureVisible(complete);
    await tester.tap(complete);
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid phone number.'), findsOneWidget);
    expect(find.byType(CompleteProfileScreen), findsOneWidget);

    await tester.ensureVisible(complete);
    await tester.tap(complete);
    await tester.pumpAndSettle();
    expect(submissions, 2);
    expect(find.byType(MainBottomNavScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(AuthController.token, 'session-token');
    expect(AuthController.profile?.data?.cusName, 'Alice Test');
    expect(tester.takeException(), isNull);
  });
}
