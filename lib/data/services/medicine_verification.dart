import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utilities/urls.dart';

enum MedicineStatus { verified, demo, noMatch, demoNoMatch, lotRequired, invalidCode }

typedef MedicineResult = ({
  MedicineStatus status,
  Map<String, dynamic>? batch,
});

class MedicineVerification {
  static const _historyKey = 'medicineRecentScans';

  static Future<MedicineResult> verify(Map<String, String> package) async {
    final response = await _post(Urls.verifyMedicine, package);
    final status = switch (response['status']) {
      'verified' => MedicineStatus.verified,
      'demo' => MedicineStatus.demo,
      'no_match' => MedicineStatus.noMatch,
      'demo_no_match' => MedicineStatus.demoNoMatch,
      'lot_required' => MedicineStatus.lotRequired,
      'invalid_code' => MedicineStatus.invalidCode,
      _ => throw const FormatException('Unknown medicine verification status'),
    };
    final batch = response['batch'] as Map<String, dynamic>?;
    return (status: status, batch: batch);
  }

  static Future<void> report(Map<String, String> package) async {
    final response = await _post(Urls.reportMedicine, package);
    if (response['status'] != 'reported') {
      throw const FormatException('Unknown report status');
    }
  }

  static Future<List<Map<String, dynamic>>> recentScans() async {
    final preferences = await SharedPreferences.getInstance();
    final entries = preferences.getStringList(_historyKey) ?? [];
    return entries.map((entry) => jsonDecode(entry) as Map<String, dynamic>).toList();
  }

  static Future<void> remember(MedicineResult result) async {
    final batch = result.batch;
    if (batch == null) return;

    final preferences = await SharedPreferences.getInstance();
    final history = await recentScans();
    history.removeWhere((entry) =>
        entry['product_code'] == batch['product_code'] && entry['lot'] == batch['lot']);
    history.insert(0, {
      ...batch,
      'demo': result.status == MedicineStatus.demo,
      'scanned_at': DateTime.now().toIso8601String(),
    });
    await preferences.setStringList(
      _historyKey,
      history.take(5).map((entry) => jsonEncode(entry)).toList(),
    );
  }

  static Future<Map<String, dynamic>> _post(
    String url,
    Map<String, String> package,
  ) async {
    final response = await http
        .post(
          Uri.parse(url),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(package),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw http.ClientException('Medicine API returned ${response.statusCode}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
