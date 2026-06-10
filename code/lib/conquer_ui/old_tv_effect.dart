import 'package:flutter/material.dart';

class OldTvEffect extends StatefulWidget {
  const OldTvEffect({
    super.key,
    this.borderColor,
    this.screenFilter,
    this.borderWidth,
    this.interferenceColor,
  });
  final Color? borderColor;
  final Color? screenFilter;
  final double? borderWidth;
  final Color? interferenceColor;

  @override
  State<OldTvEffect> createState() => _OldTvEffectState();
}

class _OldTvEffectState extends State<OldTvEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmartphone = screenHeight < 600;

    return IgnorePointer(
      child: Stack(
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: OldTvScreenPainter(
                screenFilter: widget.screenFilter,
                isSmartphone: isSmartphone,
              ),
              size: Size.infinite,
              isComplex: true,
              willChange: false,
            ),
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                painter: OldTvInterferencePainter(
                  animationValue: _controller.value,
                  interferenceColor: widget.interferenceColor,
                ),
                size: Size.infinite,
                willChange: true,
              );
            },
          ),
          RepaintBoundary(
            child: CustomPaint(
              painter: OldTvBorderPainter(
                borderColor: widget.borderColor,
                borderWidth: widget.borderWidth,
                isSmartphone: isSmartphone,
              ),
              size: Size.infinite,
              isComplex: true,
              willChange: false,
            ),
          ),
        ],
      ),
    );
  }
}

class OldTvInterferencePainter extends CustomPainter {
  OldTvInterferencePainter({
    required this.animationValue,
    this.interferenceColor,
  }) : _barPaint = Paint()
         ..color = interferenceColor ?? Colors.white.withValues(alpha: 0.05)
         ..style = PaintingStyle.fill
         ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
  final double animationValue;
  final Color? interferenceColor;
  final Paint _barPaint;

  @override
  void paint(Canvas canvas, Size size) {
    final double barHeight = size.height * 0.15;
    final double barPos =
        (animationValue * (size.height + barHeight)) - barHeight;
    canvas.drawRect(Rect.fromLTWH(0, barPos, size.width, barHeight), _barPaint);
  }

  @override
  bool shouldRepaint(covariant OldTvInterferencePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.interferenceColor != interferenceColor;
  }
}

class OldTvScreenPainter extends CustomPainter {
  OldTvScreenPainter({this.screenFilter, this.isSmartphone = false});
  final Color? screenFilter;
  final bool isSmartphone;

  static const double _lineCurvature = 30.0;

  static final Paint _scanlinePaint = Paint()
    ..color = Colors.black.withValues(alpha: 0.1)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;

  Size? _cachedSize;
  Path? _cachedScanlinesPath;
  Paint? _cachedVignettePaint;
  Paint? _cachedScreenFilterPaint;

  void _buildCache(Size size) {
    if (_cachedSize == size) return;
    _cachedSize = size;
    _cachedScanlinesPath = Path();
    for (double i = 0; i < size.height; i += 4) {
      final double dy = (i - size.height / 2) / (size.height / 2);
      final double offset = dy * _lineCurvature;
      _cachedScanlinesPath!.moveTo(0, i);
      _cachedScanlinesPath!.quadraticBezierTo(
        size.width / 2,
        i + offset,
        size.width,
        i,
      );
    }

    final Rect rect = Offset.zero & size;
    final Gradient gradient = RadialGradient(
      center: Alignment.center,
      radius: 1,
      colors: isSmartphone
          ? [
              Colors.transparent,
              Colors.black.withValues(alpha: 0.07),
              Colors.black.withValues(alpha: 0.4),
            ]
          : [
              Colors.transparent,
              Colors.black.withValues(alpha: 0.2),
              Colors.black.withValues(alpha: 0.8),
            ],
      stops: isSmartphone ? const [0.7, 0.85, 1.0] : const [0.6, 0.8, 1.0],
    );
    _cachedVignettePaint = Paint()
      ..shader = gradient.createShader(rect)
      ..blendMode = BlendMode.darken;

    if (screenFilter != null) {
      _cachedScreenFilterPaint = Paint()..color = screenFilter!;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    _buildCache(size);
    canvas.drawPath(_cachedScanlinesPath!, _scanlinePaint);
    canvas.drawRect(Offset.zero & size, _cachedVignettePaint!);
    if (_cachedScreenFilterPaint != null) {
      canvas.drawRect(Offset.zero & size, _cachedScreenFilterPaint!);
    }
  }

  @override
  bool shouldRepaint(covariant OldTvScreenPainter oldDelegate) {
    return oldDelegate.screenFilter != screenFilter ||
        oldDelegate.isSmartphone != isSmartphone;
  }
}

class OldTvBorderPainter extends CustomPainter {
  OldTvBorderPainter({
    this.borderColor,
    this.borderWidth,
    this.isSmartphone = false,
  });
  final Color? borderColor;
  final double? borderWidth;
  final bool isSmartphone;

