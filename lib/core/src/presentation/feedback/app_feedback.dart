import '../../errors/failure.dart';

abstract interface class AppFeedback {
  void success({required String message, String? title});

  void error({required String message, String? title});

  void warning({required String message, String? title});

  void info({required String message, String? title});

  void failure(Failure failure, {String? title});
}
