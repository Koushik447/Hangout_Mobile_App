
class Appconfig {

  static const String baseUrl = String.fromEnvironment(
    "baseUrl",
    defaultValue: 'https://steering-campus-descriptions-bundle.trycloudflare.com/api/v1',
  );

  /// Toggle to true for local dummy data demos; false when connecting to backend APIs.
  static const bool useDummyData = false;
}