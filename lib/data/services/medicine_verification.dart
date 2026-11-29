import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utilities/urls.dart';

enum MedicineStatus {
  verified,
  demo,
  noMatch,
  demoNoMatch,
  lotRequired,
  invalidCode
}

typedef MedicineResult = ({
  MedicineStatus status,
  Map<String, dynamic>? batch,
});

class MedicineVerification {
  static const _historyKey = 'medicineRecentScans';
  static const _verifiedKey = 'medicineVerifiedBatches';
  static const _flaggedKey = 'medicineFlaggedProducts';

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

    await rememberFlagged(package: package);
  }

  static Future<void> rememberFlagged({
    required Map<String, String> package,
    String? reference,
  }) async {
    final product = _reportedProduct(package);
    final identity = product ?? (reference == null ? null : 'report:$reference');
    if (identity == null) return;
    try {
      final preferences = await SharedPreferences.getInstance();
      final flagged = _storedIds(preferences, _flaggedKey);
      if (flagged.add(identity)) {
        await preferences.setStringList(_flaggedKey, flagged.toList());
      }
    } on Exception {
      // The report was accepted even if local stats could not be saved.
    }
  }

  static Future<List<Map<String, dynamic>>> recentScans() async {
    final preferences = await SharedPreferences.getInstance();
    return _readHistory(preferences);
  }

  static Future<({int verified, int flagged})> scanCounts() async {
    final preferences = await SharedPreferences.getInstance();
    final verified = _storedIds(preferences, _verifiedKey)
      ..addAll(_verifiedFromHistory(_readHistory(preferences)));
    return (
      verified: verified.length,
      flagged: _storedIds(preferences, _flaggedKey).length,
    );
  }

  static Future<void> remember(MedicineResult result) async {
    final batch = result.batch;
    if (batch == null ||
        (result.status != MedicineStatus.verified &&
            result.status != MedicineStatus.demo)) {
      return;
    }

    final preferences = await SharedPreferences.getInstance();
    final history = _readHistory(preferences);
    final verified = _storedIds(preferences, _verifiedKey);
    final previousCount = verified.length;
    // Count verified scans from older app versions before the short history rolls over.
    verified.addAll(_verifiedFromHistory(history));
    if (result.status == MedicineStatus.verified) {
      final identity = _batchIdentity(batch);
      if (identity != null) verified.add(identity);
    }

    history.removeWhere((entry) =>
        entry['product_code'] == batch['product_code'] &&
        entry['lot'] == batch['lot']);
    history.insert(0, {
      ...batch,
      'demo': result.status == MedicineStatus.demo,
      'scanned_at': DateTime.now().toIso8601String(),
    });
    await Future.wait([
      if (verified.length != previousCount)
        preferences.setStringList(_verifiedKey, verified.toList()),
      preferences.setStringList(
        _historyKey,
        history.take(5).map((entry) => jsonEncode(entry)).toList(),
      ),
    ]);
  }

  static List<Map<String, dynamic>> _readHistory(
      SharedPreferences preferences) {
    final entries = preferences.getStringList(_historyKey) ?? [];
    final history = <Map<String, dynamic>>[];
    for (final entry in entries) {
      try {
        final decoded = jsonDecode(entry);
        if (decoded is Map<String, dynamic>) history.add(decoded);
      } on FormatException {
        // An unreadable entry should not hide the remaining scans.
      }
    }
    return history;
  }

  static Set<String> _storedIds(SharedPreferences preferences, String key) =>
      (preferences.getStringList(key) ?? []).toSet();

  static Iterable<String> _verifiedFromHistory(
      List<Map<String, dynamic>> history) sync* {
    for (final scan in history) {
      if (scan['demo'] == true || scan['is_demo'] == true) continue;
      if (scan['demo'] != false && scan['is_demo'] != false) continue;
      final identity = _batchIdentity(scan);
      if (identity != null) yield identity;
    }
  }

  static String? _batchIdentity(Map<String, dynamic> batch) {
    final product = batch['product_code'];
    final lot = batch['lot'];
    if (product is! String || lot is! String || lot.trim().isEmpty) return null;
    final gtin = _normalizedGtin(product.trim());
    return gtin == null ? null : '$gtin:${lot.trim()}';
  }

  static String? _normalizedGtin(String code) =>
      RegExp(r'^(?:\d{8}|\d{12,14})$').hasMatch(code)
          ? code.padLeft(14, '0')
          : null;

  static String? _reportedProduct(Map<String, String> package) {
    final code = (package['code'] ?? '').trim();
    if (package['format'] == 'linear') return _normalizedGtin(code);

    final qr = RegExp(r'^medblocks:batch:(\d{14}):').firstMatch(code);
    if (qr != null) return qr.group(1);

    // A successful response means the server already validated the GS1 fields.
    final gs1 = code
        .replaceFirst(RegExp(r'^\](?:d2|C1|Q3)'), '')
        .replaceFirst(RegExp(r'^\x1d+'), '');
    if (gs1.startsWith('(')) {
      return RegExp(r'\(01\)\s*(\d{14})').firstMatch(gs1)?.group(1);
    }
    return RegExp(r'(?:^|\x1d)(?:(?:11|17)\d{6})*01(\d{14})')
        .firstMatch(gs1)
        ?.group(1);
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
      throw http.ClientException(
          'Medicine API returned ${response.statusCode}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
