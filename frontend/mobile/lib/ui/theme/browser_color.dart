// The colour the browser paints around the app: on Android, the status bar and the task switcher's
// title bar. Only the web has one; elsewhere setting it does nothing.
export 'package:ajil/ui/theme/browser_color_native.dart'
    if (dart.library.js_interop) 'package:ajil/ui/theme/browser_color_web.dart';
