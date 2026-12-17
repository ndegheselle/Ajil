/// Set with `--dart-define=APP_VERSION=…`. No build sets it yet: empty.
String get appVersion => const String.fromEnvironment('APP_VERSION');

/// Set with `--dart-define=APP_COMMIT=…`. No build sets it yet: empty.
String get appCommit => const String.fromEnvironment('APP_COMMIT');
