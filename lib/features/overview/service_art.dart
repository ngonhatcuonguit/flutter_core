import 'package:flutter/material.dart';
import '../../core/ui.dart';

/// The reference uses a thin two-tone stroke, including in 28px catalog tiles.
class ServiceArt extends CustomPainter {
  const ServiceArt(this.index);
  final int index;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 32, size.height / 32);
    const coral = Color(0xffe95158);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.5;
    void path(List<double> points, [Color color = navy]) {
      final shape = Path()..moveTo(points.first, points[1]);
      for (var i = 2; i < points.length; i += 2) {
        shape.lineTo(points[i], points[i + 1]);
      }
      canvas.drawPath(shape, stroke..color = color);
    }

    void box(
      double left,
      double top,
      double w,
      double h, {
      double r = 2,
      Color color = navy,
    }) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, w, h),
          Radius.circular(r),
        ),
        stroke..color = color,
      );
    }

    void disc(
      double x,
      double y,
      double radius, {
      Color color = navy,
      bool fill = false,
    }) {
      if (fill) {
        canvas.drawCircle(Offset(x, y), radius, Paint()..color = Colors.white);
      }
      canvas.drawCircle(Offset(x, y), radius, stroke..color = color);
    }

    void yen(double x, double y, [Color color = navy]) {
      path([x - 3, y - 4, x, y, x + 3, y - 4], color);
      path([x, y, x, y + 4], color);
      for (final offset in [-.2, 2.1]) {
        path([x - 2.6, y + offset, x + 2.6, y + offset], color);
      }
    }

    void arrow(double x, double y) {
      path([x, y + 12, x, y, x - 4, y + 4, x, y, x + 4, y + 4], blue);
    }

    switch (index) {
      case 0:
        path([19, 4, 5, 4, 4, 5, 4, 28, 24, 28, 24, 21]);
        path([8, 15, 13, 11, 18, 15, 8, 15]);
        for (final x in [9.5, 13.0, 16.5]) {
          path([x, 18, x, 21]);
        }
        path([8, 24, 18, 24]);
        arrow(25, 3);
      case 1:
        path([4, 4, 23, 4, 23, 6, 4, 6, 4, 4]);
        path([8, 8, 8, 23, 14, 23], coral);
        path([12, 10, 12, 16, 15, 13], coral);
        box(17, 13, 11, 16, r: 1);
        path([17, 17, 28, 17]);
        path([17, 25, 28, 25]);
        path([21, 27, 23, 27]);
      case 2:
        canvas.drawArc(
          const Rect.fromLTWH(4, 4, 24, 24),
          2.55,
          5.62,
          false,
          stroke..color = navy,
        );
        path([3, 20, 5, 25, 10, 23]);
        path([16, 8, 16, 17, 21, 17], blue);
      case 3:
        path([11, 5, 28, 5, 28, 27, 11, 27]);
        yen(20, 15, coral);
        for (final y in [11.0, 16.0, 21.0]) {
          path([y / 3 - 1, y, 11, y]);
        }
      case 4:
        box(3, 6, 22, 20);
        path([3, 12, 25, 12]);
        path([9, 3, 9, 8]);
        path([19, 3, 19, 8]);
        for (final x in [7.0, 11.0, 15.0]) {
          for (final y in [16.0, 20.0]) {
            path([x, y, x + .7, y]);
          }
        }
        disc(22, 22, 7.7, fill: true);
        yen(22, 22, blue);
      case 5:
        box(3, 7, 26, 18);
        path([3, 11, 29, 11, 29, 13, 3, 13]);
        path([14, 19, 16, 22, 18, 18, 20, 22, 22, 18, 25, 18], blue);
      case 6:
        disc(12, 9, 5);
        path([10, 7, 14, 7, 14, 10, 12, 12], blue);
        path([4, 27, 4, 21, 9, 17, 15, 17, 18, 20, 18, 27, 4, 27]);
        path([10, 22, 10, 26, 13, 26, 13, 22]);
        arrow(25, 12);
        path([22, 16, 18, 16, 16, 13, 19, 10, 22, 11]);
      case 7:
        box(3, 6, 26, 20, color: coral);
        path([6, 21, 12, 15, 17, 19, 25, 11, 21, 11, 25, 11, 25, 15], coral);
      case 8:
        disc(16, 16, 12);
        disc(16, 16, 9, color: blue);
        path([
          19,
          12,
          14,
          12,
          13,
          14,
          14,
          16,
          18,
          16,
          19,
          18,
          18,
          20,
          13,
          20,
          16,
          20,
          16,
          22,
        ]);
        path([16, 10, 16, 12]);
      case 9:
        disc(10, 10, 7);
        path([13, 7, 8, 7, 8, 10, 12, 10, 12, 13, 7, 13]);
        path([10, 5, 10, 15]);
        disc(21, 21, 7);
        yen(21, 21, blue);
        path([20, 4, 26, 6, 28, 12, 24, 10]);
        path([4, 19, 6, 25, 10, 27, 9, 23]);
      case 10:
        path([2, 14, 14, 3, 26, 14, 23, 14, 23, 26, 5, 26, 5, 14, 2, 14]);
        box(11, 17, 6, 9, r: 0);
        disc(23, 22, 7, fill: true);
        yen(23, 22, blue);
      case 11:
        disc(16, 10, 7);
        yen(16, 10, blue);
        path([
          4,
          21,
          9,
          18,
          15,
          19,
          19,
          19,
          19,
          22,
          13,
          22,
          20,
          22,
          27,
          18,
          29,
          20,
          20,
          27,
          11,
          27,
          6,
          29,
        ]);
      case 12:
        box(4, 12, 24, 5, r: 1);
        box(6, 17, 20, 12, r: 1);
        path([14, 13, 14, 29, 18, 29, 18, 13]);
        path([
          16,
          12,
          7,
          9,
          6,
          5,
          10,
          3,
          13,
          5,
          16,
          12,
          20,
          4,
          24,
          3,
          27,
          7,
          25,
          10,
          16,
          12,
        ], blue);
      case 13:
        path([3, 14, 16, 4, 29, 14, 26, 14, 26, 27, 6, 27, 6, 14, 3, 14]);
        path([10, 25, 14, 16, 19, 16, 21, 18, 20, 21, 13, 21], blue);
    }
  }

  @override
  bool shouldRepaint(ServiceArt old) => old.index != index;
}
