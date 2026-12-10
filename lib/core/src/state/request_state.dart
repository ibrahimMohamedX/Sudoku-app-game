import '../errors/failure.dart';
import '../errors/result.dart';

sealed class RequestState<T> {
  const RequestState();

  factory RequestState.fromResult(Result<T> result) {
    return result.when<RequestState<T>>(
      success: (value) => RequestSuccess<T>(value),
      failure: (failure) => RequestFailure<T>(failure),
    );
  }

  bool get isLoading => this is RequestLoading<T>;

  bool get isSuccess => this is RequestSuccess<T>;

  bool get isFailure => this is RequestFailure<T>;

  T? get dataOrNull {
    final current = this;
    return current is RequestSuccess<T> ? current.data : null;
  }

  Failure? get failureOrNull {
    final current = this;
    return current is RequestFailure<T> ? current.failure : null;
  }

  R when<R>({
    required R Function() initial,
    required R Function() loading,
    required R Function(T data) success,
    required R Function(Failure failure) failure,
  }) {
    final current = this;
    return switch (current) {
      RequestInitial<T>() => initial(),
      RequestLoading<T>() => loading(),
      RequestSuccess<T>() => success(current.data),
      RequestFailure<T>() => failure(current.failure),
    };
  }
}

final class RequestInitial<T> extends RequestState<T> {
  const RequestInitial();
}

final class RequestLoading<T> extends RequestState<T> {
  const RequestLoading();
}

final class RequestSuccess<T> extends RequestState<T> {
  const RequestSuccess(this.data);

  final T data;
}

final class RequestFailure<T> extends RequestState<T> {
  const RequestFailure(this.failure);

  final Failure failure;
}
