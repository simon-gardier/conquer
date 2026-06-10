import 'package:flutter/material.dart';
import 'colors.dart';
import 'fonts.dart';

class Counter extends StatelessWidget {
  const Counter({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.showTotal = false,
    this.isSmartphone = false,
  });
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final bool showTotal;
  final bool isSmartphone;

  @override
  Widget build(BuildContext context) {
    final labelStyle = ConquerFonts.button;
    final valueStyle = isSmartphone
        ? ConquerFonts.buttonLarge.copyWith(fontSize: 16)
        : ConquerFonts.buttonLarge;
    final iconSize = isSmartphone ? 24.0 : 32.0;
    final spacing = isSmartphone ? 12.0 : 20.0;
    final verticalSpacing = isSmartphone ? 6.0 : 10.0;

    return Column(
      children: [
        Text(label, style: labelStyle),
        SizedBox(height: verticalSpacing),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: value > min ? () => onChanged(value - 1) : null,
              icon: Icon(Icons.remove_circle_outline, size: iconSize),
              color: ConquerColors.primaryGreen,
              padding: isSmartphone ? EdgeInsets.zero : null,
              constraints: isSmartphone ? const BoxConstraints() : null,
            ),
            SizedBox(width: spacing),
            Text(showTotal ? '$value / $max' : '$value', style: valueStyle),
            SizedBox(width: spacing),
            IconButton(
              onPressed: value < max ? () => onChanged(value + 1) : null,
              icon: Icon(Icons.add_circle_outline, size: iconSize),
              color: ConquerColors.primaryGreen,
              padding: isSmartphone ? EdgeInsets.zero : null,
              constraints: isSmartphone ? const BoxConstraints() : null,
            ),
          ],
        ),
      ],
    );
  }
}
