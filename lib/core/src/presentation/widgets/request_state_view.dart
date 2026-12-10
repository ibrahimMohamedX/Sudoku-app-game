import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../../state/request_state.dart';
import '../animations/app_state_switcher.dart';
import '../animations/skeleton.dart';
import '../feedback/failure_messages.dart';
import 'empty_data.dart';
import 'error_data.dart';

class RequestStateView<T> extends StatelessWidget {
  const RequestStateView({
    super.key,
    required this.state,
    required this.builder,
    this.loading,
    this.initial,
    this.empty,
    this.isEmpty,
    this.onRetry,
  });

  final RequestState<T> state;
  final Widget Function(BuildContext context, T data) builder;
  final Widget? loading;
  final Widget? initial;
  final Widget? empty;
  final bool Function(T data)? isEmpty;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final content = state.when<Widget>(
      initial: () => KeyedSubtree(
        key: const ValueKey<String>('initial'),
        child: initial ?? const SizedBox.shrink(),
      ),
      loading: () => KeyedSubtree(
        key: const ValueKey<String>('loading'),
        child:
            loading ?? SkeletonList(semanticLabel: l10n.text('state.loading')),
      ),
      success: (data) {
        final isEmptyData = isEmpty?.call(data) ?? false;
        return KeyedSubtree(
          key: ValueKey<String>(isEmptyData ? 'empty' : 'success'),
          child: isEmptyData
              ? (empty ?? const EmptyData())
              : builder(context, data),
        );
      },
      failure: (failure) => KeyedSubtree(
        key: const ValueKey<String>('failure'),
        child: ErrorData(message: failure.localized(l10n), onRetry: onRetry),
      ),
    );
    return AppStateSwitcher(child: content);
  }
}
