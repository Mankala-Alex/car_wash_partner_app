import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Width / height ratio of `assets/app_icons/Saudi_Riyal_Symbol.svg`.
const double _riyalAspectRatio = 1124.14 / 1256.39;

/// Official Saudi Riyal symbol, rendered from the bundled SVG asset.
///
/// Use this everywhere a price is displayed instead of `$`, `₹` or the
/// literal text `SAR`.
class SaudiRiyalSymbol extends StatelessWidget {
  const SaudiRiyalSymbol({super.key, this.size = 14, this.color});

  /// Registered in `pubspec.yaml` under `assets/app_icons/`.
  static const String assetPath = 'assets/app_icons/Saudi_Riyal_Symbol.svg';

  /// Height of the glyph. Width is derived from the SVG aspect ratio.
  final double size;

  /// Tint applied to the glyph. Defaults to the SVG's own dark colour.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      assetPath,
      height: size,
      width: size * _riyalAspectRatio,
      fit: BoxFit.contain,
      colorFilter: ColorFilter.mode(
        color ?? const Color(0xFF231F20),
        BlendMode.srcIn,
      ),
    );
  }
}

/// Renders an amount prefixed with the Saudi Riyal symbol, e.g. `<symbol>25.00`.
///
/// A leading `-` in [amount] is kept *before* the symbol so discount rows read
/// `- <symbol>5.00`.
class RiyalAmount extends StatelessWidget {
  const RiyalAmount(
    this.amount, {
    super.key,
    this.textStyle,
    this.symbolColor,
    this.symbolSize,
    this.mainAxisAlignment = MainAxisAlignment.start,
  });

  /// The numeric part only (no currency symbol), e.g. `25.00`.
  final String amount;

  final TextStyle? textStyle;
  final Color? symbolColor;
  final double? symbolSize;
  final MainAxisAlignment mainAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final style = textStyle ?? const TextStyle();
    final fontSize = style.fontSize ?? 14;
    final trimmed = amount.trimLeft();
    final isNegative = trimmed.startsWith('-');
    final value = isNegative ? trimmed.substring(1) : trimmed;

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (isNegative) Text('-', style: style),
        SaudiRiyalSymbol(
          size: symbolSize ?? fontSize * 0.8,
          color: symbolColor ?? style.color,
        ),
        const SizedBox(width: 3),
        Text(value, style: style),
      ],
    );
  }
}

/// `label` followed by the Riyal symbol and the [amount], kept in one sentence
/// so it can wrap/translate as a single string.
class RiyalLabeledAmount extends StatelessWidget {
  const RiyalLabeledAmount(
    this.label,
    this.amount, {
    super.key,
    this.textStyle,
    this.symbolColor,
  });

  final String label;
  final String amount;
  final TextStyle? textStyle;
  final Color? symbolColor;

  @override
  Widget build(BuildContext context) {
    final style = textStyle ?? const TextStyle();
    final fontSize = style.fontSize ?? 14;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$label: '),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 3),
              child: SaudiRiyalSymbol(
                size: fontSize * 0.8,
                color: symbolColor ?? style.color,
              ),
            ),
          ),
          TextSpan(text: amount),
        ],
      ),
      style: style,
    );
  }
}
