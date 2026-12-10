import 'failure.dart';

class ServerException implements Exception {
  final Failure failure;

  const ServerException(this.failure);

  @override
  String toString() => 'ServerException: $failure';
}
