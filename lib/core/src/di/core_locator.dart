import 'package:get_it/get_it.dart';

class CoreLocator {
  CoreLocator._();

  static final GetIt instance = GetIt.asNewInstance();

  static Future<void> reset() async {
    await instance.reset(dispose: true);
  }
}
