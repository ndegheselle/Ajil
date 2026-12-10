/// Set with `--dart-define=API_URL=…`. The default is a PocketBase running on this machine.
String get apiUrl => const String.fromEnvironment('API_URL', defaultValue: 'http://127.0.0.1:8090');
