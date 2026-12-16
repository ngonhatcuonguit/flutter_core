import 'package:flutter/material.dart';
import '../../core/ui.dart';

/// Each fictional institution has a stable mark, independent of filtering.
class BankMark extends StatelessWidget {
  const BankMark(this.index, {super.key});
  final int index;

  static const emblems = [
    (Icons.wb_sunny_rounded, Color(0xffde3457), 'ASAHI'),
    (Icons.forest_rounded, Color(0xff036752), 'MORI'),
    (Icons.waves_rounded, Color(0xffbd4640), 'SHIO'),
    (Icons.eco, Color(0xff258c35), 'MIDORI'),
    (Icons.local_florist_rounded, Color(0xff26376f), 'SAKURA'),
    (Icons.auto_awesome_rounded, Color(0xffa82b55), 'HOSHI'),
    (Icons.ac_unit, Color(0xff1266a4), 'YUKI'),
    (Icons.cloud_rounded, Color(0xff2977a3), 'SORA'),
    (Icons.nightlight_round, Color(0xff437d4b), 'TSUKI'),
  ];

  @override
  Widget build(BuildContext context) {
    if (index == 0) return Image.asset(trainingLogo, height: 44, width: 44);
    final (glyph, color, title) = emblems[index];
    return ExcludeSemantics(
      child: SizedBox(
        height: 44,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Icon(
                glyph,
                color: index == 4 ? const Color(0xffd45686) : color,
                size: 27,
              ),
              Text(
                title,
                style: jp(
                  11,
                  color: color,
                  weight: 800,
                ).copyWith(letterSpacing: .45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
