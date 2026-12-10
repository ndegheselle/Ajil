import 'dart:js_interop';

import 'package:ajil/backend/pocketbase/api_url_native.dart' as native;

/// `window.runtimeConfig`, set by config.js before the app starts (web/index.html).
@JS('runtimeConfig')
external _RuntimeConfig? get _runtimeConfig;

extension type _RuntimeConfig._(JSObject _) implements JSObject {
  external String? get apiUrl;
}

/// The image's config.js first; the dart-define when it sets none, as under `flutter run`.
String get apiUrl => _runtimeConfig?.apiUrl ?? native.apiUrl;
