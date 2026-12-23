import 'dart:convert';

import 'package:logger/logger.dart';
import 'package:test/test.dart';

const ansiEscapeLiteral = '\x1B';

class _WithToJson {
  final Object? Function() _toJson;

  _WithToJson(this._toJson);

  Object? toJson() => _toJson();

  @override
  String toString() => 'custom';
}

void main() {
  var event = LogEvent(
    Level.trace,
    'some message',
    error: 'some error',
    stackTrace: StackTrace.current,
  );

  var plainPrinter = SimplePrinter(colors: false, printTime: false);

  test('represent event on a single line (ignoring stacktrace)', () {
    var outputs = plainPrinter.log(event);

    expect(outputs, hasLength(1));
    expect(outputs[0], '[T]  some message  ERROR: some error');
  });

  group('color', () {
    test('print color', () {
      // `useColor` is detected but here we override it because we want to print
      // the ANSI control characters regardless for the test.
      var printer = SimplePrinter(colors: true);

      expect(printer.log(event)[0], contains(ansiEscapeLiteral));
    });

    test('toggle color', () {
      var printer = SimplePrinter(colors: false);

      expect(printer.log(event)[0], isNot(contains(ansiEscapeLiteral)));
    });
  });

  test('print time', () {
    var printer = SimplePrinter(printTime: true);

    expect(printer.log(event)[0], contains('TIME'));
  });

  test('does not print time', () {
    var printer = SimplePrinter(printTime: false);

    expect(printer.log(event)[0], isNot(contains('TIME')));
  });

  test('omits error when null', () {
    var withoutError = LogEvent(
      Level.debug,
      'some message',
      error: null,
      stackTrace: StackTrace.current,
    );
    var outputs = SimplePrinter().log(withoutError);

    expect(outputs[0], isNot(contains('ERROR')));
  });

  test('deal with Map type message', () {
    var withMap = LogEvent(
      Level.debug,
      {'foo': 123},
      error: 'some error',
      stackTrace: StackTrace.current,
    );

    expect(
      plainPrinter.log(withMap)[0],
      '[D]  {"foo":123}  ERROR: some error',
    );
  });

  test('deal with Iterable type message', () {
    var withIterable = LogEvent(
      Level.debug,
      [1, 2, 3, 4],
      error: 'some error',
      stackTrace: StackTrace.current,
    );

    expect(
      plainPrinter.log(withIterable)[0],
      '[D]  [1,2,3,4]  ERROR: some error',
    );
  });

  test('deal with Function type message', () {
    var expectedMessage = 'heavily computed Message';
    var withFunction = LogEvent(
      Level.debug,
      () => expectedMessage,
      error: 'some error',
      stackTrace: StackTrace.current,
    );

    expect(
      plainPrinter.log(withFunction)[0],
      '[D]  $expectedMessage  ERROR: some error',
    );
  });

  group('message that is not JSON encodable', () {
    String print(dynamic message) =>
        plainPrinter.log(LogEvent(Level.debug, message))[0];

    var date = DateTime.utc(2020);

    test('falls back to toString for values', () {
      expect(print({'at': date}), '[D]  {"at":"2020-01-01 00:00:00.000Z"}');
      expect(print([date, 1]), '[D]  ["2020-01-01 00:00:00.000Z",1]');
    });

    test('falls back to toString for NaN', () {
      expect(print([double.nan]), '[D]  ["NaN"]');
    }, testOn: 'vm'); // The SDK's JsonEncoder asserts on NaN when run as JS.

    test('falls back to toString for non-String keys and Sets', () {
      expect(print({1: 'one'}), '[D]  "{1: one}"');
      expect(print({1, 2}), '[D]  "{1, 2}"');
    });

    test('keeps toJson output next to values that need the fallback', () {
      var user = _WithToJson(() => {'id': 1});

      expect(print([user]), '[D]  [{"id":1}]');
      expect(
        print([user, date]),
        '[D]  [{"id":1},"2020-01-01 00:00:00.000Z"]',
      );
    });

    test('keeps every kind of encodable toJson output', () {
      var results = [
        null,
        true,
        'text',
        1.5,
        [1],
        <dynamic, dynamic>{'a': 1},
      ];

      expect(
        print([for (var result in results) _WithToJson(() => result)]),
        '[D]  [null,true,"text",1.5,[1],{"a":1}]',
      );
    });

    test('falls back to toString when toJson is unusable', () {
      var broken = _WithToJson(() => throw StateError('broken'));
      var returnsDate = _WithToJson(() => date);
      var returnsIntKey = _WithToJson(() => {1: 'one'});

      expect(
        print([broken, returnsDate, returnsIntKey]),
        '[D]  ["custom","custom","custom"]',
      );
    });

    test('still throws when toJson overflows the stack', () {
      Object? overflow() => _WithToJson(overflow).toJson();

      expect(
        () => print([_WithToJson(overflow)]),
        throwsA(isA<JsonUnsupportedObjectError>()),
      );
    });
  });
}
