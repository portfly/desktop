import 'package:flutter_test/flutter_test.dart';
import 'package:portfly_app/features/settings/data/plan_rows.dart';
import 'package:portfly_app/features/settings/data/settings_models.dart';

void main() {
  test('parses sessions and decides whether the current one is trusted', () {
    final past = DateTime.now().subtract(const Duration(days: 1)).toUtc().toIso8601String();
    final future = DateTime.now().add(const Duration(days: 3)).toUtc().toIso8601String();
    Map<String, Object?> session(String id, bool current, String trusted) => {
      'id': id,
      'platform': 'Chrome',
      'ip': '1.2.3.4',
      'country': 'UZ',
      'is_mobile': false,
      'last_active': past,
      'current': current,
      'trusted_at': trusted,
    };
    final old = SecurityData(sessions: [DeviceSession.fromJson(session('a', true, past))], activity: const []);
    final fresh = SecurityData(
      sessions: [DeviceSession.fromJson(session('a', true, future)), DeviceSession.fromJson(session('b', false, past))],
      activity: const [],
    );
    expect(old.trusted, isTrue);
    expect(fresh.trusted, isFalse);
    expect(fresh.sessions.first.place, 'UZ · 1.2.3.4');
  });

  test('parses sign-in activity results', () {
    final event = SignInEvent.fromJson({
      'kind': 'reset',
      'when': '2030-01-02T10:00:00Z',
      'platform': '',
      'ip': '',
      'country': '',
      'is_mobile': false,
      'result': 'failed',
    });
    expect(event.reset, isTrue);
    expect(event.result, SignInResult.failed);
    expect(event.place, '');
  });

  test('decodes the TOTP QR data uri into svg', () {
    final setup = TotpSetup.fromJson({
      'secret': 'ABC',
      'uri': 'otpauth://totp/x',
      'qr': 'data:image/svg+xml;charset=utf-8,%3Csvg%20xmlns%3D%22http%3A%2F%2Fwww.w3.org%2F2000%2Fsvg%22%2F%3E',
    });
    expect(setup.svg, '<svg xmlns="http://www.w3.org/2000/svg"/>');
    expect(TotpSetup.fromJson({'qr': 'nonsense'}).svg, isNull);
  });

  test('parses phone link and unlink responses', () {
    final sent = PhoneCodeSent.fromJson({
      'masked_phone': '****44',
      'expires_in': 300,
      'resend_in': 60,
      'bot_url': 'https://t.me/bot?start=phone',
      'current_methods': ['telegram', 'session'],
    });
    expect(sent.currentMethods, ['telegram', 'session']);
    expect(sent.resendIn, 60);
    expect(
      PhoneUnlinkPending.fromJson({
        'current_methods': ['totp'],
        'resend_in': 0,
      }).currentMethods,
      ['totp'],
    );
  });

  test('formats byte limits', () {
    expect(formatBytes(512), '512 B');
    expect(formatBytes(5 * 1024 * 1024), '5 MB');
    expect(formatBytes(1536), '1.5 KB');
  });
}
