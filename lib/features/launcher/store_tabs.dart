import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/art.dart';
import '../../core/ui.dart';
import 'appearance.dart';

/// One floating bar. Each tab's hit area follows its visible selection.
class StoreTabs extends StatelessWidget {
  const StoreTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
    required this.accent,
    required this.dark,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  final Color accent;
  final bool dark;

  Widget _tab(BuildContext context, int i) {
    final active = i == selected;
    final color = active
        ? accent
        : dark
        ? Colors.white
        : Colors.black;
    final symbol = switch (i) {
      1 => SystemSymbol.games,
      2 => SystemSymbol.apps,
      4 => SystemSymbol.search,
      _ => null,
    };
    void select() => onSelect(i);
    return Semantics(
      button: true,
      selected: active,
      label: labels[i],
      excludeSemantics: true,
      onTap: select,
      child: PressScale(
        key: Key('store-tab-$i'),
        onTap: select,
        child: SizedBox(
          height: 54,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                duration: motion(context, 270),
                curve: Curves.easeOutBack,
                scale: active ? 1.04 : 1,
                child: SizedBox.square(
                  dimension: 28,
                  child:
                      symbol?.icon(size: 28, color: color) ??
                      CustomPaint(
                        painter: _StoreGlyph(today: i == 0, color: color),
                      ),
                ),
              ),
              const SizedBox(height: 1),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    labels[i],
                    maxLines: 1,
                    style: systemText(
                      11,
                      color: color,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(40);
    final items = List.generate(labels.length, (i) => _tab(context, i));
    const extra = .14;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x1a000000),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            key: const Key('store-tabs'),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: dark
                    ? const [Color(0xd937373b), Color(0xc41c1c1e)]
                    : const [Color(0xedffffff), Color(0xbff9f9fb)],
              ),
              border: Border.all(
                color: dark ? Colors.white24 : const Color(0x1c707076),
                width: .65,
              ),
              borderRadius: radius,
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: selected.toDouble()),
              curve: Curves.easeOutCubic,
              duration: motion(context, 295),
              builder: (_, position, _) {
                double proximity(int i) =>
                    (1 - (i - position).abs()).clamp(0.0, 1.0);
                return Stack(
                  children: [
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment(
                          position * 2 / (items.length - 1) - 1,
                          0,
                        ),
                        child: FractionallySizedBox(
                          widthFactor: (1 + extra) / (items.length + extra),
                          heightFactor: 1,
                          child: DecoratedBox(
                            key: const Key('store-selection'),
                            decoration: BoxDecoration(
                              color: dark
                                  ? Colors.white12
                                  : const Color(0x11000000),
                              borderRadius: radius,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < items.length; i++)
                          Expanded(
                            flex: (1000 * (1 + extra * proximity(i))).round(),
                            child: items[i],
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// The Today page and the isometric Arcade joystick differ from the standard
// newspaper and game-controller symbols provided by Cupertino.
class _StoreGlyph extends CustomPainter {
  const _StoreGlyph({required this.today, required this.color});
  final bool today;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 28);
    final ink = Paint()..color = color;
    if (today) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(5.5, 3, 17, 22),
          const Radius.circular(3),
        ),
        ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      ink
        ..style = PaintingStyle.fill
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(9, 7), const Offset(19, 7), ink);
      canvas.drawLine(const Offset(9, 10), const Offset(16, 10), ink);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(8.5, 13, 11, 9),
          const Radius.circular(1.5),
        ),
        ink,
      );
      return;
    }
    final base = Path()
      ..moveTo(1, 17)
      ..lineTo(14, 22.5)
      ..lineTo(27, 17)
      ..lineTo(27, 20)
      ..quadraticBezierTo(27, 21, 26, 21.5)
      ..lineTo(15, 26)
      ..quadraticBezierTo(14, 26.5, 13, 26)
      ..lineTo(2, 21.5)
      ..quadraticBezierTo(1, 21, 1, 20)
      ..close();
    canvas.drawPath(base, ink);
    final top = Path()
      ..moveTo(2, 14)
      ..lineTo(11.5, 10)
      ..lineTo(11.5, 14.5)
      ..cubicTo(11.5, 18, 16.5, 18, 16.5, 14.5)
      ..lineTo(16.5, 10)
      ..lineTo(26, 14)
      ..quadraticBezierTo(27.5, 15, 26, 16)
      ..lineTo(14, 21)
      ..lineTo(2, 16)
      ..quadraticBezierTo(.5, 15, 2, 14)
      ..close();
    canvas.drawPath(top, ink);
    canvas.drawCircle(const Offset(14, 5), 3.6, ink);
    canvas.drawLine(
      const Offset(14, 7),
      const Offset(14, 15),
      ink
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_StoreGlyph oldDelegate) =>
      color != oldDelegate.color || today != oldDelegate.today;
}
