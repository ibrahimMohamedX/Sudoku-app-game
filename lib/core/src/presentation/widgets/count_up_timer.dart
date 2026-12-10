import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CountUpTimer extends StatefulWidget {
  const CountUpTimer._({
    super.key,
    required this.initialDuration,
    this.style,
    this.textAlign,
    this.onTick,
    this.autoStart = true,
  });

  factory CountUpTimer.fromString({
    Key? key,
    required String? value,
    TextStyle? style,
    TextAlign? textAlign,
    ValueChanged<Duration>? onTick,
    bool autoStart = true,
  }) {
    return CountUpTimer._(
      key: key,
      initialDuration: _parseString(value),
      style: style,
      textAlign: textAlign,
      onTick: onTick,
      autoStart: autoStart,
    );
  }

  factory CountUpTimer.fromMinutes({
    Key? key,
    required double? minutes,
    TextStyle? style,
    TextAlign? textAlign,
    ValueChanged<Duration>? onTick,
    bool autoStart = true,
  }) {
    return CountUpTimer._(
      key: key,
      initialDuration: _parseMinutes(minutes),
      style: style,
      textAlign: textAlign,
      onTick: onTick,
      autoStart: autoStart,
    );
  }

  factory CountUpTimer.fromDuration({
    Key? key,
    required Duration? duration,
    TextStyle? style,
    TextAlign? textAlign,
    ValueChanged<Duration>? onTick,
    bool autoStart = true,
  }) {
    return CountUpTimer._(
      key: key,
      initialDuration: duration ?? Duration.zero,
      style: style,
      textAlign: textAlign,
      onTick: onTick,
      autoStart: autoStart,
    );
  }

  final Duration initialDuration;
  final TextStyle? style;
  final TextAlign? textAlign;
  final ValueChanged<Duration>? onTick;
  final bool autoStart;

  @override
  State<CountUpTimer> createState() => _CountUpTimerState();

  static Duration _parseString(String? value) {
    if (value == null || value.trim().isEmpty) {
      return Duration.zero;
    }

    final parts = value.trim().split(':');

    if (parts.length != 3) {
      return Duration.zero;
    }

    final hours = int.tryParse(parts[0]);
    final minutes = int.tryParse(parts[1]);
    final seconds = int.tryParse(parts[2]);

    if (hours == null || minutes == null || seconds == null) {
      return Duration.zero;
    }

    return Duration(hours: hours, minutes: minutes, seconds: seconds);
  }

  static Duration _parseMinutes(double? minutes) {
    if (minutes == null || minutes.isNaN || minutes.isInfinite) {
      return Duration.zero;
    }

    return Duration(
      microseconds: (minutes * Duration.microsecondsPerMinute).round(),
    );
  }
}

class _CountUpTimerState extends State<CountUpTimer> {
  Timer? _timer;

  late Duration _duration;

  @override
  void initState() {
    super.initState();

    _duration = widget.initialDuration;

    if (widget.autoStart) {
      _startTimer();
    }
  }

  @override
  void didUpdateWidget(covariant CountUpTimer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialDuration != widget.initialDuration) {
      _duration = widget.initialDuration;

      _timer?.cancel();

      if (widget.autoStart) {
        _startTimer();
      }

      if (mounted) {
        setState(() {});
      }
    }
  }

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;

      setState(() {
        _duration += const Duration(seconds: 1);
      });

      widget.onTick?.call(_duration);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _formatDuration(_duration),
      style: widget.style,
      textAlign: widget.textAlign,
    );
  }
}

String getCurrentTimestamp() {
  return DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
}
