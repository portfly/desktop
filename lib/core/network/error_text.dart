import '../../l10n/l10n.dart';
import 'api_exception.dart';

/// Server xabari allaqachon foydalanuvchi tilida keladi; bu yerda faqat server javob bermagan holatlar.
String errorText(AppLocalizations l10n, Object? error) {
  if (error is! ApiException) return l10n.errGeneric;
  if (error.message.isNotEmpty) return error.message;
  return switch (error.code) {
    'network' => l10n.errNetwork,
    'unauthorized' => l10n.errUnauthorized,
    'forbidden' => l10n.errForbidden,
    'not_found' => l10n.errNotFound,
    'too_many_requests' => l10n.errTooManyRequests,
    'server' => l10n.errServer,
    _ => l10n.errGeneric,
  };
}
