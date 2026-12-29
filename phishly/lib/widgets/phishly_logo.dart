import 'package:flutter/material.dart';
import '../themes/app_theme.dart';

/// Cybersecurity shield logo for Phishly.
class PhishlyLogo extends StatelessWidget {
  const PhishlyLogo({
    super.key,
    this.size = 84,
    this.inverted = false,
    this.showLabel = false,
  });

  /// Diameter/width of the shield badge container.
  final double size;

  /// When true, renders a crisp white shield badge with blue icon (ideal for dark blue backgrounds).
  final bool inverted;

  /// Optionally displays the "Phishly" wordmark underneath the shield.
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final badgeDecoration = BoxDecoration(
      gradient: inverted
          ? null
          : const LinearGradient(
              colors: [AppTheme.primaryBlue, AppTheme.deepBlue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
      color: inverted ? AppTheme.surfaceWhite : null,
      borderRadius: BorderRadius.circular(size * 0.28),
      boxShadow: [
        BoxShadow(
          color: (inverted ? AppTheme.midnightBlue : AppTheme.primaryBlue)
              .withValues(alpha: inverted ? 0.28 : 0.24),
          blurRadius: size * 0.28,
          offset: Offset(0, size * 0.1),
        ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: badgeDecoration,
          child: Center(
            child: CustomPaint(
              size: Size(size * 0.58, size * 0.58),
              painter: _ShieldCheckPainter(
                color: inverted ? AppTheme.primaryBlue : AppTheme.surfaceWhite,
              ),
            ),
          ),
        ),
        if (showLabel) ...[
          const SizedBox(height: 14),
          Text(
            'Phishly',
            style: TextStyle(
              fontSize: size * 0.34,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: inverted ? AppTheme.surfaceWhite : AppTheme.deepBlue,
            ),
          ),
        ],
      ],
    );
  }
}

class _ShieldCheckPainter extends CustomPainter {
  const _ShieldCheckPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shieldPath = Path()
      ..moveTo(w * 0.5, h * 0.06)
      ..lineTo(w * 0.12, h * 0.22)
      ..lineTo(w * 0.12, h * 0.48)
      ..cubicTo(w * 0.12, h * 0.72, w * 0.28, h * 0.88, w * 0.5, h * 0.96)
      ..cubicTo(w * 0.72, h * 0.88, w * 0.88, h * 0.72, w * 0.88, h * 0.48)
      ..lineTo(w * 0.88, h * 0.22)
      ..close();

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.095
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(shieldPath, strokePaint);

    final checkPath = Path()
      ..moveTo(w * 0.33, h * 0.51)
      ..lineTo(w * 0.46, h * 0.64)
      ..lineTo(w * 0.69, h * 0.39);

    canvas.drawPath(checkPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _ShieldCheckPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
