/// Build-time switches. Run against a real backend with:
///   flutter run --dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=https://api.example.com
abstract final class AppConfig {
  static const useMockApi = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: true,
  );
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://mock.notice101.local',
  );
}
