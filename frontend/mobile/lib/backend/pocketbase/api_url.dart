// The API the app talks to. On the web, the image's config.js sets it when the container starts,
// so one build runs on every environment; elsewhere, and under `flutter run`, it is
// `--dart-define=API_URL=…`.
export 'package:ajil/backend/pocketbase/api_url_native.dart'
    if (dart.library.js_interop) 'package:ajil/backend/pocketbase/api_url_web.dart';
