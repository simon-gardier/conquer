import 'package:flutter/material.dart';
import 'colors.dart';
import 'fonts.dart';

class _ConquerButton extends StatefulWidget {
  const _ConquerButton({
    this.text,
    this.child,
    required this.onPressed,
    required this.backgroundColor,
    required this.shadowColor,
    this.width,
    this.height = 60,
  }) : assert(
         text != null || child != null,
         'Either text or child must be provided',
       );
  final String? text;
  final Widget? child;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final Color shadowColor;
  final double? width;
  final double height;

  @override
  State<_ConquerButton> createState() => _ConquerButtonState();
}

class _ConquerButtonState extends State<_ConquerButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: widget.width,
        constraints: BoxConstraints(
          minWidth: widget.width ?? (widget.text != null ? 200 : 60),
        ),
        height: widget.height,
        transform: Matrix4.translationValues(0, _isPressed ? 4 : 0, 0),
        padding: widget.width == null
            ? const EdgeInsets.symmetric(horizontal: 24)
            : null,
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          borderRadius: BorderRadius.circular(8),
          boxShadow: _isPressed
              ? []
              : [
                  BoxShadow(
                    color: widget.shadowColor,
                    offset: const Offset(0, 4),
                    blurRadius: 0,
                  ),
                ],
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Center(
          child:
              widget.child ??
              Text(widget.text!.toUpperCase(), style: ConquerFonts.button),
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    this.text,
    this.child,
    required this.onPressed,
    this.color = ConquerColors.primaryGreen,
    this.shadowColor,
    this.width,
    this.height = 60,
  });
  final String? text;
  final Widget? child;
  final VoidCallback onPressed;
  final Color color;
  final Color? shadowColor;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return _ConquerButton(
      text: text,
      onPressed: onPressed,
      backgroundColor: color,
      shadowColor: shadowColor ?? ConquerColors.secondaryGreen,
      width: width,
      height: height,
      child: child,
    );
  }
}

class ErrorButton extends StatelessWidget {
  const ErrorButton({
    super.key,
    this.text,
    this.child,
    required this.onPressed,
    this.width,
    this.height = 60,
  });
  final String? text;
  final Widget? child;
  final VoidCallback onPressed;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return _ConquerButton(
      text: text,
      onPressed: onPressed,
      backgroundColor: ConquerColors.primaryRed,
      shadowColor: ConquerColors.secondaryRed,
      width: width,
      height: height,
      child: child,
    );
  }
}
