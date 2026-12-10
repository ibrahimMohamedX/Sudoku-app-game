import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

@immutable
class L10nKey {
  const L10nKey(this.key);

  final String key;

  String of(BuildContext context, {Map<String, Object?>? args}) {
    return AppLocalizations.of(context).text(key, args: args);
  }

  String plural(BuildContext context, int count, {Map<String, Object?>? args}) {
    return AppLocalizations.of(context).plural(key, count, args: args);
  }
}

abstract final class CoreL10n {
  static const L10nKey ok = L10nKey('app.ok');
  static const L10nKey cancel = L10nKey('app.cancel');
  static const L10nKey confirm = L10nKey('app.confirm');
  static const L10nKey close = L10nKey('app.close');
  static const L10nKey retry = L10nKey('app.retry');
  static const L10nKey loading = L10nKey('app.loading');
  static const L10nKey search = L10nKey('app.search');
  static const L10nKey save = L10nKey('app.save');
  static const L10nKey delete = L10nKey('app.delete');
  static const L10nKey back = L10nKey('app.back');
  static const L10nKey next = L10nKey('app.next');
  static const L10nKey done = L10nKey('app.done');
  static const L10nKey clear = L10nKey('app.clear');
  static const L10nKey dismiss = L10nKey('app.dismiss');
  static const L10nKey seeAll = L10nKey('app.seeAll');
  static const L10nKey stepOf = L10nKey('app.stepOf');
  static const L10nKey stateEmpty = L10nKey('state.empty');
  static const L10nKey stateError = L10nKey('state.error');
  static const L10nKey stateSuccess = L10nKey('state.success');
  static const L10nKey validatorRequired = L10nKey('validator.required');
  static const L10nKey validatorEmail = L10nKey('validator.email');
  static const L10nKey validatorMinLength = L10nKey('validator.minLength');
}

extension TypedLocalization on BuildContext {
  String trk(L10nKey key, {Map<String, Object?>? args}) {
    return key.of(this, args: args);
  }
}
