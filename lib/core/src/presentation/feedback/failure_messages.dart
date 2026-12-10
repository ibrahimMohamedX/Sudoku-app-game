import '../../errors/failure.dart';
import '../../localization/app_localizations.dart';

extension FailureLocalization on Failure {
  String localized(AppLocalizations l10n) {
    return switch (this) {
      NetworkFailure() =>
        message == 'Secure connection failed'
            ? l10n.text('error.secure')
            : l10n.text('error.network'),
      TimeoutFailure() => l10n.text('error.timeout'),
      ParseFailure() => l10n.text('error.parse'),
      CancelFailure() => l10n.text('error.cancelled'),
      UnknownFailure() => l10n.text('error.unknown'),
      ServerFailure() || AuthFailure() => _serverMessage(this, l10n),
    };
  }
}

String _serverMessage(Failure failure, AppLocalizations l10n) {
  if (failure.message != Failure.fallbackMessageFor(failure.statusCode)) {
    return failure.message;
  }
  final code = failure.statusCode;
  final key = code >= 500 ? 'error.http.5xx' : 'error.http.$code';
  final translated = l10n.text(key);
  if (translated != key) {
    return translated;
  }
  if (failure.message == 'Request failed') {
    return l10n.text('error.http.default');
  }
  return failure.message;
}
