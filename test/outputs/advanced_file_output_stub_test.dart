import 'dart:io';

import 'package:logger/src/outputs/advanced_file_output_stub.dart';
import 'package:test/test.dart';

class _TestStubSubclass extends AdvancedFileOutput {
  _TestStubSubclass({required super.path});

  @override
  Object createFile(String path) => Object();
}

void main() {
  group('AdvancedFileOutput stub', () {
    test('does not import dart:io or dart:html', () {
      final source = File('lib/src/outputs/advanced_file_output_stub.dart')
          .readAsStringSync();

      expect(source, isNot(contains("import 'dart:io'")));
      expect(source, isNot(contains('import "dart:io"')));
      expect(source, isNot(contains("import 'dart:html'")));
      expect(source, isNot(contains('import "dart:html"')));
    });

    test('constructor throws UnsupportedError', () {
      expect(
        () => AdvancedFileOutput(path: 'test.log'),
        throwsUnsupportedError,
      );
    });

    test('accepts dynamic fileSorter callback and throws UnsupportedError', () {
      expect(
        () => AdvancedFileOutput(
          path: 'logs',
          fileSorter: (a, b) => a.lengthSync().compareTo(b.lengthSync()),
        ),
        throwsUnsupportedError,
      );
    });

    test('subclass overriding createFile throws UnsupportedError on construct',
        () {
      expect(
        () => _TestStubSubclass(path: 'test.log'),
        throwsUnsupportedError,
      );
    });
  });
}
