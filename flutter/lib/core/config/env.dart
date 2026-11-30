/// Central, configurable environment. Nothing in feature code should
/// hardcode a URL, schema version, or app-compat version (§4, §5).
///
/// Override at build time, e.g.:
///   flutter run --dart-define=CONTENT_BASE_URL=https://archive.javidan.app
class Env {
  Env._();

  /// Root of the remote content archive. NOT hardcoded through the app —
  /// every networking call goes through ContentApi, which reads this once.
  static const String contentBaseUrl = String.fromEnvironment(
    'CONTENT_BASE_URL',
    defaultValue: 'https://example.com/archive',
  );

  /// Schema version this build of the app understands. The sync engine
  /// refuses (gracefully) to apply manifests with an incompatible schema.
  static const int supportedSchemaVersion = 1;

  /// App version string surfaced in Settings → About and bug reports.
  static const String appVersion = '0.1.0';

  static const Duration networkTimeout = Duration(seconds: 15);
  static const Duration syncRetryBackoff = Duration(seconds: 4);
  static const int syncMaxRetries = 3;
}
