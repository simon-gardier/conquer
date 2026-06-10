import 'package:flutter/material.dart';
import 'colors.dart';

class ScrollableScreen extends StatelessWidget {
  const ScrollableScreen({
    super.key,
    required this.controller,
    required this.child,
    this.outerPadding = const EdgeInsets.fromLTRB(40, 0, 80, 0),
    this.contentPadding = const EdgeInsets.all(60),
    this.scrollbarPadding = const EdgeInsets.only(top: 60, bottom: 80),
    this.maxContentWidth = 600,
  });

  final ScrollController controller;
  final Widget child;
  final EdgeInsetsGeometry outerPadding;
  final EdgeInsetsGeometry contentPadding;
  final EdgeInsets scrollbarPadding;
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: outerPadding,
      child: RawScrollbar(
        controller: controller,
        thumbColor: ConquerColors.primaryGreen,
        thickness: 12,
        radius: const Radius.circular(8),
        thumbVisibility: true,
        trackVisibility: true,
        trackColor: Colors.grey.withValues(alpha: 0.2),
        trackBorderColor: Colors.transparent,
        trackRadius: const Radius.circular(8),
        padding: scrollbarPadding,
        child: ListView(
          controller: controller,
          padding: contentPadding,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
