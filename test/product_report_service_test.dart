import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:medical_app/data/services/medicine_verification.dart';
import 'package:medical_app/data/services/product_report_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _reference = 'd4736f22-9108-4a18-bba0-14857de7ef00';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('submits the photo bytes and only the allowed scan context', () async {
    final photo = (
      name: 'package.png',
      bytes: Uint8List.fromList([137, 80, 78, 71, 255])
    );
    await http.runWithClient(
      () => ProductReportService.submit(
        email: ' reporter@example.test ',
        description: ' The seal looks damaged. ',
        photo: photo,
        package: {
          'format': 'linear',
          'code': '09999990000019',
          'lot': 'LOT-7',
          'email': 'different@example.test',
        },
      ),
      () => MockClient.streaming((request, stream) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/medicine/submit-report');
        expect(request.followRedirects, isFalse);
        expect(request.headers['Accept'], 'application/json');
        expect(request.headers['content-type'],
            startsWith('multipart/form-data;'));
        final body = latin1.decode(await stream.toBytes());
        expect(body, contains('name="email"\r\n\r\nreporter@example.test'));
        expect(body,
            contains('name="description"\r\n\r\nThe seal looks damaged.'));
        expect(body, contains('name="format"\r\n\r\nlinear'));
        expect(body, contains('name="code"\r\n\r\n09999990000019'));
        expect(body, contains('name="lot"\r\n\r\nLOT-7'));
        expect(body, contains('name="photo"; filename="package.png"'));
        expect(body, contains(latin1.decode(photo.bytes)));
        expect(body, isNot(contains('different@example.test')));
        return http.StreamedResponse(
          Stream.value(
              utf8.encode('{"status":"reported","reference":"$_reference"}')),
          200,
        );
      }),
    );
    expect(await MedicineVerification.scanCounts(), (verified: 0, flagged: 1));
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getStringList('medicineFlaggedProducts'),
        ['09999990000019']);
  });

  test('counts a manual report once by its reference and stores no form data',
      () async {
    await http.runWithClient(
      () async {
        for (var attempt = 0; attempt < 2; attempt++) {
          await ProductReportService.submit(
            email: 'reporter@example.test',
            description: 'The packaging looks different.',
          );
        }
      },
      () => MockClient((request) async {
        expect(request.body, isNot(contains('filename=')));
        expect(request.body, isNot(contains('name="code"')));
        return http.Response(
            '{"status":"reported","reference":"$_reference"}', 200);
      }),
    );
    expect(await MedicineVerification.scanCounts(), (verified: 0, flagged: 1));
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getKeys(), {'medicineFlaggedProducts'});
    expect(preferences.getStringList('medicineFlaggedProducts'),
        ['report:$_reference']);
  });

  test('rejected and malformed responses do not count as submitted reports',
      () async {
    final responses = [
      http.Response('{"status":"reported","reference":"$_reference"}', 503),
      http.Response('{"status":"reported","reference":"untrusted"}', 200),
    ].iterator;
    await http.runWithClient(
      () async {
        Future<void> submit() => ProductReportService.submit(
              email: 'reporter@example.test',
              description: 'An unexpected mark appeared on the label.',
            );

        await expectLater(submit(), throwsA(isA<http.ClientException>()));
        await expectLater(submit(), throwsA(isA<FormatException>()));
      },
      () => MockClient((_) async {
        expect(responses.moveNext(), isTrue);
        return responses.current;
      }),
    );
    expect(await MedicineVerification.scanCounts(), (verified: 0, flagged: 0));
  });
}
