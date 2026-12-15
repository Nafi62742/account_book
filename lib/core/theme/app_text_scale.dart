import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

/// Sizes all text in the app to the screen.
///
/// Every font size in the app is written for a mid-size phone. This scales
/// them by the screen's shorter side, so text is a little smaller on a
/// typical phone, smaller still on a narrow one, and grows on tablets. The
/// phone's own font-size setting still applies on top, within limits so
/// layouts don't break.
class AppTextScale {
  AppTextScale._();

  /// (shorter screen side in logical pixels, text factor), smallest first.
  /// Between two points the factor is interpolated.
  static const List<(double, double)> _curve = [
    (320, 0.84),
    (360, 0.88),
    (400, 0.92),
    (440, 0.95),
    (600, 1.00),
    (840, 1.10),
  ];

  /// Range the final scale (screen factor × the phone's setting) is kept in.
  static const double minScale = 0.8;
  static const double maxScale = 1.3;

  /// Text factor for a screen whose shorter side is [shortestSide].
  static double factorFor(double shortestSide) {
    if (shortestSide <= _curve.first.$1) return _curve.first.$2;
    for (var i = 1; i < _curve.length; i++) {
      final (x1, y1) = _curve[i];
      if (shortestSide <= x1) {
        final (x0, y0) = _curve[i - 1];
        return lerpDouble(y0, y1, (shortestSide - x0) / (x1 - x0))!;
      }
    }
    return _curve.last.$2;
  }

  /// Final text scale for [media]: the screen factor times the phone's
  /// font-size setting, kept between [minScale] and [maxScale].
  static double scaleFor(MediaQueryData media) {
    final system = media.textScaler.scale(1);
    return (factorFor(media.size.shortestSide) * system).clamp(
      minScale,
      maxScale,
    );
  }

  /// Use as `MaterialApp.builder` so every screen gets the adaptive scale.
  static Widget builder(BuildContext context, Widget? child) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(textScaler: TextScaler.linear(scaleFor(media))),
      child: child ?? const SizedBox.shrink(),
    );
  }
}
