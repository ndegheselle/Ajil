import 'dart:js_interop';

import 'package:ajil/backend/release_native.dart' as native;

/// `window.runtimeConfig`, set by config.js before the app starts (web/index.html).
@JS('runtimeConfig')
external _RuntimeConfig? get _runtimeConfig;

extension type _RuntimeConfig._(JSObject _) implements JSObject {
  external String? get version;
  external String? get commit;
}

/// The image's config.js first, empty outside a deploy; the dart-define when it sets none, as
/// under `flutter run`.
String get appVersion => _runtimeConfig?.version ?? native.appVersion;

String get appCommit => _runtimeConfig?.commit ?? native.appCommit;
