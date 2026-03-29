import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Dimmed background with a transparent cut-out window and animated scan line.
class ScannerOverlay extends StatefulWidget {
  const ScannerOverlay({
    super.key,
    this.windowWidth = 280,
    this.windowHeight = 200,
    this.cornerRadius = 16.0,
    this.cornerLength = 28.0,
    this.cornerThickness = 3.5,
    this.borderColor = AppColors.primary,
  });

  final double windowWidth;
  final double windowHeight;
  final double cornerRadius;
  final double cornerLength;
  final double cornerThickness;
  final Color borderColor;

  @override
  State<ScannerOverlay> createState() => _ScannerOverlayState();
}

class _ScannerOverlayState extends State<ScannerOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _lineController;
  late Animation<double> _lineAnim;

  @override
  void initState() {
    super.initState();
    _lineController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _lineAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _lineController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _lineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ── Dimmed overlay with cut-out ──────────────────────────────────
        CustomPaint(
          painter: _DimPainter(
            windowWidth: widget.windowWidth,
            windowHeight: widget.windowHeight,
            cornerRadius: widget.cornerRadius,
          ),
          child: const SizedBox.expand(),
        ),
        // ── Corner brackets ──────────────────────────────────────────────
        Center(
          child: SizedBox(
            width: widget.windowWidth,
            height: widget.windowHeight,
            child: CustomPaint(
              painter: _CornerPainter(
                color: widget.borderColor,
                cornerLength: widget.cornerLength,
                cornerThickness: widget.cornerThickness,
                cornerRadius: widget.cornerRadius,
              ),
            ),
          ),
        ),
        // ── Animated scan line ───────────────────────────────────────────
        Center(
          child: AnimatedBuilder(
            animation: _lineAnim,
            builder: (_, __) => SizedBox(
              width: widget.windowWidth,
              height: widget.windowHeight,
              child: Align(
                alignment: Alignment(0, _lineAnim.value * 2 - 1),
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        widget.borderColor,
                        widget.borderColor,
                        Colors.transparent,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DimPainter extends CustomPainter {
  final double windowWidth;
  final double windowHeight;
  final double cornerRadius;

  _DimPainter({
    required this.windowWidth,
    required this.windowHeight,
    required this.cornerRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final dimPaint = Paint()..color = const Color(0xCC000000);
    final clearPaint = Paint()..blendMode = BlendMode.clear;

    canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), Paint());
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), dimPaint);

    final cx = size.width / 2 - windowWidth / 2;
    final cy = size.height / 2 - windowHeight / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx, cy, windowWidth, windowHeight),
        Radius.circular(cornerRadius),
      ),
      clearPaint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DimPainter old) =>
      old.windowWidth != windowWidth ||
      old.windowHeight != windowHeight;
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final double cornerLength;
  final double cornerThickness;
  final double cornerRadius;

  _CornerPainter({
    required this.color,
    required this.cornerLength,
    required this.cornerThickness,
    required this.cornerRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = cornerThickness
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final r = cornerRadius;
    final cl = cornerLength;
    final w = size.width;
    final h = size.height;

    canvas
      // Top-left
      ..drawLine(Offset(r, 0), Offset(cl, 0), paint)
      ..drawLine(Offset(0, r), Offset(0, cl), paint)
      // Top-right
      ..drawLine(Offset(w - r, 0), Offset(w - cl, 0), paint)
      ..drawLine(Offset(w, r), Offset(w, cl), paint)
      // Bottom-left
      ..drawLine(Offset(r, h), Offset(cl, h), paint)
      ..drawLine(Offset(0, h - r), Offset(0, h - cl), paint)
      // Bottom-right
      ..drawLine(Offset(w - r, h), Offset(w - cl, h), paint)
      ..drawLine(Offset(w, h - r), Offset(w, h - cl), paint);
  }

  @override
  bool shouldRepaint(_CornerPainter old) => old.color != color;
}
