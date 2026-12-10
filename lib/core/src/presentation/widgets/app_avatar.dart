import 'package:flutter/material.dart';

import '../../theme/theme.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.size = 40,
    this.status,
    this.backgroundColor,
  });

  final String? imageUrl;
  final String? name;
  final double size;
  final AppStatus? status;
  final Color? backgroundColor;

  static String initialsOf(String? name) {
    final value = name?.trim() ?? '';
    if (value.isEmpty) {
      return '';
    }
    final words = value.split(RegExp(r'\s+'));
    final first = String.fromCharCode(words.first.runes.first);
    if (words.length == 1) {
      return first.toUpperCase();
    }
    final second = String.fromCharCode(words.last.runes.first);
    return '$first$second'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final initials = initialsOf(name);
    final tint =
        backgroundColor ??
        (initials.isEmpty ? null : context.effects.categoricalColor(name!));
    final Gradient? gradient = tint == null || backgroundColor != null
        ? null
        : AppColorMath.linear(
            <Color>[
              AppColorMath.adjust(tint, lightness: 0.05, hue: -10),
              AppColorMath.adjust(tint, lightness: -0.05, hue: 12),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            steps: 4,
          );
    final onTint = tint == null
        ? palette.onPrimaryContainer
        : (AppColorMath.contrast(Colors.white, tint) >= 4.5
              ? Colors.white
              : const Color(0xFF0B1220));
    final fallback = Container(
      decoration: BoxDecoration(
        color: tint ?? palette.primaryContainer,
        gradient: gradient,
      ),
      alignment: Alignment.center,
      child: initials.isEmpty
          ? Icon(Icons.person_rounded, size: size * 0.55, color: onTint)
          : Text(
              initials,
              style: context.textStyles.labelLarge.copyWith(
                fontSize: size * 0.36,
                color: onTint,
              ),
            ),
    );
    final url = imageUrl;
    final Widget image = url == null || url.isEmpty
        ? fallback
        : Image.network(
            url,
            width: size,
            height: size,
            cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => fallback,
            frameBuilder: (context, child, frame, wasSynchronous) {
              if (wasSynchronous) {
                return child;
              }
              return AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: AppMotion.scaled(context, AppDurations.normal),
                child: child,
              );
            },
          );
    final dot = status;
    return Semantics(
      label: name,
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned.fill(child: ClipOval(child: image)),
            if (dot != null)
              PositionedDirectional(
                bottom: 0,
                end: 0,
                child: Container(
                  width: size * 0.28,
                  height: size * 0.28,
                  decoration: BoxDecoration(
                    color: palette.status(dot).main,
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.surface, width: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AppAvatarGroup extends StatelessWidget {
  const AppAvatarGroup({
    super.key,
    required this.avatars,
    this.max = 4,
    this.size = 36,
  });

  final List<AppAvatar> avatars;
  final int max;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final visible = avatars.take(max).toList();
    final extra = avatars.length - visible.length;
    Widget ring(Widget child) {
      return Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: palette.surface,
          shape: BoxShape.circle,
        ),
        child: child,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final avatar in visible)
          Align(
            widthFactor: 0.72,
            child: ring(
              AppAvatar(
                imageUrl: avatar.imageUrl,
                name: avatar.name,
                size: size,
                backgroundColor: avatar.backgroundColor,
              ),
            ),
          ),
        if (extra > 0)
          Align(
            widthFactor: 0.72,
            child: ring(
              Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.surfaceSunken,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '+$extra',
                  style: context.textStyles.labelMedium.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
