import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/ui.dart';

/// Layered curved surfaces, drawn at device resolution.
class Wallpaper extends CustomPainter {
  const Wallpaper();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 384, size.height / 848);
    void fill(
      Path path,
      Rect bounds,
      List<int> colors,
      Alignment a,
      Alignment b, {
      double blur = 0,
    }) {
      final paint = Paint()
        ..shader = LinearGradient(
          begin: a,
          end: b,
          colors: colors.map(Color.new).toList(),
        ).createShader(bounds);
      if (blur > 0) paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
      canvas.drawPath(path, paint);
    }

    final screen = const Rect.fromLTWH(0, 0, 384, 848);
    fill(
      Path()..addRect(screen),
      screen,
      [0xff8dbed4, 0xffe2ebe4, 0xffc4dff6, 0xff298ee2],
      Alignment.topCenter,
      Alignment.bottomCenter,
    );
    final top = Path()
      ..moveTo(216, -55)
      ..cubicTo(115, 106, 82, 285, 330, 409)
      ..lineTo(450, 433)
      ..lineTo(450, -55)
      ..close();
    fill(
      top,
      Rect.fromLTRB(108, -50, 390, 540),
      [0xff040f30, 0xff14317d, 0xff386ded, 0xffa6cdfd, 0xffe5f0fe],
      Alignment.topRight,
      Alignment.bottomLeft,
    );
    fill(
      Path()
        ..moveTo(268, -45)
        ..cubicTo(390, 165, 301, 315, 421, 419)
        ..lineTo(435, -40)
        ..close(),
      screen,
      [0xff020d26, 0xff001366, 0xff1856fa],
      Alignment.topLeft,
      Alignment.bottomRight,
    );
    final aqua = Path()
      ..moveTo(-40, 293)
      ..cubicTo(217, 329, 354, 558, 311, 889)
      ..lineTo(-30, 889)
      ..close();
    fill(
      aqua.shift(const Offset(12, 0)),
      screen,
      [0x00008bbd, 0xc0009095],
      Alignment.topCenter,
      Alignment.bottomCenter,
      blur: 15,
    );
    fill(
      aqua,
      Rect.fromLTRB(-10, 300, 363, 847),
      [0xffc2fbf1, 0xffa9eee6, 0xff6bcae3, 0xff056fa8],
      Alignment.topLeft,
      Alignment.bottomRight,
    );
    final fold = Path()
      ..moveTo(-52, 162)
      ..cubicTo(110, 237, 168, 402, 291, 555)
      ..cubicTo(262, 653, 128, 821, -88, 844)
      ..close();
    fill(
      fold.shift(const Offset(-7, -8)),
      Rect.fromLTRB(0, 150, 309, 830),
      [0x00ffffff, 0x8895e5cf, 0xafa3f1f0],
      Alignment.topRight,
      Alignment.bottomLeft,
      blur: 18,
    );
    fill(
      fold,
      Rect.fromLTRB(0, 214, 298, 823),
      [0x18ffffff, 0x889af3dc, 0xb9a6f2db, 0xc543bdc1, 0xff105289],
      Alignment.topCenter,
      Alignment.bottomCenter,
    );
    canvas.drawPath(
      fold,
      Paint()
        ..color = const Color(0x77cbffff)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    fill(
      Path()
        ..moveTo(42, 880)
        ..cubicTo(144, 753, 300, 717, 454, 810)
        ..lineTo(444, 880)
        ..close(),
      Rect.fromLTRB(40, 745, 440, 851),
      [0xff133595, 0xff239cda, 0xff1c61bc],
      Alignment.centerLeft,
      Alignment.centerRight,
      blur: 9,
    );
  }

  @override
  bool shouldRepaint(Wallpaper oldDelegate) => false;
}

