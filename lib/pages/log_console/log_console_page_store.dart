import 'package:logging/logging.dart';
import 'package:mobx/mobx.dart';

part 'log_console_page_store.g.dart';

class LogConsolePageStore extends _LogConsolePageStore
    with _$LogConsolePageStore {}

abstract class _LogConsolePageStore with Store {
  // TODO: implement as an ObservableDeque
  final logs = ObservableList<LogRecord>();
  static const _bufferSize = 200;

  @action
  void addLog(LogRecord logRecord) {
    if (logs.length == _bufferSize) {
      logs.removeAt(0);
    }

    logs.add(logRecord);
  }

  static final _secretPattern = RegExp(
    r'(Bearer\s+[A-Za-z0-9\-._~+/]+=*|\bauth=[^&\s]+|eyJ[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]+)',
    caseSensitive: false,
  );

  String _redact(String input) =>
      input.replaceAll(_secretPattern, '[redacted]');

  List<String> stringified() {
    return logs.map(
      (log) {
        var str = '${log.time} $log';

        if (log.stackTrace != null) str += '\n${log.stackTrace}';

        return _redact(str);
      },
    ).toList();
  }
}
