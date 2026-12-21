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
      for (final entry in message.entries) {
        final key = _formatKey(entry.key);
        if (entry.value is num) {
          output.write(' $key=${entry.value}');
        } else {
          output.write(' $key="${escape(entry.value)}"');
        }
      }
    } else if (message != null) {
      output.write(' msg="${escape(message)}"');
    }
    if (event.error != null) {
      output.write(' error="${escape(event.error)}"');
    }

    return [output.toString()];
  }

  /// Escapes characters that would otherwise terminate a quoted logfmt value
  /// or split the record over multiple lines.
  ///
  /// Override to customize how keys and values are escaped.
  String escape(Object? value) => '$value'
      .replaceAll(r'\', r'\\')
      .replaceAll('"', r'\"')
      .replaceAll('\n', r'\n')
      .replaceAll('\r', r'\r');

  /// Keys are written bare unless they are empty or contain characters that
  /// are not allowed in an unquoted logfmt key, in which case they are quoted.
  String _formatKey(Object? key) {
    final raw = '$key';
    if (raw.isEmpty || _needsQuoting.hasMatch(raw)) {
      return '"${escape(key)}"';
    }
    return escape(key);
  }

  static final _needsQuoting = RegExp(r'[\s="\\]');
}