const tileNames = [
  '天気',
  '株価',
  '探す',
  'ホーム',
  'ポッドキャスト',
  'ブック',
  'フィットネス',
  'Watch',
  '連絡先',
  'ファイル',
  'プレビュー',
  'ユーティリティ',
  'ムービー',
  '翻訳',
  'フリーボード',
  'ジャーナル',
  'ヒント',
  'Gmail',
  '',
  'トークン',
  'Authenticator',
  'Outlook',
];
const bankIndex = 18;
const _symbols = <IconData>[
  CupertinoIcons.cloud_sun_fill,
  CupertinoIcons.waveform_path_ecg,
  Icons.radar,
  CupertinoIcons.house_fill,
  CupertinoIcons.antenna_radiowaves_left_right,
  CupertinoIcons.book_fill,
  Icons.trip_origin,
  CupertinoIcons.clock,
  CupertinoIcons.person_fill,
  CupertinoIcons.folder_fill,
  CupertinoIcons.camera_viewfinder,
  Icons.grid_view,
  CupertinoIcons.star_fill,
  Icons.translate_rounded,
  CupertinoIcons.signature,
  CupertinoIcons.book_solid,
  CupertinoIcons.lightbulb_fill,
  CupertinoIcons.envelope_fill,
  Icons.account_balance,
  Icons.verified_user_outlined,
  Icons.hub_rounded,
  CupertinoIcons.envelope_open_fill,
  CupertinoIcons.phone_fill,
  CupertinoIcons.compass,
  CupertinoIcons.chat_bubble_fill,
  CupertinoIcons.music_note_2,
];
const _palette = <List<int>>[
  [0xff27a7f8, 0xff124da5],
  [0xff343535, 0xff0c0c12],
  [0xffeffbff, 0xffb9dcfe],
  [0xffffffff, 0xfff4f8ff],
  [0xffdf76f3, 0xff7925be],
  [0xffffac21, 0xfff45f00],
  [0xff242427, 0xff050505],
  [0xff37353e, 0xff090913],
  [0xffe2e2d7, 0xffa5acaa],
  [0xffffffff, 0xffeef3fc],
  [0xff87d3fa, 0xff537eff],
  [0x8084a5e2, 0x7790bdff],
  [0xfff873dc, 0xff9436ed],
  [0xff162636, 0xff3bacd8],
  [0xff0aa8a9, 0xff04435f],
  [0xff37345d, 0xff131736],
  [0xffffe65d, 0xffffa004],
  [0xffffffff, 0xffeeeeee],
  [0xffffffff, 0xffffffff],
  [0xffffffff, 0xfff8eff5],
  [0xffffffff, 0xfff5faff],
  [0xfffcfdff, 0xffeff2ff],
  [0xff6cfa78, 0xff05ae35],
  [0xffffffff, 0xffe4f9ff],
  [0xff60fa6a, 0xff0bb725],
  [0xffff607c, 0xffe00039],
];

