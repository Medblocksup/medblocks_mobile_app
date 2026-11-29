import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:medical_app/data/services/medicine_verification.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
      'verified counts keep distinct real batches past the recent history limit',
      () async {
    SharedPreferences.setMockInitialValues({
      'medicineRecentScans': [
        jsonEncode(
            {'product_code': '09999990000019', 'lot': 'OLD1', 'demo': false}),
        jsonEncode(
            {'product_code': '09999990000019', 'lot': 'OLD1', 'demo': false}),
        jsonEncode(
            {'product_code': '09999990000019', 'lot': 'DEMO', 'demo': true}),
        jsonEncode({'product_code': '09999990000019', 'lot': 'UNKNOWN'}),
        'unreadable older entry',
      ],
    });
    expect(await MedicineVerification.scanCounts(), (verified: 1, flagged: 0));

    for (var number = 0; number < 6; number++) {
      await MedicineVerification.remember((
        status: MedicineStatus.verified,
        batch: {'product_code': '09999990000019', 'lot': 'BATCH$number'},
      ));
    }
    await MedicineVerification.remember((
      status: MedicineStatus.verified,
      batch: {'product_code': '09999990000019', 'lot': 'BATCH5'},
    ));
    await MedicineVerification.remember((
      status: MedicineStatus.demo,
      batch: {'product_code': '09999990000019', 'lot': 'DEMO'},
    ));

    expect(await MedicineVerification.scanCounts(), (verified: 7, flagged: 0));
    expect(await MedicineVerification.recentScans(), hasLength(5));
  });

  test('only submitted reports increment the distinct product count', () async {
    await http.runWithClient(() async {
      await MedicineVerification.report({
        'format': 'qr',
        'code': 'medblocks:batch:09999990000019:QR-LOT',
      });
      await MedicineVerification.report({
        'format': 'linear',
        'code': '9999990000019',
        'lot': 'OTHER-LOT',
      });
      await MedicineVerification.report({
        'format': 'data_matrix',
        'code': '(17)280501(01)09999990000029(10)MATRIX-LOT',
      });
      await MedicineVerification.report({
        'format': 'gs1_128',
        'code': ']C110RAW-LOT\x1d172805010109999990000029',
      });
      await expectLater(
        MedicineVerification.report({
          'format': 'qr',
          'code': 'medblocks:batch:09999990000039:REJECTED',
        }),
        throwsA(isA<http.ClientException>()),
      );
    },
        () => MockClient((request) async {
              expect(request.method, 'POST');
              final data = jsonDecode(request.body) as Map<String, dynamic>;
              if ((data['code'] as String).endsWith('REJECTED')) {
                return http.Response('{"status":"batch_exists"}', 409);
              }
              return http.Response('{"status":"reported"}', 200);
            }));

    expect(await MedicineVerification.scanCounts(), (verified: 0, flagged: 2));
  });
}
