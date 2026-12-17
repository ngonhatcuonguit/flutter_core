import 'package:flutter/material.dart';
import '../../core/art.dart';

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
      [0xffa7d1d8, 0xffc8e4df, 0xffc7dcf0, 0xff299fdf],
      Alignment.topCenter,
      Alignment.bottomCenter,
    );
    final top = Path()
      ..moveTo(210, -55)
      ..cubicTo(115, 106, 99, 312, 331, 418)
      ..lineTo(450, 433)
      ..lineTo(450, -55)
      ..close();
    fill(
      top,
      Rect.fromLTRB(108, -50, 390, 540),
      [0xff05142f, 0xff163071, 0xff4276d8, 0xff8eb3f0, 0xffd6e7ff],
      Alignment.topRight,
      Alignment.bottomLeft,
    );
    fill(
      Path()
        ..moveTo(251, -45)
        ..cubicTo(335, 108, 400, 268, 347, 436)
        ..lineTo(435, -40)
        ..close(),
      screen,
      [0xff01071f, 0xff061636, 0xff225fcf],
      Alignment.topLeft,
      Alignment.bottomRight,
    );
    // Soft reflected light over the fold and a deeper blue along its rim.
    canvas.drawOval(
      const Rect.fromLTWH(220, 107, 212, 339),
      Paint()
        ..color = const Color(0x44031589)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 32),
    );
    canvas.drawOval(
      const Rect.fromLTWH(153, 388, 197, 156),
      Paint()
        ..color = const Color(0x8cfffade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 29),
    );
    final aqua = Path()
      ..moveTo(-40, 293)
      ..cubicTo(219, 322, 344, 558, 311, 889)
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
      [0xff9ce6e8, 0xffb4e5d8, 0xff50c1d3, 0xff0072ad],
      Alignment.topLeft,
      Alignment.bottomRight,
    );
    final fold = Path()
      ..moveTo(-52, 162)
      ..cubicTo(123, 230, 191, 401, 291, 555)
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
      [0x12ffffff, 0x46c4ede8, 0xbc95e4cc, 0xde75d2c5, 0xf5228e9f],
      Alignment.topCenter,
      Alignment.bottomCenter,
    );
    canvas.drawPath(
      fold,
      Paint()
        ..color = const Color(0x45cbffff)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    fill(
      Path()
        ..moveTo(-42, 800)
        ..cubicTo(78, 723, 175, 812, 454, 885)
        ..lineTo(444, 880)
        ..close(),
      Rect.fromLTRB(40, 745, 440, 851),
      [0xff102780, 0xff0c358d, 0xff168cb7],
      Alignment.centerLeft,
      Alignment.centerRight,
      blur: 16,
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
  'iTunes Store',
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
const tileAssets = [
  'app_weather',
  'app_stocks',
  'app_find',
  'app_home',
  'app_podcast',
  'app_books',
  'app_fitness',
  'app_watch',
  'app_contacts',
  'app_files',
  'app_preview',
  'app_utilities',
  'app_movies',
  'app_translate',
  'app_freeform',
  'app_journal',
  'app_tips',
  'app_mail',
  'app_training',
  'app_token',
  'app_auth',
  'app_outlook',
  'app_phone',
  'app_browser',
  'app_messages',
  'app_music',
];

class TileArt extends StatelessWidget {
  const TileArt(this.index, {super.key, required this.size});
  final int index;
  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * .242);
    return RepaintBoundary(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: const [
            BoxShadow(
              color: Color(0x1c021532),
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
            BoxShadow(
              color: Color(0x12021532),
              blurRadius: 1.5,
              offset: Offset(0, .7),
            ),
          ],
        ),
        child: ClipRSuperellipse(
          borderRadius: radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Art(tileAssets[index], size),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: const Color(0x63ffffff), width: .7),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0x57ffffff),
                      Color(0x13ffffff),
                      Color(0x00ffffff),
                      Color(0x0602203d),
                      Color(0x1effffff),
                    ],
                    stops: [0, .14, .52, .86, 1],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
