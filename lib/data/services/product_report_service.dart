import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../utilities/urls.dart';
import 'medicine_verification.dart';

typedef ReportPhoto = ({String name, Uint8List bytes});

class ProductReportService {
  static final _referencePattern = RegExp(
    r'^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  static Future<void> submit({
    required String email,
    required String description,
    ReportPhoto? photo,
    Map<String, String>? package,
  }) async {
    final uri = Uri.parse(Urls.submitProductReport);
    final scan = package ?? const <String, String>{};
    final request = http.MultipartRequest('POST', uri)
      ..followRedirects = false
      ..headers['Accept'] = 'application/json'
      ..fields.addAll({
        'email': email.trim(),
        'description': description.trim(),
        for (final key in ['format', 'code', 'lot'])
          if (scan[key]?.isNotEmpty ?? false) key: scan[key]!,
      });
    if (photo != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'photo',
        photo.bytes,
        filename: photo.name,
      ));
    }

    final client = http.Client();
    final http.Response response;
    try {
      response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 30));
    } finally {
      client.close();
    }
    if (response.statusCode != 200) {
      throw http.ClientException(
        'Product report API returned ${response.statusCode}',
        uri,
      );
    }

    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic> || data['status'] != 'reported') {
      throw const FormatException('Unexpected product report status');
    }
    final reference = data['reference'];
    if (reference is! String || !_referencePattern.hasMatch(reference)) {
      throw const FormatException('Invalid product report reference');
    }
    await MedicineVerification.rememberFlagged(
      package: scan,
      reference: reference,
    );
  }
}
