import 'package:http/http.dart' as http;
import 'package:ufc_app/network/mock_ufc_http_client.dart';

class UfcApiConfig {
  const UfcApiConfig._();

  static const useMockApi = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: true,
  );

  static const baseUrl = String.fromEnvironment(
    'UFC_API_BASE_URL',
    defaultValue: 'https://mock.ufc.local',
  );

  static Uri get baseUri {
    if (useMockApi) {
      return Uri.parse('https://mock.ufc.local');
    }
    return Uri.parse(baseUrl);
  }

  static http.Client createClient() {
    return useMockApi ? MockUfcHttpClient() : http.Client();
  }
}
