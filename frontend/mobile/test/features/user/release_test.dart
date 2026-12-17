import 'package:ajil/features/user/models/release.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Release.label', () {
    test('names the version and the start of its commit', () {
      const release = Release(version: 'v1.4.0', commit: '0437f385980e16ea6fab45c0a0ccf5fcb8e3cf7e');
      expect(release.label, 'v1.4.0 (0437f38)');
    });

    test('names the version alone for an image built without its commit', () {
      expect(const Release(version: 'v1.4.0', commit: '').label, 'v1.4.0');
    });

    test('has none outside a deploy, where nothing names a version', () {
      expect(const Release(version: '', commit: '').label, isNull);
    });
  });
}
