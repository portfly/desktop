import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

class Term {
  Term({required this.json, required bool noColor})
    : color = !noColor &&
          !Platform.environment.containsKey('NO_COLOR') &&
          stdout.hasTerminal &&
          stdout.supportsAnsiEscapes;

  final bool json;
  final bool color;

  int get width => stdout.hasTerminal ? stdout.terminalColumns : 0;

  String _style(String text, String code) => color && text.isNotEmpty ? '\x1B[${code}m$text\x1B[0m' : text;

  String bold(String text) => _style(text, '1');

  String dim(String text) => _style(text, '2');

  String red(String text) => _style(text, '31');

  String green(String text) => _style(text, '32');

  String yellow(String text) => _style(text, '33');

  String cyan(String text) => _style(text, '36');

  void line([String text = '']) => stdout.writeln(text);

  void printJson(Object? data) => stdout.writeln(const JsonEncoder.withIndent('  ').convert(data));

  void fields(List<(String, String)> rows) {
    final rowsWithValue = rows.where((r) => r.$2.isNotEmpty).toList();
    final label = rowsWithValue.fold(0, (w, r) => r.$1.length > w ? r.$1.length : w);
    for (final (name, value) in rowsWithValue) {
      line('${dim(name.padRight(label))}  $value');
    }
  }

  void table(List<List<String>> rows, {List<String>? header, int? flex, List<String Function(String)?> styles = const []}) {
    if (rows.isEmpty) return;
    final columns = rows.first.length;
    final widths = List.generate(columns, (i) {
      var w = header == null ? 0 : header[i].length;
      for (final row in rows) {
        if (row[i].length > w) w = row[i].length;
      }
      return w;
    });
    final stretch = flex ?? columns - 1;
    final total = width;
    if (total > 0) {
      final others = widths.asMap().entries.where((e) => e.key != stretch).fold(0, (s, e) => s + e.value + 2);
      final room = total - others - 1;
      if (room >= 12 && widths[stretch] > room) widths[stretch] = room;
    }
    String render(List<String> row, {bool head = false}) {
      final cells = <String>[];
      for (var i = 0; i < columns; i++) {
        var text = clip(row[i], widths[i]);
        final pad = i == columns - 1 ? '' : ' ' * (widths[i] - text.length);
        final style = head ? dim : (i < styles.length ? styles[i] : null);
        text = style == null ? text : style(text);
        cells.add('$text$pad');
      }
      return cells.join('  ').trimRight();
    }

    if (header != null) line(render(header, head: true));
    for (final row in rows) {
      line(render(row));
    }
  }
}

String oneLine(Object? text) => '${text ?? ''}'.replaceAll(RegExp(r'\s+'), ' ').trim();

String clip(String text, int max) => max > 1 && text.length > max ? '${text.substring(0, max - 1)}…' : text;

String duration(num? seconds) {
  final total = (seconds ?? 0).toInt();
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  if (h > 0) return '${h}h ${m.toString().padLeft(2, '0')}m';
  if (m > 0) return '${m}m';
  return total > 0 ? '${total}s' : '0m';
}

DateTime? parseTime(Object? value) => value is String ? DateTime.tryParse(value)?.toLocal() : null;

String ago(Object? value) {
  final time = parseTime(value);
  if (time == null) return '';
  final diff = DateTime.now().difference(time);
  if (diff.inSeconds < 60) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return date(time);
}

String date(DateTime time) =>
    '${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')}';

String clock(DateTime time) => '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

String size(num? bytes) {
  final b = (bytes ?? 0).toDouble();
  if (b >= 1 << 30) return '${(b / (1 << 30)).toStringAsFixed(1)} GB';
  if (b >= 1 << 20) return '${(b / (1 << 20)).toStringAsFixed(1)} MB';
  if (b >= 1 << 10) return '${(b / (1 << 10)).toStringAsFixed(0)} KB';
  return '${b.toInt()} B';
}

/// Windows konsolida UTF-8: ism va xabarlardagi harflar buzilmasin; chiqishda avvalgi kod sahifasi qaytadi.
void Function() useUtf8Console() {
  if (!Platform.isWindows) return () {};
  stdout.encoding = utf8;
  stderr.encoding = utf8;
  try {
    final kernel = DynamicLibrary.open('kernel32.dll');
    final getCp = kernel.lookupFunction<Uint32 Function(), int Function()>('GetConsoleOutputCP');
    final setCp = kernel.lookupFunction<Int32 Function(Uint32), int Function(int)>('SetConsoleOutputCP');
    final before = getCp();
    if (before == 0 || before == 65001 || setCp(65001) == 0) return () {};
    return () => setCp(before);
  } on Object {
    return () {};
  }
}
