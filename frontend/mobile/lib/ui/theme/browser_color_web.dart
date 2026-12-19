import 'dart:js_interop';
import 'dart:ui';

@JS('document')
external _Document get _document;

extension type _Document._(JSObject _) implements JSObject {
  external _NodeList querySelectorAll(String selectors);
}

extension type _NodeList._(JSObject _) implements JSObject {
  external int get length;
  external _Meta item(int index);
}

extension type _Meta._(JSObject _) implements JSObject {
  external set content(String value);
}

/// Paints every `theme-color` tag of web/index.html with [color], so the bar follows the theme
/// the app shows, the user's choice included, and not the device's.
///
/// The browser reads the first tag that applies, and index.html's come first: Flutter's own,
/// which it adds from `WidgetsApp.color`, comes after them and is never read.
void setBrowserColor(Color color) {
  final css = '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
  final tags = _document.querySelectorAll('meta[name="theme-color"]');
  for (var i = 0; i < tags.length; i++) {
    tags.item(i).content = css;
  }
}
