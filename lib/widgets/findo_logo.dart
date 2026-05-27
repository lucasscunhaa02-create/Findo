import 'package:flutter/material.dart';

class FindoLogo extends StatelessWidget {
  const FindoLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Chart/arrow icon
            Container(
              width: 36,
              height: 36,
              margin: const EdgeInsets.only(right: 8),
              child: CustomPaint(
                painter: _FinDoIconPainter(),
              ),
            ),
            RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'Fin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  TextSpan(
                    text: 'Do',
                    style: TextStyle(
                      color: Color(0xFF4CAF50),
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'o teu dinheiro, as tuas regras',
          style: TextStyle(
            color: Color(0xFF888888),
            fontSize: 12,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

class _FinDoIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final greenPaint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..style = PaintingStyle.fill
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;


    // Draw a small bar chart + upward arrow resembling the logo
    // Background rounded rect
    final bgPaint = Paint()
      ..color = const Color(0xFF1E1E1E)
      ..style = PaintingStyle.fill;

    final rRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(8),
    );
    canvas.drawRRect(rRect, bgPaint);

    // Bar 1 (short)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.12, size.height * 0.55, size.width * 0.18, size.height * 0.3),
        const Radius.circular(2),
      ),
      greenPaint,
    );

    // Bar 2 (medium)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.35, size.height * 0.38, size.width * 0.18, size.height * 0.47),
        const Radius.circular(2),
      ),
      greenPaint,
    );

    // Bar 3 (tall)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.58, size.height * 0.2, size.width * 0.18, size.height * 0.65),
        const Radius.circular(2),
      ),
      greenPaint,
    );

    // Arrow up (top-right)
    final arrowPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final arrowPath = Path();
    arrowPath.moveTo(size.width * 0.65, size.height * 0.15);
    arrowPath.lineTo(size.width * 0.85, size.height * 0.15);
    arrowPath.lineTo(size.width * 0.85, size.height * 0.35);

    canvas.drawPath(arrowPath, arrowPaint);

    // Diagonal line from bar top to arrow
    final linePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.21, size.height * 0.45),
      Offset(size.width * 0.85, size.height * 0.15),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
