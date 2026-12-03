import '../log_event.dart';
import '../log_level.dart';
import '../log_printer.dart';

/// Outputs a logfmt message:
/// ```
/// level=debug msg="hi there" time="2015-03-26T01:27:38-04:00" animal=walrus number=8 tag=usum
/// ```
class LogfmtPrinter extends LogPrinter {
  static final levelPrefixes = {
    Level.trace: 'trace',
    Level.debug: 'debug',
    Level.info: 'info',
    Level.warning: 'warning',
    Level.error: 'error',
    Level.fatal: 'fatal',
  };

  @override
  List<String> log(LogEvent event) {
    var output = StringBuffer('level=${levelPrefixes[event.level]}');
    final message = event.message;
    if (message is Map) {
      message.entries.forEach((entry) {
        if (entry.value is num) {
          output.write(' ${entry.key}=${entry.value}');
        } else {
          output.write(' ${entry.key}="${_escape(entry.value)}"');
        }
      });
    } else if (message != null) {
      output.write(' msg="${_escape(message)}"');
    }
    if (event.error != null) {
      output.write(' error="${_escape(event.error)}"');
    }

    return [output.toString()];
  }

  /// Escapes characters that would otherwise terminate the quoted logfmt value
  /// or split the record over multiple lines.
  static String _escape(Object? value) => '$value'
      .replaceAll(r'\', r'\\')
      .replaceAll('"', r'\"')
      .replaceAll('\n', r'\n')
      .replaceAll('\r', r'\r');
}
