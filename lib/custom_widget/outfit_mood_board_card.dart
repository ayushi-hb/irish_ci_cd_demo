import 'package:flutter/material.dart';
import 'package:irish_holiday/utils/outfit_mood_board.dart';
import 'package:irish_holiday/utils/smart_checklist_engine.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/text_styles.dart';

/// Outfit ideas for a destination, matched to the traveller's age and gender.
class OutfitMoodBoardCard extends StatelessWidget {
  final String destination;
  final String gender;
  final int age;

  const OutfitMoodBoardCard({
    super.key,
    required this.destination,
    required this.gender,
    required this.age,
  });

  @override
  Widget build(BuildContext context) {
    final board = OutfitMoodBoard.forTrip(
      destination: destination,
      gender: gender,
      age: age,
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Outfit mood board', style: AppTextStyles.textMbold()),
                const SizedBox(height: 4),
                Text(
                  SmartChecklistEngine.profileSummary(
                    destination: destination,
                    gender: gender,
                    age: age,
                  ),
                  style: AppTextStyles.textSGrey(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final color in board.palette.colors)
                      Container(
                        width: 22,
                        height: 22,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.line),
                        ),
                      ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        board.palette.name,
                        style: AppTextStyles.textS(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, look) in board.looks.indexed) ...[
                    if (index > 0) const SizedBox(width: 12),
                    _LookCard(look: look),
                  ],
                ],
              ),
            ),
          ),
          for (final style in board.localStyles)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
              child: Text.rich(
                TextSpan(
                  text: 'Local style: ${style.title}. ',
                  style: AppTextStyles.textSBold(),
                  children: [
                    TextSpan(
                      text: style.reason,
                      style: AppTextStyles.textSGrey(),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LookCard extends StatelessWidget {
  static const _tileWidth = 78.0;
  static const _gap = 8.0;
  static const _padding = 14.0;

  final OutfitLook look;

  const _LookCard({required this.look});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _tileWidth * 3 + _gap * 2 + _padding * 2,
      padding: const EdgeInsets.all(_padding),
      decoration: BoxDecoration(
        color: AppColors.softGreen,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(look.title, style: AppTextStyles.textMbold()),
          const SizedBox(height: 2),
          Text(look.note, style: AppTextStyles.textSGrey()),
          const SizedBox(height: 12),
          for (var start = 0; start < look.pieces.length; start += 3)
            Padding(
              padding: EdgeInsets.only(top: start == 0 ? 0 : 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (index, piece)
                      in look.pieces.skip(start).take(3).indexed) ...[
                    if (index > 0) const SizedBox(width: _gap),
                    SizedBox(width: _tileWidth, child: _PieceTile(piece)),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PieceTile extends StatelessWidget {
  final OutfitPiece piece;

  const _PieceTile(this.piece);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 78,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: ExcludeSemantics(
            child: CustomPaint(
              painter: _GarmentPainter(piece.garment, piece.color),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          piece.label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            height: 1.2,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}

/// Draws a flat garment on a 100 x 100 grid, scaled to fit.
class _GarmentPainter extends CustomPainter {
  final Garment garment;
  final Color color;

  const _GarmentPainter(this.garment, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas
      ..translate((size.width - side) / 2, (size.height - side) / 2)
      ..scale(side / 100);

    final fill = Paint()..color = color;
    final line = Paint()
      ..color = Color.lerp(color, AppColors.ink, 0.6)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final thick = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void shape(Path path) {
      canvas
        ..drawPath(path, fill)
        ..drawPath(path, line);
    }

    void poly(List<double> xy) => shape(_poly(xy));
    void stroke(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), line);
    void dot(double x, double y) =>
        canvas.drawCircle(Offset(x, y), 2.2, Paint()..color = line.color);

    switch (garment) {
      case Garment.top:
        shape(_poly([
          36, 14, 10, 28, 18, 50, 28, 45, 28, 88, //
          72, 88, 72, 45, 82, 50, 90, 28, 64, 14,
        ], close: false)
          ..quadraticBezierTo(50, 30, 36, 14)
          ..close());
      case Garment.longTop:
        shape(_poly([
          38, 8, 22, 16, 8, 62, 19, 66, 30, 38, 26, 92, //
          74, 92, 70, 38, 81, 66, 92, 62, 78, 16, 62, 8,
        ], close: false)
          ..quadraticBezierTo(50, 22, 38, 8)
          ..close());
        stroke(50, 16, 50, 38);
      case Garment.dress:
        shape(_poly([
          34, 8, 26, 18, 36, 42, 14, 92, 86, 92, 64, 42, 74, 18, 66, 8, //
        ], close: false)
          ..quadraticBezierTo(50, 28, 34, 8)
          ..close());
        stroke(36, 42, 64, 42);
        stroke(42, 54, 34, 82);
        stroke(58, 54, 66, 82);
      case Garment.trousers:
        poly([28, 8, 72, 8, 80, 92, 57, 92, 50, 38, 43, 92, 20, 92]);
        stroke(27, 18, 73, 18);
      case Garment.shorts:
        poly([24, 22, 76, 22, 86, 76, 56, 78, 50, 52, 44, 78, 14, 76]);
        stroke(23, 32, 77, 32);
      case Garment.skirt:
        poly([32, 14, 68, 14, 86, 86, 14, 86]);
        stroke(30, 23, 70, 23);
        stroke(42, 34, 34, 76);
        stroke(58, 34, 66, 76);
      case Garment.jacket:
        poly([
          36, 10, 20, 18, 6, 66, 19, 70, 28, 44, 26, 90, //
          74, 90, 72, 44, 81, 70, 94, 66, 80, 18, 64, 10,
        ]);
        poly([36, 10, 50, 28, 64, 10, 72, 24, 50, 42, 28, 24]);
        stroke(50, 42, 50, 90);
        stroke(33, 66, 42, 66);
        stroke(58, 66, 67, 66);
      case Garment.swimwear:
        // Short-sleeved one-piece rash suit.
        poly([
          36, 10, 14, 26, 22, 42, 32, 36, 30, 62, 24, 90, 45, 90, //
          50, 72, 55, 90, 76, 90, 70, 62, 68, 36, 78, 42, 86, 26, 64, 10,
        ]);
        stroke(50, 12, 50, 40);
        stroke(31, 56, 69, 56);
      case Garment.shoes:
        shape(Path()
          ..moveTo(10, 34)
          ..lineTo(38, 30)
          ..quadraticBezierTo(48, 52, 74, 54)
          ..quadraticBezierTo(92, 56, 92, 72)
          ..lineTo(10, 72)
          ..close());
        canvas.drawLine(const Offset(12, 77), const Offset(90, 77), thick);
        stroke(8, 82, 92, 82);
        stroke(42, 48, 50, 40);
        stroke(51, 53, 58, 45);
      case Garment.sandals:
        for (final x in [30.0, 70.0]) {
          shape(Path()
            ..addRRect(RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(x, 50), width: 30, height: 78),
              const Radius.circular(15),
            )));
          stroke(x, 26, x - 14, 48);
          stroke(x, 26, x + 14, 48);
          stroke(x - 14, 66, x + 14, 66);
        }
      case Garment.boots:
        shape(Path()
          ..moveTo(26, 10)
          ..lineTo(58, 10)
          ..lineTo(58, 52)
          ..quadraticBezierTo(88, 56, 88, 78)
          ..lineTo(26, 78)
          ..close());
        poly([22, 78, 92, 78, 92, 90, 22, 90]);
        stroke(26, 22, 58, 22);
        stroke(44, 36, 58, 36);
        stroke(44, 48, 58, 48);
      case Garment.hat:
        shape(Path()..addOval(const Rect.fromLTRB(4, 54, 96, 82)));
        shape(Path()
          ..moveTo(26, 66)
          ..cubicTo(26, 10, 74, 10, 74, 66)
          ..quadraticBezierTo(50, 76, 26, 66)
          ..close());
        canvas.drawPath(
          Path()
            ..moveTo(27, 56)
            ..quadraticBezierTo(50, 66, 73, 56),
          line,
        );
      case Garment.beanie:
        shape(Path()
          ..moveTo(18, 66)
          ..cubicTo(18, 14, 82, 14, 82, 66)
          ..close());
        shape(Path()
          ..addOval(Rect.fromCircle(center: const Offset(50, 20), radius: 9)));
        shape(Path()
          ..addRRect(
              RRect.fromLTRBR(12, 64, 88, 84, const Radius.circular(7))));
        for (final x in [28.0, 42.0, 58.0, 72.0]) {
          stroke(x, 68, x, 80);
        }
      case Garment.gloves:
        for (final mirror in [false, true]) {
          double x(double value) => mirror ? 100 - value : value;
          shape(Path()
            ..moveTo(x(12), 72)
            ..lineTo(x(10), 34)
            ..quadraticBezierTo(x(12), 14, x(24), 14)
            ..quadraticBezierTo(x(36), 14, x(36), 34)
            ..lineTo(x(36), 46)
            ..quadraticBezierTo(x(46), 34, x(47), 46)
            ..quadraticBezierTo(x(46), 60, x(36), 72)
            ..close());
          shape(Path()
            ..addRect(Rect.fromPoints(Offset(x(10), 72), Offset(x(38), 86))));
        }
      case Garment.sunglasses:
        for (final left in [8.0, 54.0]) {
          shape(Path()
            ..addRRect(RRect.fromRectAndCorners(
              Rect.fromLTWH(left, 36, 38, 30),
              topLeft: const Radius.circular(6),
              topRight: const Radius.circular(6),
              bottomLeft: const Radius.circular(16),
              bottomRight: const Radius.circular(16),
            )));
          stroke(left + 10, 54, left + 18, 44);
        }
        stroke(46, 44, 54, 44);
      case Garment.scarf:
        poly([54, 36, 72, 34, 80, 88, 60, 90]);
        poly([32, 36, 52, 36, 46, 92, 24, 90]);
        shape(Path()..addOval(const Rect.fromLTRB(20, 10, 80, 46)));
        canvas.drawOval(const Rect.fromLTRB(33, 15, 67, 31), line);
        stroke(27, 80, 46, 82);
        stroke(60, 80, 78, 78);
      case Garment.bag:
        canvas.drawArc(
            const Rect.fromLTRB(30, 8, 70, 60), 3.14159, 3.14159, false, line);
        shape(Path()
          ..addRRect(
              RRect.fromLTRBR(16, 34, 84, 90, const Radius.circular(12))));
        shape(Path()
          ..moveTo(16, 46)
          ..quadraticBezierTo(16, 34, 28, 34)
          ..lineTo(72, 34)
          ..quadraticBezierTo(84, 34, 84, 46)
          ..quadraticBezierTo(50, 74, 16, 46)
          ..close());
        dot(50, 60);
      case Garment.umbrella:
        shape(Path()
          ..moveTo(6, 52)
          ..cubicTo(10, 2, 90, 2, 94, 52)
          ..quadraticBezierTo(79, 42, 65, 52)
          ..quadraticBezierTo(50, 42, 35, 52)
          ..quadraticBezierTo(21, 42, 6, 52)
          ..close());
        stroke(50, 8, 50, 14);
        canvas.drawPath(
          Path()
            ..moveTo(50, 48)
            ..lineTo(50, 82)
            ..quadraticBezierTo(50, 92, 41, 92)
            ..quadraticBezierTo(34, 92, 34, 84),
          line,
        );
    }
  }

  static Path _poly(List<double> xy, {bool close = true}) {
    final path = Path()..moveTo(xy[0], xy[1]);
    for (var i = 2; i < xy.length; i += 2) {
      path.lineTo(xy[i], xy[i + 1]);
    }
    if (close) path.close();
    return path;
  }

  @override
  bool shouldRepaint(_GarmentPainter oldDelegate) =>
      oldDelegate.garment != garment || oldDelegate.color != color;
}
