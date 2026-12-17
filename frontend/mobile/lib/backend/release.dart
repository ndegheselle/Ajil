// The version the app runs: the tag deployed, and the commit it was built from. On the web, the
// image's config.js sets both when the container starts, so one build runs on every environment;
// elsewhere, and under `flutter run`, they are `--dart-define=APP_VERSION=…` and `APP_COMMIT=…`
// (ADR 0039).
export 'package:ajil/backend/release_native.dart' if (dart.library.js_interop) 'package:ajil/backend/release_web.dart';
