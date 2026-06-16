import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

class MockUfcHttpClient extends http.BaseClient {
  MockUfcHttpClient({
    AssetBundle? bundle,
    this.latency = const Duration(milliseconds: 80),
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final Duration latency;

  static const Map<String, String> _assetRoutes = {
    '/events': 'assets/seeds/events.json',
    '/fighters': 'assets/seeds/athletes.json',
    '/news': 'assets/seeds/news.json',
    '/media': 'assets/seeds/media.json',
    '/rankings': 'assets/seeds/rankings.json',
  };

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    await Future<void>.delayed(latency);

    if (request.method != 'GET') {
      return _jsonResponse(
        statusCode: 405,
        body: {'message': 'Only GET is supported by the mock UFC API'},
        request: request,
      );
    }

    if (request.url.queryParameters['fail'] == 'true') {
      return _jsonResponse(
        statusCode: 503,
        body: {'message': 'UFC feed is unavailable'},
        request: request,
      );
    }

    final assetPath = _assetRoutes[request.url.path];
    if (assetPath == null) {
      return _jsonResponse(
        statusCode: 404,
        body: {'message': 'Unknown mock endpoint: ${request.url.path}'},
        request: request,
      );
    }

    final jsonBody = await _bundle.loadString(assetPath);
    return _streamedResponse(
      statusCode: 200,
      bytes: utf8.encode(jsonBody),
      request: request,
    );
  }

  http.StreamedResponse _jsonResponse({
    required int statusCode,
    required Map<String, Object?> body,
    required http.BaseRequest request,
  }) {
    return _streamedResponse(
      statusCode: statusCode,
      bytes: utf8.encode(jsonEncode(body)),
      request: request,
    );
  }

  http.StreamedResponse _streamedResponse({
    required int statusCode,
    required List<int> bytes,
    required http.BaseRequest request,
  }) {
    return http.StreamedResponse(
      Stream<List<int>>.value(bytes),
      statusCode,
      request: request,
      headers: const {'content-type': 'application/json; charset=utf-8'},
    );
  }
}
