import '../../localization/app_localizations.dart';
import 'validator_type.dart';

abstract final class Validators {
  static final RegExp _emailPattern = RegExp(
    r'^[\w.\-+]+@([\w\-]+\.)+[a-zA-Z]{2,}$',
  );
  static final RegExp _digitsPattern = RegExp(r'^\d+(\.\d+)?$');
  static final RegExp _phonePattern = RegExp(r'^\+?[0-9]{7,15}$');
  static final RegExp _uppercasePattern = RegExp(r'[A-Z]');
  static final RegExp _lowercasePattern = RegExp(r'[a-z]');
  static final RegExp _digitPattern = RegExp(r'[0-9]');
  static final RegExp _specialPattern = RegExp(r'[^A-Za-z0-9]');

  static String? Function(String?) of(
    ValidatorType type, {
    int? minLength,
    String? other,
    AppLocalizations? l10n,
  }) {
    return (String? value) {
      return switch (type) {
        ValidatorType.email => email(value, l10n: l10n),
        ValidatorType.password => password(value, l10n: l10n),
        ValidatorType.easyPassword => easyPassword(value, l10n: l10n),
        ValidatorType.number => number(value, l10n: l10n),
        ValidatorType.phoneNumber => phoneNumber(value, l10n: l10n),
        ValidatorType.required => required(value, l10n: l10n),
        ValidatorType.minLength => Validators.minLength(
          value,
          minLength ?? 1,
          l10n: l10n,
        ),
        ValidatorType.confirmPassword => confirmPassword(
          value,
          other,
          l10n: l10n,
        ),
      };
    };
  }

  static String? email(String? value, {AppLocalizations? l10n}) {
    if (value == null || value.trim().isEmpty) {
      return l10n?.text('validator.required') ?? 'This field is required';
    }
    if (!_emailPattern.hasMatch(value.trim())) {
      return l10n?.text('validator.email') ?? 'Please enter a valid email';
    }
    return null;
  }

  static String? password(String? value, {AppLocalizations? l10n}) {
    if (value == null || value.isEmpty) {
      return l10n?.text('validator.required') ?? 'This field is required';
    }
    if (value.length < 8) {
      return l10n?.text('validator.password') ??
          'Password must be at least 8 characters';
    }
    if (!_uppercasePattern.hasMatch(value) ||
        !_lowercasePattern.hasMatch(value) ||
        !_digitPattern.hasMatch(value) ||
        !_specialPattern.hasMatch(value)) {
      return l10n?.text('validator.password') ??
          'Password must include uppercase, lowercase, number and special character';
    }
    return null;
  }

  static String? easyPassword(String? value, {AppLocalizations? l10n}) {
    if (value == null || value.length < 8) {
      return l10n?.text('validator.password') ??
          'Password must be at least 8 characters';
    }
    return null;
  }

  static String? number(String? value, {AppLocalizations? l10n}) {
    if (value == null || value.trim().isEmpty) {
      return l10n?.text('validator.required') ?? 'This field is required';
    }
    if (!_digitsPattern.hasMatch(value.trim())) {
      return l10n?.text('validator.number') ?? 'Please enter a valid number';
    }
    return null;
  }

  static String? phoneNumber(String? value, {AppLocalizations? l10n}) {
    if (value == null || value.trim().isEmpty) {
      return l10n?.text('validator.required') ?? 'This field is required';
    }
    if (!_phonePattern.hasMatch(value.trim())) {
      return l10n?.text('validator.phone') ?? 'Please enter a valid number';
    }
    return null;
  }

  static String? required(String? value, {AppLocalizations? l10n}) {
    if (value == null || value.trim().isEmpty) {
      return l10n?.text('validator.required') ?? 'This field is required';
    }
    return null;
  }

  static String? minLength(
    String? value,
    int length, {
    AppLocalizations? l10n,
  }) {
    if (value == null || value.length < length) {
      return (l10n?.text('validator.minLength') ??
              'Must be at least {length} characters')
          .replaceAll('{length}', '$length');
    }
    return null;
  }

  static String? confirmPassword(
    String? value,
    String? other, {
    AppLocalizations? l10n,
  }) {
    if (value == null || value.isEmpty) {
      return l10n?.text('validator.required') ?? 'This field is required';
    }
    if (value != other) {
      return l10n?.text('validator.passwordConfirm') ??
          'Passwords do not match';
    }
    return null;
  }
}
