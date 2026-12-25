import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class VeloraLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;

  const VeloraLogo({
    super.key,
    this.size = 38,
    this.showWordmark = true,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final velora = context.velora;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(size * 0.3),
          ),
          child: CustomPaint(
            painter: _VeloraMonogramPainter(
              primaryStroke: scheme.onPrimary,
              accentStroke: velora.accent,
            ),
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(width: 10),
          Text(
            'VELORA',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ],
    );
  }
}

class _VeloraMonogramPainter extends CustomPainter {
  final Color primaryStroke;
  final Color accentStroke;

  _VeloraMonogramPainter({
    required this.primaryStroke,
    required this.accentStroke,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outerPaint = Paint()
      ..color = primaryStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.095
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final innerPaint = Paint()
      ..color = accentStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final outerPath = Path()
      ..moveTo(w * 0.22, h * 0.24)
      ..lineTo(w * 0.50, h * 0.78)
      ..lineTo(w * 0.78, h * 0.24);

    final innerPath = Path()
      ..moveTo(w * 0.40, h * 0.24)
      ..lineTo(w * 0.50, h * 0.44)
      ..lineTo(w * 0.60, h * 0.24);

    canvas.drawPath(outerPath, outerPaint);
    canvas.drawPath(innerPath, innerPaint);
  }

  @override
  bool shouldRepaint(covariant _VeloraMonogramPainter oldDelegate) =>
      oldDelegate.primaryStroke != primaryStroke ||
      oldDelegate.accentStroke != accentStroke;
}