class TileArt extends StatelessWidget {
  const TileArt(this.index, {super.key, required this.size});
  final int index;
  final double size;
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * .237);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x270b2042),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _palette[index].map(Color.new).toList(),
        ),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: const Color(0x55ffffff), width: .7),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0x4affffff),
            Color(0x00ffffff),
            Color(0x03000000),
            Color(0x16000000),
          ],
          stops: [0, .33, .66, 1],
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: index == bankIndex
            ? Image.asset(trainingLogo, filterQuality: FilterQuality.medium)
            : FittedBox(
                child: SizedBox.square(dimension: 64, child: _graphic()),
              ),
      ),
    );
  }

  Widget _graphic() {
    Widget glyph(
      IconData symbol, {
      Color color = Colors.white,
      double width = 41,
    }) => Center(
      child: Icon(symbol, size: width, color: color),
    );
    Widget circle(double d, Color c, {double? stroke}) => Center(
      child: Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: stroke == null ? c : null,
          border: stroke == null ? null : Border.all(color: c, width: stroke),
        ),
      ),
    );
    switch (index) {
      case 0:
        return Stack(
          children: [
            Positioned(left: 28, top: 12, child: circle(24, Colors.amber)),
            Positioned(
              left: 10,
              bottom: 3,
              child: glyph(CupertinoIcons.cloud_fill, width: 43),
            ),
          ],
        );
      case 1:
        return Stack(
          children: [
            const Positioned(
              left: 39,
              top: 0,
              bottom: 0,
              child: VerticalDivider(width: 1, color: Colors.cyan),
            ),
            glyph(_symbols[index], width: 54),
            Positioned(top: 17, left: 35, child: circle(9, Colors.cyan)),
          ],
        );
      case 2:
        return Stack(
          children: [
            circle(54, const Color(0xff2bde76)),
            circle(39, Colors.white70, stroke: 1.2),
            circle(24, Colors.white60, stroke: 1.2),
            circle(19, Colors.white),
            circle(16, Colors.blue),
            const Positioned(
              top: 6,
              left: 30,
              child: Icon(Icons.navigation, size: 16, color: Colors.blueAccent),
            ),
          ],
        );
      case 3:
        return Stack(
          children: [
            glyph(_symbols[index], color: Colors.orange, width: 48),
            glyph(CupertinoIcons.house, color: Colors.amberAccent, width: 31),
          ],
        );
      case 4:
        return Stack(
          children: [
            circle(46, Colors.white54, stroke: 3.3),
            circle(32, Colors.white70, stroke: 3.3),
            Positioned(top: 18, left: 26, child: circle(12, Colors.white)),
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 21),
                child: Container(
                  width: 11,
                  height: 23,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(7),
                    color: Colors.white,
                    boxShadow: const [
                      BoxShadow(blurRadius: 2, color: Colors.purple),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      case 6:
        return Stack(
          children: [
            circle(50, const Color(0xffff275e), stroke: 5.5),
            circle(36, const Color(0xffa3f82b), stroke: 5.5),
            circle(22, Colors.cyanAccent, stroke: 5.5),
          ],
        );
      case 7:
        return Stack(
          children: [
            Center(child: Container(width: 31, color: Colors.black87)),
            Center(
              child: Container(
                width: 40,
                height: 45,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(width: 2, color: Colors.grey),
                ),
              ),
            ),
            glyph(_symbols[index], width: 27, color: Colors.white70),
          ],
        );
      case 8:
        return Stack(
          children: [
            circle(43, Colors.black26),
            glyph(_symbols[index], width: 36),
            ...List.generate(
              4,
              (i) => Positioned(
                right: 0,
                top: 9 + 12.0 * i,
                child: Container(
                  color: Colors.primaries[i * 4],
                  width: 5,
                  height: 12,
                ),
              ),
            ),
          ],
        );
      case 9:
        return glyph(_symbols[index], color: Colors.blue, width: 47);
      case 10:
        return Stack(
          children: [
            circle(45, navy),
            circle(34, const Color(0xff305ba0)),
            glyph(_symbols[index], width: 27),
          ],
        );
      case 11:
        return Padding(
          padding: const EdgeInsets.all(8),
          child: Wrap(
            spacing: 3,
            runSpacing: 3,
            children: List.generate(
              8,
              (i) => Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: [
                    navy,
                    Colors.indigo,
                    Colors.black87,
                    Colors.grey,
                  ][i % 4],
                ),
                child: Icon(_symbols[i], size: 10, color: Colors.white),
              ),
            ),
          ),
        );
      case 12:
        return Stack(
          children: [
            glyph(_symbols[index], width: 51, color: Colors.white70),
            glyph(CupertinoIcons.play_fill, width: 17, color: Colors.purple),
          ],
        );
      case 13:
        return Stack(
          children: [
            const Positioned(
              left: 9,
              top: 12,
              child: Icon(
                Icons.chat_bubble_rounded,
                size: 32,
                color: Colors.white,
              ),
            ),
            const Positioned(
              left: 17,
              top: 15,
              child: Text(
                'A',
                style: TextStyle(
                  fontSize: 15,
                  color: navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Positioned(
              bottom: 11,
              right: 9,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: navy,
                ),
                child: Text('文', style: jp(15, color: Colors.white)),
              ),
            ),
          ],
        );
      case 15:
        return ShaderMask(
          shaderCallback: (r) => const LinearGradient(
            colors: [Colors.blueAccent, Colors.pinkAccent, Colors.orangeAccent],
          ).createShader(r),
          child: glyph(Icons.auto_stories_rounded, width: 45),
        );
      case 17:
        return const CustomPaint(painter: _Envelope());
      case 19:
        return glyph(
          _symbols[index],
          color: const Color(0xffcf154a),
          width: 44,
        );
      case 20:
        return Stack(
          children: List.generate(
            6,
            (i) => Transform.rotate(
              angle: i * math.pi / 3,
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  margin: const EdgeInsets.only(top: 10),
                  width: 7,
                  height: 23,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: Colors.primaries[i * 3],
                  ),
                ),
              ),
            ),
          ),
        );
      case 21:
        return Stack(
          children: [
            Center(
              child: Transform.rotate(
                angle: -.56,
                child: Container(
                  width: 41,
                  height: 37,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(9),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xff23c6ff),
                        Color(0xff2244ca),
                        Color(0xff4536aa),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 10,
              bottom: 7,
              child: glyph(
                _symbols[index],
                width: 44,
                color: const Color(0xff0889dd),
              ),
            ),
          ],
        );
      case 23:
        return Stack(
          children: [
            circle(52, Colors.lightBlue),
            glyph(CupertinoIcons.compass, width: 49),
            Transform.rotate(
              angle: .72,
              child: glyph(
                Icons.navigation,
                width: 33,
                color: Colors.redAccent,
              ),
            ),
          ],
        );
      default:
        return glyph(_symbols[index]);
    }
  }
}

class _Envelope extends CustomPainter {
  const _Envelope();
  @override
  void paint(Canvas canvas, Size size) {
    void stroke(double x, double y, double u, double v, int color) {
      canvas.drawLine(
        Offset(x, y),
        Offset(u, v),
        Paint()
          ..color = Color(color)
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round,
      );
    }

    stroke(12, 17, 12, 47, 0xff4285f4);
    stroke(52, 17, 52, 47, 0xff34a853);
    stroke(12, 17, 32, 33, 0xffea4335);
    stroke(32, 33, 52, 17, 0xffea4335);
    stroke(52, 17, 52, 23, 0xfffbbc05);
  }

  @override
  bool shouldRepaint(_Envelope oldDelegate) => false;
}
