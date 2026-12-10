import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

extension CoreNavigation on BuildContext {
  Future<T?> pushRoute<T>(String location, {Object? extra}) {
    if (!mounted) {
      return Future<T?>.value();
    }
    return GoRouter.of(this).push<T>(location, extra: extra);
  }

  void goRoute(String location, {Object? extra}) {
    if (!mounted) {
      return;
    }
    GoRouter.of(this).go(location, extra: extra);
  }

  Future<T?> replaceRoute<T>(String location, {Object? extra}) {
    if (!mounted) {
      return Future<T?>.value();
    }
    return GoRouter.of(this).pushReplacement<T>(location, extra: extra);
  }

  void popRoute<T>([T? result]) {
    if (!mounted) {
      return;
    }
    GoRouter.of(this).pop<T>(result);
  }

  bool get canPopRoute {
    if (!mounted) {
      return false;
    }
    return GoRouter.of(this).canPop();
  }
}

class TypedRoute<TExtra> {
  const TypedRoute({required this.path, this.name});

  final String path;
  final String? name;

  Future<TResult?> push<TResult>(
    BuildContext context, {
    required TExtra extra,
  }) {
    return GoRouter.of(context).push<TResult>(location(extra), extra: extra);
  }

  void go(BuildContext context, {required TExtra extra}) {
    GoRouter.of(context).go(location(extra), extra: extra);
  }

  String location(Object? extra) => path;
}
