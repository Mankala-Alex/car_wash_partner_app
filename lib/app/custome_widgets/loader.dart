import 'package:flutter/material.dart';

/// Small circular loader used inside buttons / cards.
///
/// A [CircularProgressIndicator] has no intrinsic size, so it must be wrapped
/// in a [SizedBox]; otherwise it expands to fill the parent and the arc gets
/// clipped / looks broken.
Widget loader({
  Color color = Colors.white,
  double size = 22,
  double strokeWidth = 2.6,
}) {
  return Center(
    child: SizedBox(
      height: size,
      width: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        strokeCap: StrokeCap.round,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    ),
  );
}
