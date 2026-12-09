/// The spacings forui's theme does not hold. Colours, radii, borders and font sizes come from
/// `context.theme`, built from `brand.dart`.
library;

/// Every padding and gap in the app is one of these: `check_architecture.dart` fails on a number
/// in an `EdgeInsets`, a `spacing:` or a spacer `SizedBox` anywhere else. A size — an image, a
/// picker's height — is not a spacing and stays where it is used.
abstract final class AppSpaces {
  static const xxs = 2.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 32.0;
  static const xxxl = 48.0;

  /// The gap between sibling elements.
  static const spacing = sm;

  /// The page's side gutter.
  static const page = lg;
}
