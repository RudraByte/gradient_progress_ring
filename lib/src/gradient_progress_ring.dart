import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Builds the content shown in the middle of a [GradientProgressRing].
///
/// [value] is the *currently displayed* progress (it moves smoothly while the
/// ring animates), so it can be used to render a live percentage label.
/// It is `null` when the ring is indeterminate.
typedef GradientProgressRingBuilder = Widget Function(
  BuildContext context,
  double? value,
);

/// A circular progress indicator drawn with a sweep gradient.
///
/// When [value] is non-null the ring is *determinate*: it fills clockwise from
/// [startAngle] and animates smoothly to every new value using [duration] and
/// [curve]. When [value] is `null` the ring is *indeterminate* and a gradient
/// arc spins continuously.
///
/// ```dart
/// GradientProgressRing(
///   value: 0.72,
///   size: 120,
///   strokeWidth: 12,
///   colors: const [Colors.purple, Colors.pink, Colors.orange],
///   builder: (context, value) => Text('${(value! * 100).round()}%'),
/// )
/// ```
class GradientProgressRing extends StatefulWidget {
  /// Creates a gradient progress ring.
  ///
  /// [value] must be `null` (indeterminate) or a number; it is clamped to
  /// the range 0.0–1.0. [colors] must contain at least two colors when given.
  const GradientProgressRing({
    super.key,
    required this.value,
    this.size = 64,
    this.strokeWidth = 8,
    this.colors,
    this.stops,
    this.trackColor,
    this.strokeCap = StrokeCap.round,
    this.startAngle = -math.pi / 2,
    this.duration = const Duration(milliseconds: 600),
    this.curve = Curves.easeOutCubic,
    this.indeterminateSweep = 0.3,
    this.indeterminatePeriod = const Duration(milliseconds: 1200),
    this.child,
    this.builder,
    this.semanticsLabel,
    this.semanticsValue,
  })  : assert(size > 0, 'size must be positive'),
        assert(strokeWidth > 0, 'strokeWidth must be positive'),
        assert(
          indeterminateSweep > 0 && indeterminateSweep < 1,
          'indeterminateSweep must be between 0 and 1 (exclusive)',
        ),
        assert(
          child == null || builder == null,
          'Provide either child or builder, not both',
        );

  /// Progress from 0.0 to 1.0, or `null` for an indeterminate spinner.
  /// Values outside 0.0–1.0 are clamped.
  final double? value;

  /// Width and height of the ring, in logical pixels.
  final double size;

  /// Thickness of the ring, in logical pixels.
  final double strokeWidth;

  /// Gradient colors, painted along the progress arc from its start to its
  /// end. Defaults to the theme's primary → tertiary colors.
  final List<Color>? colors;

  /// Optional gradient stops (0.0–1.0), one per color.
  final List<double>? stops;

  /// Color of the unfilled track behind the progress arc. Defaults to a
  /// faint version of the theme's primary color. Use
  /// `Color(0x00000000)` to hide the track.
  final Color? trackColor;

  /// Shape of the arc's ends. Defaults to [StrokeCap.round].
  final StrokeCap strokeCap;

  /// Angle, in radians, where progress starts. Defaults to 12 o'clock
  /// (`-pi / 2`). Progress fills clockwise.
  final double startAngle;

  /// How long the ring takes to animate between two values.
  final Duration duration;

  /// The curve used when animating between two values.
  final Curve curve;

  /// Fraction of the circle covered by the spinning arc when indeterminate.
  final double indeterminateSweep;

  /// Time for one full revolution when indeterminate.
  final Duration indeterminatePeriod;

  /// Widget shown in the middle of the ring.
  final Widget? child;

  /// Builds the widget in the middle of the ring from the animated value.
  /// Use this instead of [child] for a label that counts up with the ring.
  final GradientProgressRingBuilder? builder;

  /// Accessibility label, e.g. "Upload progress".
  final String? semanticsLabel;

  /// Accessibility value. Defaults to the percentage, e.g. "72%".
  final String? semanticsValue;

  @override
  State<GradientProgressRing> createState() => _GradientProgressRingState();
}

