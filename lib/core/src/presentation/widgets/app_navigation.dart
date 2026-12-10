import 'package:flutter/material.dart';

import '../../responsive/device_type.dart';
import '../../responsive/responsive.dart';
import '../../theme/theme.dart';
import 'app_surface.dart';

class AppNavDestination {
  const AppNavDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final IconData? selectedIcon;
  final int badgeCount;
}

class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.header,
    this.footer,
    this.width = 264,
    this.showBorder = true,
  });

  final List<AppNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget? header;
  final Widget? footer;
  final double width;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: palette.surface,
        border: showBorder
            ? BorderDirectional(end: BorderSide(color: palette.border))
            : null,
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (header != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: header,
              ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                itemCount: destinations.length,
                separatorBuilder: (context, index) {
                  return const SizedBox(height: AppSpacing.xs);
                },
                itemBuilder: (context, index) {
                  return _SidebarItem(
                    destination: destinations[index],
                    selected: index == selectedIndex,
                    onTap: () => onSelected(index),
                  );
                },
              ),
            ),
            if (footer != null)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: footer,
              ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AppNavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = selected ? palette.onPrimaryContainer : palette.textSecondary;
    return AppSurface(
      onTap: onTap,
      semanticLabel: destination.badgeCount > 0
          ? '${destination.label}, ${destination.badgeCount}'
          : destination.label,
      selected: selected,
      asControl: true,
      excludeChildSemantics: true,
      borderRadius: context.shape.buttonRadius,
      color: selected ? palette.primaryContainer : Colors.transparent,
      gradient: selected
          ? LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: <Color>[
                palette.primaryContainer,
                palette.primaryContainer.withValues(alpha: 0.35),
              ],
            )
          : null,
      pressedScale: 0.98,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: <Widget>[
          AnimatedContainer(
            duration: AppMotion.scaled(context, AppDurations.normal),
            curve: AppCurves.springSnappy,
            width: selected ? 3 : 0,
            height: 20,
            margin: EdgeInsetsDirectional.only(
              end: selected ? AppSpacing.sm : 0,
            ),
            decoration: BoxDecoration(
              gradient: context.effects.brandGradient,
              borderRadius: context.shape.pillRadius,
            ),
          ),
          Icon(
            selected
                ? (destination.selectedIcon ?? destination.icon)
                : destination.icon,
            color: selected ? palette.accent : palette.textSecondary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              destination.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.labelLarge.copyWith(color: color),
            ),
          ),
          if (destination.badgeCount > 0)
            DecoratedBox(
              decoration: BoxDecoration(
                color: palette.danger.main,
                borderRadius: context.shape.pillRadius,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                child: Text(
                  destination.badgeCount > 99
                      ? '99+'
                      : '${destination.badgeCount}',
                  style: AppTextStyles.tabular(
                    context.textStyles.labelSmall.copyWith(
                      color: palette.danger.onMain,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.header,
    this.footer,
    this.closeOnSelect = true,
  });

  final List<AppNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget? header;
  final Widget? footer;
  final bool closeOnSelect;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: AppSidebar(
        destinations: destinations,
        selectedIndex: selectedIndex,
        header: header,
        footer: footer,
        showBorder: false,
        width: double.infinity,
        onSelected: (index) {
          if (closeOnSelect) {
            Navigator.of(context).maybePop();
          }
          onSelected(index);
        },
      ),
    );
  }
}

class AppAdaptiveScaffold extends StatelessWidget {
  const AppAdaptiveScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.sidebarHeader,
    this.sidebarFooter,
    this.sidebarWidth = 264,
  }) : assert(destinations.length >= 2);

  final List<AppNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? sidebarHeader;
  final Widget? sidebarFooter;
  final double sidebarWidth;

  Widget _icon(AppNavDestination destination, {required bool selected}) {
    final data = selected
        ? (destination.selectedIcon ?? destination.icon)
        : destination.icon;
    final icon = Icon(data);
    if (destination.badgeCount <= 0) {
      return icon;
    }
    return Badge.count(count: destination.badgeCount, child: icon);
  }

  @override
  Widget build(BuildContext context) {
    final type = Responsive.deviceType(context);
    switch (type) {
      case DeviceType.mobile:
        return Scaffold(
          appBar: appBar,
          body: SafeArea(top: appBar == null, bottom: false, child: body),
          floatingActionButton: floatingActionButton,
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: onSelected,
            destinations: <Widget>[
              for (final destination in destinations)
                NavigationDestination(
                  icon: _icon(destination, selected: false),
                  selectedIcon: _icon(destination, selected: true),
                  label: destination.label,
                ),
            ],
          ),
        );
      case DeviceType.tablet:
        return Scaffold(
          appBar: appBar,
          floatingActionButton: floatingActionButton,
          body: Row(
            children: <Widget>[
              SafeArea(
                child: NavigationRail(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onSelected,
                  labelType: NavigationRailLabelType.all,
                  leading: sidebarHeader,
                  trailing: sidebarFooter,
                  destinations: <NavigationRailDestination>[
                    for (final destination in destinations)
                      NavigationRailDestination(
                        icon: _icon(destination, selected: false),
                        selectedIcon: _icon(destination, selected: true),
                        label: Text(destination.label),
                      ),
                  ],
                ),
              ),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: context.palette.border,
              ),
              Expanded(child: body),
            ],
          ),
        );
      case DeviceType.desktop:
        return Scaffold(
          appBar: appBar,
          floatingActionButton: floatingActionButton,
          body: Row(
            children: <Widget>[
              AppSidebar(
                destinations: destinations,
                selectedIndex: selectedIndex,
                onSelected: onSelected,
                header: sidebarHeader,
                footer: sidebarFooter,
                width: sidebarWidth,
              ),
              Expanded(child: body),
            ],
          ),
        );
    }
  }
}
