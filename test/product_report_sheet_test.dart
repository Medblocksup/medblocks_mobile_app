import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:medical_app/presentation/ui/widgets/product_report_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('a selected photo and both fields are sent before the report closes', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final messenger = tester.binding.defaultBinaryMessenger;
    const picker = MethodChannel('medblocks/report_photo');
    messenger.setMockMethodCallHandler(picker, (call) async {
      expect(call.method, 'pick');
      return {'name': 'demo-photo.jpg', 'bytes': Uint8List.fromList([1, 2, 3])};
    });
    addTearDown(() => messenger.setMockMethodCallHandler(picker, null));
    var submissions = 0;
    await http.runWithClient(() async {
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showProductReportSheet(context),
              child: const Text('Open demo report'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('Open demo report'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, 'demo@example.org');
      await tester.enterText(fields.last, 'Demo report for an unreadable label.');
      await tester.tap(find.text('Attach a photo'));
      await tester.pumpAndSettle();
      expect(find.text('demo-photo.jpg'), findsOneWidget);

      final send = find.text('Send report');
      await tester.ensureVisible(send);
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(submissions, 1);
      expect(find.text('Report a product'), findsNothing);
      expect(find.text('Report sent'), findsOneWidget);
    }, () => MockClient((request) async {
      submissions++;
      expect(request.url.path, '/api/medicine/submit-report');
      expect(request.body, contains('demo@example.org'));
      expect(request.body, contains('Demo report for an unreadable label.'));
      expect(request.body, contains('filename="demo-photo.jpg"'));
      return http.Response(
        '{"status":"reported","reference":"ba6d5a3a-4a63-4811-a978-7ed316418e30"}',
        200,
      );
    }));
  });
}
