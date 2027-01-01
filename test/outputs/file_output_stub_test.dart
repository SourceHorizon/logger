import 'dart:convert';
import 'dart:io';

import 'package:logger/src/outputs/file_output_stub.dart';
import 'package:test/test.dart';

void main() {
  group('FileOutput stub', () {
    test('stub files do not import dart:io or dart:html', () {
      final stubPaths = [
        'lib/src/outputs/file_output_stub.dart',
        'lib/src/outputs/advanced_file_output_stub.dart',
      ];
      final forbiddenImport = RegExp(r'''import\s+['"]dart:(io|html)['"]''');

      for (final path in stubPaths) {
        final source = File(path).readAsStringSync();
        expect(
          source,
          isNot(matches(forbiddenImport)),
          reason: '$path must not import dart:io or dart:html',
        );
      }
    });

    test('constructor throws UnsupportedError', () {
      expect(
        () => FileOutput(file: Object()),
        throwsUnsupportedError,
      );
    });

    test(
        'accepts dynamic file with optional arguments and throws UnsupportedError',
        () {
      expect(
        () => FileOutput(
          file: 'test.log',
          overrideExisting: true,
          encoding: ascii,
        ),
        throwsUnsupportedError,
      );
    });
  });
}
