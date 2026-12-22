import 'package:flutter/widgets.dart';

/// A display-only contrast treatment. It is not an image dehazing model.
abstract final class VisibilityFilter {
  static ColorFilter contrast(double intensity, {bool nightMode = false}) {
    final normalized = intensity.clamp(0.0, 1.0).toDouble();
    final contrastAmount = (normalized * 60) + (nightMode ? 12 : 0);
    final factor = (259 * (contrastAmount + 255)) /
        (255 * (259 - contrastAmount));
    final brightnessOffset = nightMode ? 12.0 : 0.0;
    final offset = 128 * (1 - factor) + brightnessOffset;

    return ColorFilter.matrix(<double>[
      factor, 0, 0, 0, offset,
      0, factor, 0, 0, offset,
      0, 0, factor, 0, offset,
      0, 0, 0, 1, 0,
    ]);
  }
}
