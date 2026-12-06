import 'dart:convert';
import 'package:http/http.dart' as http;

/// Typed exception thrown when a REST call fails or simulated error mode is active.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => statusCode != null ? 'HTTP $statusCode: $message' : message;
}

/// HTTP REST client communicating with the Dart backend (embedded or standalone).
class ApiClient {
  ApiClient({
    required this.httpClient,
    required this.baseUrlProvider,
    required this.simulateErrorProvider,
  });

  final http.Client httpClient;
  final String Function() baseUrlProvider;
  final bool Function() simulateErrorProvider;

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final base = baseUrlProvider().replaceAll(RegExp(r'/+$'), '');
    final parsed = Uri.parse('$base$path');
    if (queryParameters == null || queryParameters.isEmpty) return parsed;
    return parsed.replace(queryParameters: queryParameters);
  }

  void _checkSimulatedFailure() {
    if (simulateErrorProvider()) {
      throw const ApiException('Simulated network outage. Tap Retry or disable simulation in Settings.');
    }
  }

  Future<dynamic> getJson(String path, {Map<String, String>? query}) async {
    _checkSimulatedFailure();
    try {
      final response = await httpClient
          .get(_uri(path, query))
          .timeout(const Duration(seconds: 8));
      return _decodeOrThrow(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Network request failed: $e');
    }
  }

  Future<dynamic> postJson(String path, Map<String, dynamic> body) async {
    _checkSimulatedFailure();
    try {
      final response = await httpClient
          .post(
            _uri(path),
            headers: {'content-type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));
      return _decodeOrThrow(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Network request failed: $e');
    }
  }

  Future<dynamic> patchJson(String path, Map<String, dynamic> body) async {
    _checkSimulatedFailure();
    try {
      final response = await httpClient
          .patch(
            _uri(path),
            headers: {'content-type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));
      return _decodeOrThrow(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Network request failed: $e');
    }
  }

  dynamic _decodeOrThrow(http.Response response) {
    final bodyText = response.body.trim();
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (bodyText.isEmpty) return null;
      return jsonDecode(bodyText);
    }
    var msg = 'Request failed';
    try {
      final err = jsonDecode(bodyText);
      if (err is Map && err['error'] != null) {
        msg = err['error'].toString();
      }
    } catch (_) {}
    throw ApiException(msg, statusCode: response.statusCode);
  }
}
