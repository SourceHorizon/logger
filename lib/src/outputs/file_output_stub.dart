import 'dart:convert';

import '../log_output.dart';
import '../output_event.dart';

class FileOutput extends LogOutput {
  FileOutput({
    required dynamic file,
    bool overrideExisting = false,
    Encoding encoding = utf8,
  }) {
    throw UnsupportedError("Not supported on this platform.");
  }

  @override
  void output(OutputEvent event) {
    throw UnsupportedError("Not supported on this platform.");
  }
}
