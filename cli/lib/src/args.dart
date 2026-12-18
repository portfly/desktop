class CliError implements Exception {
  const CliError(this.message, [this.code = 1]);

  const CliError.usage(this.message) : code = 64;

  final String message;
  final int code;
}

const globalFlags = {'help', 'json', 'no-color'};

const shortNames = {
  'h': 'help',
  'p': 'port',
  'g': 'group',
  'n': 'limit',
  'a': 'all',
  'y': 'yes',
  's': 'search',
  'u': 'user',
  't': 'task',
  'd': 'desc',
  'f': 'follow',
};

class Args {
  Args._(this.positional, this._flags, this._options);

  final List<String> positional;
  final Set<String> _flags;
  final Map<String, String> _options;

  bool flag(String name) => _flags.contains(name);

  String? option(String name) => _options[name];

  bool get hasOptions => _options.isNotEmpty;

  String? at(int index) => index < positional.length ? positional[index] : null;

  String rest(int from) => positional.skip(from).join(' ').trim();

  int? number(String name) {
    final value = _options[name];
    if (value == null) return null;
    final parsed = int.tryParse(value);
    if (parsed == null || parsed < 1) throw CliError.usage('--$name must be a positive number.');
    return parsed;
  }

  String require(int index, String what) {
    final value = at(index);
    if (value == null || value.isEmpty) throw CliError.usage('Missing $what.');
    return value;
  }

  static Args parse(List<String> raw, {Set<String> flags = const {}, Set<String> options = const {}}) {
    final allFlags = {...globalFlags, ...flags};
    final positional = <String>[];
    final found = <String>{};
    final values = <String, String>{};

    void take(String name, String? inline, Iterator<String> rest) {
      if (allFlags.contains(name)) {
        if (inline != null) throw CliError.usage('--$name takes no value.');
        found.add(name);
      } else if (options.contains(name)) {
        final value = inline ?? (rest.moveNext() ? rest.current : null);
        if (value == null) throw CliError.usage('--$name needs a value.');
        values[name] = value;
      } else {
        throw CliError.usage('Unknown option: --$name');
      }
    }

    final items = raw.iterator;
    var onlyPositional = false;
    while (items.moveNext()) {
      final item = items.current;
      if (onlyPositional || item == '-' || !item.startsWith('-') || RegExp(r'^-\d').hasMatch(item)) {
        positional.add(item);
      } else if (item == '--') {
        onlyPositional = true;
      } else if (item.startsWith('--')) {
        final at = item.indexOf('=');
        take(at < 0 ? item.substring(2) : item.substring(2, at), at < 0 ? null : item.substring(at + 1), items);
      } else {
        final letters = item.substring(1);
        for (var i = 0; i < letters.length; i++) {
          final name = shortNames[letters[i]];
          if (name == null) throw CliError.usage('Unknown option: -${letters[i]}');
          if (options.contains(name)) {
            take(name, i + 1 < letters.length ? letters.substring(i + 1) : null, items);
            break;
          }
          take(name, null, items);
        }
      }
    }
    return Args._(positional, found, values);
  }
}
