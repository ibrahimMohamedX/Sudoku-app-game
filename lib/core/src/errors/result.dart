import 'failure.dart';

sealed class Result<T> {
  const Result();

  R when<R>({
    required R Function(T value) success,
    required R Function(Failure failure) failure,
  }) {
    final result = this;
    if (result is Ok<T>) {
      return success(result.value);
    }
    if (result is Err<T>) {
      return failure(result.failure);
    }
    throw StateError('Unhandled Result subtype: $runtimeType');
  }

  R? whenOrNull<R>({
    R Function(T value)? success,
    R Function(Failure failure)? failure,
  }) {
    final result = this;
    if (result is Ok<T>) {
      return success?.call(result.value);
    }
    if (result is Err<T>) {
      return failure?.call(result.failure);
    }
    return null;
  }

  T? get valueOrNull {
    final result = this;
    if (result is Ok<T>) {
      return result.value;
    }
    return null;
  }

  Failure? get failureOrNull {
    final result = this;
    if (result is Err<T>) {
      return result.failure;
    }
    return null;
  }

  bool get isSuccess => this is Ok<T>;

  bool get isFailure => this is Err<T>;
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;

  @override
  String toString() => 'Ok<$T>($value)';
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;

  @override
  String toString() => 'Err<$T>($failure)';
}