class _GradientProgressRingState extends State<GradientProgressRing>
    with TickerProviderStateMixin {
  late final AnimationController _progressController;
  late final CurvedAnimation _progressCurve;
  late Tween<double> _progressTween;
  AnimationController? _spinController;

  @override
  void initState() {
    super.initState();
    final initial = _clamped(widget.value) ?? 0;
    _progressController = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 1,
    );
    _progressCurve = CurvedAnimation(
      parent: _progressController,
      curve: widget.curve,
    );
    _progressTween = Tween(begin: initial, end: initial);
    _syncSpinner();
  }

  @override
  void didUpdateWidget(GradientProgressRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    _progressController.duration = widget.duration;
    _progressCurve.curve = widget.curve;
    if (_spinController != null &&
        oldWidget.indeterminatePeriod != widget.indeterminatePeriod) {
      _spinController!
        ..duration = widget.indeterminatePeriod
        ..repeat();
    }

    final newValue = _clamped(widget.value);
    if (newValue != null && newValue != _progressTween.end) {
      // Start from wherever the ring currently is, so interrupting an
      // animation never makes the ring jump.
      _progressTween = Tween(begin: _currentProgress, end: newValue);
      _progressController.forward(from: 0);
    }
    _syncSpinner();
  }

  void _syncSpinner() {
    if (widget.value == null) {
      _spinController ??= AnimationController(
        vsync: this,
        duration: widget.indeterminatePeriod,
      )..repeat();
    } else {
      _spinController?.dispose();
      _spinController = null;
    }
  }

  double get _currentProgress => _progressTween.evaluate(_progressCurve);

  static double? _clamped(double? v) => v?.clamp(0.0, 1.0).toDouble();

  @override
  void dispose() {
    _progressCurve.dispose();
    _progressController.dispose();
    _spinController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // List lengths can't be checked in a const constructor, so check here.
    assert(
      widget.colors == null || widget.colors!.length >= 2,
      'colors must contain at least two colors',
    );
    assert(
      widget.stops == null ||
          widget.colors != null &&
              widget.stops!.length == widget.colors!.length,
      'stops must have the same length as colors',
    );
    final colors = widget.colors ?? [scheme.primary, scheme.tertiary];
    final trackColor = widget.trackColor ?? scheme.primary.withAlpha(0x26);
    final indeterminate = widget.value == null;

    final listenable = indeterminate ? _spinController! : _progressController;

    return Semantics(
      label: widget.semanticsLabel,
      value: widget.semanticsValue ??
          (indeterminate
              ? null
              : '${((_clamped(widget.value)!) * 100).round()}%'),
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: listenable,
          builder: (context, _) {
            final progress = indeterminate ? null : _currentProgress;
            final center =
                widget.builder?.call(context, progress) ?? widget.child;
            return CustomPaint(
              painter: GradientRingPainter(
                progress: indeterminate ? widget.indeterminateSweep : progress!,
                rotation:
                    indeterminate ? _spinController!.value * 2 * math.pi : 0,
                strokeWidth: widget.strokeWidth,
                colors: colors,
                stops: widget.stops,
                trackColor: trackColor,
                strokeCap: widget.strokeCap,
                startAngle: widget.startAngle,
              ),
              child: center == null
                  ? null
                  : Padding(
                      padding: EdgeInsets.all(widget.strokeWidth),
                      child: Center(child: center),
                    ),
            );
          },
        ),
      ),
    );
  }
}

/// Paints a ring track plus a gradient arc covering [progress] of the circle.
///
/// Exposed so it can be reused inside other custom painters or widgets.
class GradientRingPainter extends CustomPainter {
  /// Creates a painter for a gradient progress ring.
  const GradientRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.colors,
    required this.trackColor,
    this.stops,
    this.strokeCap = StrokeCap.round,
    this.startAngle = -math.pi / 2,
    this.rotation = 0,
  });

  /// Fraction of the circle to fill, 0.0–1.0.
  final double progress;

  /// Thickness of the ring.
  final double strokeWidth;

  /// Gradient colors along the arc (at least two).
  final List<Color> colors;

  /// Optional gradient stops, one per color.
  final List<double>? stops;

  /// Color of the full-circle track behind the arc.
  final Color trackColor;

  /// Shape of the arc's ends.
  final StrokeCap strokeCap;

  /// Angle, in radians, where the arc starts.
  final double startAngle;

  /// Extra rotation, in radians, applied to the arc (used for spinning).
  final double rotation;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) return;
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (trackColor.a != 0) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..color = trackColor,
      );
    }

    final fraction = progress.clamp(0.0, 1.0);
    if (fraction == 0) return;

    const fullTurn = 2 * math.pi;
    final sweep = fraction * fullTurn;
    final arcStart = startAngle + rotation;

    // A round or square cap pokes out past the arc's ends by half the stroke
    // width. Start the gradient that far *before* the arc so the leading cap
    // is painted with the first color instead of wrapping to the last one.
    final capAngle =
        strokeCap == StrokeCap.butt ? 0.0 : (strokeWidth / 2) / radius;
    final gradientSpan = math.min(sweep + 2 * capAngle, fullTurn);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = strokeCap
      ..shader = SweepGradient(
        colors: colors,
        stops: stops,
        endAngle: gradientSpan,
        transform: GradientRotation(arcStart - capAngle),
      ).createShader(rect);

    canvas.drawArc(rect, arcStart, sweep, false, paint);
  }

  @override
  bool shouldRepaint(GradientRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.rotation != rotation ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeCap != strokeCap ||
      oldDelegate.startAngle != startAngle ||
      !_listEquals(oldDelegate.colors, colors) ||
      !_listEquals(oldDelegate.stops, stops);

  static bool _listEquals<T>(List<T>? a, List<T>? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
