import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../localization/app_localizations.dart';
import '../presentation/animations/app_reveal.dart';
import '../presentation/animations/status_icon.dart';
import '../theme/theme.dart';
import 'route_spec.dart';

abstract final class CorePages {
  static RouteSpec notFound({String path = '/not-found', String? name}) {
    return GoRouteSpec(
      path: path,
      name: name,
      builder: (context, state) => const NotFoundPage(),
    );
  }
}

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key, this.homeLocation = '/'});

  final String homeLocation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AppReveal(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const AnimatedStatusIcon(
                  status: AppStatus.info,
                  icon: Icons.travel_explore_rounded,
                  size: AppSizes.statusBadge + 24,
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  l10n.text('notFound.title'),
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.text('notFound.message'),
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    final router = GoRouter.maybeOf(context);
                    if (router != null) {
                      if (router.canPop()) {
                        router.pop();
                      } else {
                        router.go(homeLocation);
                      }
                      return;
                    }
                    final navigator = Navigator.maybeOf(context);
                    if (navigator != null && navigator.canPop()) {
                      navigator.pop();
                    }
                  },
                  child: Text(l10n.text('notFound.action')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
