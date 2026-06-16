import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/network/api_result.dart';

class UfcApiService {
  UfcApiService({
    required http.Client client,
    Uri? baseUri,
    this.timeout = const Duration(seconds: 8),
  }) : _client = client,
       _baseUri = baseUri ?? Uri.parse('https://mock.ufc.local');

  final http.Client _client;
  final Uri _baseUri;
  final Duration timeout;

  Future<ApiResult<List<Event>>> fetchEvents({
    bool simulateFailure = false,
  }) async {
    return _fetchList<Event>(
      path: '/events',
      simulateFailure: simulateFailure,
      fromJson: Event.fromJson,
    );
  }

  Future<ApiResult<List<Athlete>>> fetchFighters({
    bool simulateFailure = false,
  }) async {
    return _fetchList<Athlete>(
      path: '/fighters',
      simulateFailure: simulateFailure,
      fromJson: Athlete.fromJson,
    );
  }

  Future<ApiResult<List<NewsArticle>>> fetchNews({
    bool simulateFailure = false,
  }) async {
    return _fetchList<NewsArticle>(
      path: '/news',
      simulateFailure: simulateFailure,
      fromJson: NewsArticle.fromJson,
    );
  }

  Future<ApiResult<List<T>>> _fetchList<T>({
    required String path,
    required T Function(Map<String, dynamic> json) fromJson,
    bool simulateFailure = false,
  }) async {
    try {
      final response = await _client
          .get(_endpoint(path, simulateFailure: simulateFailure))
          .timeout(timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return ApiFailure<List<T>>(
          'HTTP ${response.statusCode}: ${_errorMessage(response.body)}',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List<dynamic>) {
        return const ApiFailure('Expected a JSON list from the UFC API.');
      }

      final data = decoded
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
      return ApiSuccess<List<T>>(data);
    } on TimeoutException {
      return const ApiFailure('The UFC API request timed out.');
    } on FormatException catch (error) {
      return ApiFailure('Invalid JSON response: ${error.message}');
    } on Object catch (error) {
      return ApiFailure('Network request failed: $error');
    }
  }

  Uri _endpoint(String path, {required bool simulateFailure}) {
    final query = simulateFailure ? {'fail': 'true'} : null;
    return _baseUri.replace(path: path, queryParameters: query);
  }

  String _errorMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded['message'] as String? ?? body;
      }
    } on Object {
      return body;
    }
    return body;
  }

  void close() {
    _client.close();
  }
}
