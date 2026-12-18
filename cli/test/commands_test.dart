import 'package:portfly_cli/portfly_cli.dart';
import 'package:test/test.dart';

void main() {
  test('help and version work without signing in', () async {
    expect(await run(['--help']), 0);
    expect(await run(['help', 'task', 'add']), 0);
    expect(await run(['task', 'add', '-h']), 0);
    expect(await run(['-v']), 0);
  });

  test('every command has its own help', () async {
    for (final command in commands) {
      expect(await run([...command.name.split(' '), '--help']), 0, reason: command.name);
    }
  });

  test('wrong usage exits with 64', () async {
    expect(await run(['taks']), 64);
    expect(await run(['tasks', '--bogus']), 64);
    expect(await run(['help', 'nothing']), 64);
  });

  test('names and aliases are unique', () {
    final names = [for (final c in commands) ...[c.name, ...c.aliases]];
    expect(names.toSet().length, names.length);
  });
}
