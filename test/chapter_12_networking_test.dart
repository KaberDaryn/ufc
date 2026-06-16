import 'package:flutter_test/flutter_test.dart';
import 'package:ufc_app/network/api_result.dart';
import 'package:ufc_app/network/mock_ufc_http_client.dart';
import 'package:ufc_app/network/ufc_api_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Chapter 12 mock HTTP service parses UFC events', () async {
    final service = UfcApiService(client: MockUfcHttpClient());
    addTearDown(service.close);

    final result = await service.fetchEvents();

    expect(result, isA<ApiSuccess>());
    final events = (result as ApiSuccess).data as List;
    expect(events, isNotEmpty);
    expect(events.first.toString(), isNotEmpty);
  });

  test('Chapter 12 mock HTTP service exposes error responses', () async {
    final service = UfcApiService(client: MockUfcHttpClient());
    addTearDown(service.close);

    final result = await service.fetchEvents(simulateFailure: true);

    expect(result, isA<ApiFailure>());
    expect((result as ApiFailure).message, contains('HTTP 503'));
  });
}