  double get _cornerPadding => borderWidth ?? (isSmartphone ? 24.0 : 40.0);
  double get _lineCurvature => isSmartphone ? 18.0 : 30.0;
  double get _cornerRadius => isSmartphone ? 20.0 : 32.0;

  static final Paint _glassEdgePaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.1)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.0
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

  Size? _cachedSize;
  Path? _cachedScreenPath;
  Path? _cachedBezelPath;
  Paint? _cachedBezelPaint;

  void _buildCache(Size size) {
    if (_cachedSize == size) return;
    _cachedSize = size;

    _cachedScreenPath = Path();
    // Start at Top-Left (start of top edge)
    _cachedScreenPath!.moveTo(_cornerPadding + _cornerRadius, _cornerPadding);
    // Top Edge (curves up/out)
    _cachedScreenPath!.quadraticBezierTo(
      size.width / 2,
      _cornerPadding - _lineCurvature,
      size.width - _cornerPadding - _cornerRadius,
      _cornerPadding,
    );
    // Top-Right Corner
    _cachedScreenPath!.quadraticBezierTo(
      size.width - _cornerPadding,
      _cornerPadding,
      size.width - _cornerPadding,
      _cornerPadding + _cornerRadius,
    );
    // Right Edge (curves right/out)
    _cachedScreenPath!.quadraticBezierTo(
      size.width - _cornerPadding + _lineCurvature,
      size.height / 2,
      size.width - _cornerPadding,
      size.height - _cornerPadding - _cornerRadius,
    );
    // Bottom-Right Corner
    _cachedScreenPath!.quadraticBezierTo(
      size.width - _cornerPadding,
      size.height - _cornerPadding,
      size.width - _cornerPadding - _cornerRadius,
      size.height - _cornerPadding,
    );
    // Bottom Edge (curves down/out)
    _cachedScreenPath!.quadraticBezierTo(
      size.width / 2,
      size.height - _cornerPadding + _lineCurvature,
      _cornerPadding + _cornerRadius,
      size.height - _cornerPadding,
    );
    // Bottom-Left Corner
    _cachedScreenPath!.quadraticBezierTo(
      _cornerPadding,
      size.height - _cornerPadding,
      _cornerPadding,
      size.height - _cornerPadding - _cornerRadius,
    );
    // Left Edge (curves left/out)
    _cachedScreenPath!.quadraticBezierTo(
      _cornerPadding - _lineCurvature,
      size.height / 2,
      _cornerPadding,
      _cornerPadding + _cornerRadius,
    );
    // Top-Left Corner
    _cachedScreenPath!.quadraticBezierTo(
      _cornerPadding,
      _cornerPadding,
      _cornerPadding + _cornerRadius,
      _cornerPadding,
    );
    _cachedScreenPath!.close();

    // Build bezel path
    final Rect rect = Offset.zero & size;
    _cachedBezelPath = Path()
      ..addRect(rect)
      ..addPath(_cachedScreenPath!, Offset.zero)
      ..fillType = PathFillType.evenOdd;

    // Cache bezel paint
    _cachedBezelPaint = Paint()..color = borderColor ?? Colors.black;
  }

  @override
  void paint(Canvas canvas, Size size) {
    _buildCache(size);
    canvas.drawPath(_cachedBezelPath!, _cachedBezelPaint!);
    canvas.drawPath(_cachedScreenPath!, _glassEdgePaint);
  }

  @override
  bool shouldRepaint(covariant OldTvBorderPainter oldDelegate) {
    return oldDelegate.borderColor != borderColor ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.isSmartphone != isSmartphone;
  }
}
