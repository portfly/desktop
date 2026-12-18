import 'package:portfly_cli/src/args.dart';
import 'package:portfly_cli/src/context.dart';
import 'package:test/test.dart';

void main() {
  group('Args.parse', () {
    test('reads positionals, flags and options in any order', () {
      final args = Args.parse(['UXC', '--port', 'shop', '--all', 'more'], flags: {'all'}, options: {'port'});
      expect(args.positional, ['UXC', 'more']);
      expect(args.flag('all'), isTrue);
      expect(args.option('port'), 'shop');
    });

    test('supports --name=value, short names and joined short values', () {
      final args = Args.parse(['-p', 'shop', '--limit=5', '-ay', '-gdone'], flags: {'all', 'yes'}, options: {'port', 'limit', 'group'});
      expect(args.option('port'), 'shop');
      expect(args.number('limit'), 5);
      expect(args.flag('all') && args.flag('yes'), isTrue);
      expect(args.option('group'), 'done');
    });

    test('keeps everything after -- and a lone - as positionals', () {
      final args = Args.parse(['send', '-', '--', '--not-an-option'], options: {'port'});
      expect(args.positional, ['send', '-', '--not-an-option']);
    });

    test('global flags work for every command', () {
      final args = Args.parse(['--json', '--no-color', '-h']);
      expect(args.flag('json') && args.flag('no-color') && args.flag('help'), isTrue);
    });

    test('rejects unknown options, missing values and bad numbers', () {
      Matcher usage(String text) => throwsA(isA<CliError>().having((e) => e.code, 'code', 64).having((e) => e.message, 'message', contains(text)));
      expect(() => Args.parse(['--bogus']), usage('Unknown option: --bogus'));
      expect(() => Args.parse(['-x']), usage('Unknown option: -x'));
      expect(() => Args.parse(['--port'], options: {'port'}), usage('--port needs a value'));
      expect(() => Args.parse(['--all=1'], flags: {'all'}), usage('takes no value'));
      expect(() => Args.parse(['-n', '0'], options: {'limit'}).number('limit'), usage('positive number'));
    });

    test('rest joins the title words', () {
      expect(Args.parse(['Fix', 'the', 'login']).rest(0), 'Fix the login');
    });
  });

  group('window', () {
    test('today starts at local midnight, in UTC', () {
      final (since, until) = window(Args.parse(['--today'], flags: {'today'}));
      final now = DateTime.now();
      expect(DateTime.parse(since!), DateTime(now.year, now.month, now.day).toUtc());
      expect(until, isNull);
    });

    test('week starts on Monday', () {
      final (since, _) = window(Args.parse(['--week'], flags: {'week'}));
      expect(DateTime.parse(since!).toLocal().weekday, DateTime.monday);
    });

    test('until a date includes that whole day', () {
      final (since, until) = window(Args.parse(['--since', '2026-12-01', '--until', '2026-12-15'], options: {'since', 'until'}));
      expect(DateTime.parse(since!), DateTime(2026, 12, 1).toUtc());
      expect(DateTime.parse(until!), DateTime(2026, 12, 16).toUtc());
    });

    test('a wrong date is a usage error', () {
      expect(() => window(Args.parse(['--since', 'yesterday'], options: {'since'})), throwsA(isA<CliError>().having((e) => e.code, 'code', 64)));
    });
  });
}
