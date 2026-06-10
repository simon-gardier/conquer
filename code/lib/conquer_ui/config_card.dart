import 'package:flutter/material.dart';

class ConfigCard extends StatelessWidget {
  const ConfigCard({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.only(bottom: 10),
    this.padding = const EdgeInsets.all(12),
  });

  final Widget child;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.transparent,
      elevation: 0,
      margin: margin,
      child: Padding(padding: padding, child: child),
    );
  }
}
