import 'package:flutter/material.dart';

class PlaybackLogo extends StatelessWidget {
  const PlaybackLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PlaybackLogoPainter()),
    );
  }
}

class _PlaybackLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Path triangle = Path()
      ..moveTo(size.width * 0.2, size.height * 0.14)
      ..quadraticBezierTo(
        size.width * 0.18,
        size.height * 0.07,
        size.width * 0.28,
        size.height * 0.14,
      )
      ..lineTo(size.width * 0.82, size.height * 0.46)
      ..quadraticBezierTo(
        size.width * 0.92,
        size.height * 0.52,
        size.width * 0.82,
        size.height * 0.6,
      )
      ..lineTo(size.width * 0.28, size.height * 0.92)
      ..quadraticBezierTo(
        size.width * 0.17,
        size.height,
        size.width * 0.2,
        size.height * 0.84,
      )
      ..close();

    final Rect triangleRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final Paint trianglePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF4268F6), Color(0xFF5C53CF)],
      ).createShader(triangleRect);

    canvas.drawShadow(
      triangle,
      const Color(0x335C53CF),
      size.width * 0.1,
      false,
    );
    canvas.drawPath(triangle, trianglePaint);

    final Offset ringCenter = Offset(size.width * 0.56, size.height * 0.5);
    final double outerRadius = size.width * 0.2;
    final double innerRadius = size.width * 0.1;

    final Paint ringPaint = Paint()..color = const Color(0xFF80DE4D);
    final Paint holePaint = Paint()..color = const Color(0xFF4E5CDD);

    canvas.drawShadow(
      Path()..addOval(Rect.fromCircle(center: ringCenter, radius: outerRadius)),
      const Color(0x22000000),
      size.width * 0.05,
      false,
    );
    canvas.drawCircle(ringCenter, outerRadius, ringPaint);
    canvas.drawCircle(ringCenter, innerRadius, holePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
