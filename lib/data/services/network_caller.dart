import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:medical_app/data/models/network_response.dart';
import 'package:medical_app/presentation/state_holders/auth_controller.dart';

class NetworkCaller {
  NetworkCaller({http.Client? client}) : _client = client;

  final http.Client? _client;
  Future<NetworkResponse> getRequest(String url, {String? token}) =>
      _request(() => (_client?.get ?? http.get)(Uri.parse(url), headers: _headers(token)));

  Future<NetworkResponse> postRequest(
    String url, {
    Map<String, dynamic>? body,
    String? token,
    bool redirectOnUnauthorized = true,
  }) =>
      _request(
        () => (_client?.post ?? http.post)(
          Uri.parse(url),
          headers: _headers(token),
          body: jsonEncode(body),
        ),
        redirectOnUnauthorized: redirectOnUnauthorized,
      );

  Map<String, String> _headers(String? token) {
    final session = token ?? AuthController.token;
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (session != null && session.isNotEmpty) 'token': session,
    };
  }

  Future<NetworkResponse> _request(
    Future<http.Response> Function() send, {
    bool redirectOnUnauthorized = true,
  }) async {
    try {
      final response = await send().timeout(const Duration(seconds: 12));
      if (response.statusCode == 401 && redirectOnUnauthorized) {
        unawaited(AuthController.goToLogIn());
      }
      if (response.statusCode == 429) {
        return _failure('Too many attempts. Try again in a minute.', 429);
      }
      if (response.statusCode >= 500 && response.statusCode != 503) {
        return _failure('The server could not complete your request.', response.statusCode);
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return _failure('The server returned an unexpected response.', response.statusCode);
      }
      final success = response.statusCode == 200 && decoded['msg'] == 'success';
      final errors = decoded['errors'];
      final fieldError = errors is Map && errors.isNotEmpty ? errors.values.first : null;
      final detail = fieldError is List && fieldError.isNotEmpty
          ? fieldError.first
          : decoded['data'] is String
              ? decoded['data']
              : decoded['message'];
      return NetworkResponse(
        isSuccess: success,
        statusCode: response.statusCode,
        responseData: decoded,
        msg: !success && detail is String ? detail : 'Something went wrong.',
      );
    } on TimeoutException {
      return _failure('The server took too long to respond. Try again.');
    } on http.ClientException {
      return _failure('Could not connect to MEDBLOCKS. Check your connection.');
    } on FormatException {
      return _failure('The server returned an unreadable response.');
    }
  }

  NetworkResponse _failure(String message, [int status = 0]) => NetworkResponse(
        isSuccess: false,
        statusCode: status,
        responseData: const <String, dynamic>{},
        msg: message,
      );
}
