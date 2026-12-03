import 'package:logger/logger.dart';
import 'package:test/test.dart';

void main() {
  var printer = LogfmtPrinter();

  test('includes level', () {
    expect(
      printer.log(LogEvent(
        Level.debug,
        'some message',
        error: Exception('boom'),
        stackTrace: StackTrace.current,
      ))[0],
      contains('level=debug'),
    );
  });

  test('with a string message includes a msg key', () {
    expect(
      printer.log(LogEvent(
        Level.debug,
        'some message',
        error: Exception('boom'),
        stackTrace: StackTrace.current,
      ))[0],
      contains('msg="some message"'),
    );
  });

  test('includes random key=value pairs', () {
    var output = printer.log(LogEvent(
      Level.debug,
      {'a': 123, 'foo': 'bar baz'},
      error: Exception('boom'),
      stackTrace: StackTrace.current,
    ))[0];

    expect(output, contains('a=123'));
    expect(output, contains('foo="bar baz"'));
  });

  test('handles an error/exception', () {
    var output = printer.log(LogEvent(
      Level.debug,
      'some message',
      error: Exception('boom'),
      stackTrace: StackTrace.current,
    ))[0];
    expect(output, contains('error="Exception: boom"'));

    output = printer.log(LogEvent(
      Level.debug,
      'some message',
    ))[0];
    expect(output, isNot(contains('error=')));
  });

  test('escapes quotes, backslashes and newlines in values', () {
    var output = printer.log(LogEvent(
      Level.info,
      'say "hi"\\there\nnext',
      error: 'bad "err"',
    ))[0];
    expect(output, contains(r'msg="say \"hi\"\\there\nnext"'));
    expect(output, contains(r'error="bad \"err\""'));
    expect(output, isNot(contains('\n')));

    output = printer.log(LogEvent(Level.info, {'k': 'a"b'}))[0];
    expect(output, contains(r'k="a\"b"'));
  });

  test('non-string, non-map messages are not dropped', () {
    expect(printer.log(LogEvent(Level.info, 42))[0], contains('msg="42"'));
    expect(
        printer.log(LogEvent(Level.info, [1, 2]))[0], contains('msg="[1, 2]"'));
    expect(printer.log(LogEvent(Level.info, null))[0], isNot(contains('msg=')));
  });

  test('handles a stacktrace', () {}, skip: 'TODO');
}
