import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_quest/core/theme/app_text_scale.dart';

void main() {
  test('text is slightly smaller on phones and grows with the screen', () {
    expect(AppTextScale.factorFor(300), 0.84);
    expect(AppTextScale.factorFor(360), closeTo(0.88, 1e-9));
    expect(AppTextScale.factorFor(380), closeTo(0.90, 1e-9));
    expect(AppTextScale.factorFor(412), lessThan(1));
    expect(AppTextScale.factorFor(600), closeTo(1.0, 1e-9));
    expect(AppTextScale.factorFor(2000), 1.10);

    final sizes = [320.0, 360.0, 400.0, 440.0, 600.0, 840.0, 1000.0];
    for (var i = 1; i < sizes.length; i++) {
      expect(
        AppTextScale.factorFor(sizes[i]),
        greaterThanOrEqualTo(AppTextScale.factorFor(sizes[i - 1])),
      );
    }
  });

  test('the phone font setting still applies, within limits', () {
    MediaQueryData media(double width, double system) => MediaQueryData(
      size: Size(width, 800),
      textScaler: TextScaler.linear(system),
    );
    expect(AppTextScale.scaleFor(media(400, 1.0)), closeTo(0.92, 1e-9));
    expect(AppTextScale.scaleFor(media(400, 1.2)), closeTo(1.104, 1e-9));
    expect(AppTextScale.scaleFor(media(400, 2.0)), AppTextScale.maxScale);
    expect(AppTextScale.scaleFor(media(320, 0.8)), AppTextScale.minScale);
    // Landscape uses the shorter side, so text doesn't jump on rotation.
    expect(
      AppTextScale.scaleFor(const MediaQueryData(size: Size(800, 400))),
      closeTo(0.92, 1e-9),
    );
  });
}
