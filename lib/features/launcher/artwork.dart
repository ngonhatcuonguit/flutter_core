import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import '../../core/art.dart';
import '../../core/localization.dart';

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
      [0xffaed8e1, 0xffd5e9e9, 0xffd2e4f6, 0xff40ade4],
      Alignment.topCenter,
      Alignment.bottomCenter,
    );
    final top = Path()
      ..moveTo(215, -55)
      ..cubicTo(81, 132, 119, 355, 339, 425)
      ..quadraticBezierTo(382, 436, 448, 436)
      ..lineTo(448, -55)
      ..close();
    fill(
      top,
      const Rect.fromLTRB(126, 0, 403, 435),
      [0xff010926, 0xff08205c, 0xff2452c3, 0xff81afff, 0xffd5f6ff],
      Alignment.topRight,
      Alignment.bottomLeft,
    );
    // Separate the blue glass edge from the sky and the pale fold beneath it.
    canvas.save();
    canvas.clipPath(top);
    canvas.drawPaint(
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xa1ccffff), Color(0x7c779cff), Color(0x003c67f0)],
        ).createShader(const Rect.fromLTRB(17, 12, 357, 352)),
    );
    final edge = Path()
      ..moveTo(255, -38)
      ..cubicTo(349, 83, 394, 267, 342, 426)
      ..lineTo(435, 447)
      ..lineTo(435, -38)
      ..close();
    fill(
      edge,
      const Rect.fromLTRB(255, 0, 400, 430),
      [0xff010929, 0xff091248, 0xff142e99, 0xff3687ff],
      Alignment.topCenter,
      Alignment.bottomCenter,
    );
    canvas.drawPath(
      edge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..color = const Color(0x887ac4ff),
    );
    canvas.drawPath(
      top,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = const Color(0x4c052896),
    );
    canvas.restore();
    canvas.drawOval(
      const Rect.fromLTWH(183, 425, 182, 142),
      Paint()
        ..color = const Color(0xd6fff7ec)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 21),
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
      [0xffa3e9ee, 0xffa8e7e1, 0xff46c7d3, 0xff0772cf],
      Alignment.topLeft,
      Alignment.bottomRight,
    );
    final fold = Path()
      ..moveTo(-45, 258)
      ..cubicTo(111, 290, 242, 415, 286, 556)
      ..cubicTo(248, 659, 123, 773, -70, 815)
      ..close();
    fill(
      fold.shift(const Offset(-6, -10)),
      Rect.fromLTRB(0, 285, 309, 830),
      [0x22f6fdff, 0xaa62edd2, 0xad73ece8],
      Alignment.topRight,
      Alignment.bottomLeft,
      blur: 16,
    );
    fill(
      fold,
      Rect.fromLTRB(0, 280, 298, 790),
      [0xa4d2f7f4, 0x9eaff4ee, 0xd398e2dc, 0xd15ad5d0, 0xc41da5b8],
      Alignment.topCenter,
      Alignment.bottomCenter,
    );
    canvas.drawPath(
      fold,
      Paint()
        ..color = const Color(0x79c4ffff)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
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

/// Stable IDs for local tiles. Only the store and exercise open routes.
enum LauncherApp {
  faceTime('FaceTime', 'facetime', vector: true),
  calendar('カレンダー', 'calendar', vector: true),
  photos('写真', 'photos'),
  camera('カメラ', 'camera', vector: true),
  mail('メール', 'inbox', vector: true),
  notes('メモ', 'notes'),
  reminders('リマインダー', 'reminders', vector: true),
  clock('時計', 'clock', vector: true),
  tv('TV', 'tv'),
  games('ゲーム', 'games'),
  store('App Store', 'store', vector: true),
  maps('マップ', 'maps'),
  health('ヘルスケア', 'health'),
  wallet('ウォレット', 'wallet'),
  settings('設定', 'settings', vector: true),
  files('ファイル', 'files'),
  weather('天気', 'weather', vector: true),
  stocks('株価', 'stocks', vector: true),
  find('探す', 'find', vector: true),
  home('ホーム', 'home', vector: true),
  podcast('ポッドキャスト', 'podcast', vector: true),
  books('ブック', 'books', vector: true),
  fitness('フィットネス', 'fitness', vector: true),
  watch('Watch', 'watch', vector: true),
  contacts('連絡先', 'contacts', vector: true),
  preview('プレビュー', 'preview', vector: true),
  utilities('ユーティリティ', 'utilities', vector: true),
  movies('iTunes Store', 'movies', vector: true),
  translate('翻訳', 'translate', vector: true),
  freeform('フリーボード', 'freeform', vector: true),
  journal('ジャーナル', 'journal', vector: true),
  tips('ヒント', 'tips'),
  gmail('Gmail', 'gmail'),
  exercise('', 'training', vector: true),
  token('トークン', 'token', vector: true),
  auth('Authenticator', 'auth'),
  outlook('Outlook', 'outlook'),
  phone('電話', 'phone'),
  safari('Safari', 'browser', vector: true),
  messages('メッセージ', 'messages'),
  music('ミュージック', 'music', vector: true),
  control('SmartControlPlus', 'smart'),
  workvivo('Workvivo', 'workvivo'),
  tiktok('TikTok', 'tiktok'),
  facebook('Facebook', 'facebook'),
  line('LINE', 'line'),
  youtube('YouTube', 'youtube'),
  chrome('Chrome', 'chrome'),
  instagram('Instagram', 'instagram'),
  xSocial('X', 'x_social'),
  spotify('Spotify', 'spotify'),
  netflix('Netflix', 'netflix'),
  googleMaps('Google マップ', 'google_maps'),
  google('Google', 'google'),
  googlePhotos('Google フォト', 'google_photos'),
  amazon('Amazon', 'amazon'),
  zoom('Zoom', 'zoom'),
  whatsapp('WhatsApp', 'whatsapp'),
  yahoo('Yahoo! JAPAN', 'yahoo'),
  mercari('メルカリ', 'mercari'),
  drive('ドライブ', 'drive'),
  calculator('計算機', 'calculator'),
  shortcuts('ショートカット', 'shortcuts'),
  voiceMemos('ボイスメモ', 'voice_memos'),
  measure('計測', 'measure'),
  messenger('Messenger', 'messenger'),
  zalo('Zalo', 'zalo'),
  magnifier('拡大鏡', 'magnifier'),
  support('Apple サポート', 'support'),
  garageBand('GarageBand', 'garage_band');

  const LauncherApp(this.label, this.asset, {this.vector = false});
  final String label;
  final String asset;
  final bool vector;

  String get path => vector
      ? 'assets/compiled_icons/app_$asset.vec'
      : 'assets/launcher/$asset.png';
}

const homeApps = [
  LauncherApp.faceTime,
  LauncherApp.calendar,
  LauncherApp.photos,
  LauncherApp.camera,
  LauncherApp.mail,
  LauncherApp.notes,
  LauncherApp.reminders,
  LauncherApp.clock,
  LauncherApp.tv,
  LauncherApp.games,
  LauncherApp.store,
  LauncherApp.maps,
  LauncherApp.health,
  LauncherApp.wallet,
  LauncherApp.settings,
  LauncherApp.files,
  LauncherApp.tips,
  LauncherApp.gmail,
  LauncherApp.exercise,
  LauncherApp.token,
  LauncherApp.auth,
  LauncherApp.outlook,
];
const secondApps = [
  LauncherApp.weather,
  LauncherApp.stocks,
  LauncherApp.find,
  LauncherApp.home,
  LauncherApp.podcast,
  LauncherApp.books,
  LauncherApp.fitness,
  LauncherApp.watch,
  LauncherApp.contacts,
  LauncherApp.shortcuts,
  LauncherApp.calculator,
  LauncherApp.translate,
  LauncherApp.line,
  LauncherApp.youtube,
  LauncherApp.instagram,
  LauncherApp.xSocial,
  LauncherApp.googleMaps,
  LauncherApp.chrome,
  LauncherApp.tiktok,
  LauncherApp.spotify,
  LauncherApp.facebook,
  LauncherApp.messenger,
];
const dockApps = [
  LauncherApp.phone,
  LauncherApp.safari,
  LauncherApp.messages,
  LauncherApp.music,
];
const suggestedApps = [
  LauncherApp.facebook,
  LauncherApp.messenger,
  LauncherApp.tiktok,
  LauncherApp.zalo,
  LauncherApp.photos,
  LauncherApp.maps,
  LauncherApp.mail,
  LauncherApp.notes,
];

class TileArt extends StatelessWidget {
  const TileArt(this.app, {super.key, required this.size});
  final LauncherApp app;
  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * .252);
    final Widget graphic = app.vector
        ? Art('app_${app.asset}', size)
        : Image.asset(
            app.path,
            width: size,
            height: size,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
            excludeFromSemantics: true,
          );
    return RepaintBoundary(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: const [
            BoxShadow(
              color: Color(0x17041433),
              blurRadius: 4,
              offset: Offset(0, 1.6),
            ),
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 1,
              offset: Offset(0, .5),
            ),
          ],
        ),
        child: ClipRSuperellipse(
          borderRadius: radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (app == LauncherApp.tv)
                ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.saturation,
                  ),
                  child: graphic,
                )
              else
                graphic,
              if (app == LauncherApp.calendar || app == LauncherApp.clock)
                _LiveFace(calendar: app == LauncherApp.calendar),
              if (app.vector)
                DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: RoundedSuperellipseBorder(
                      borderRadius: radius,
                      side: const BorderSide(
                        width: .6,
                        color: Color(0x80ffffff),
                      ),
                    ),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0x45ffffff),
                        Color(0x00ffffff),
                        Color(0x00ffffff),
                        Color(0x0502203d),
                        Color(0x24ffffff),
                      ],
                      stops: [0, .19, .56, .84, 1],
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

/// Time changes repaint the face only. The launcher is idle under other routes.
class _LiveFace extends StatefulWidget {
  const _LiveFace({required this.calendar});
  final bool calendar;
  @override
  State<_LiveFace> createState() => _LiveFaceState();
}

class _LiveFaceState extends State<_LiveFace> {
  Timer? timer;
  late DateTime time;
  late final AppLifecycleListener lifecycle;
  bool visible = false;
  bool active = true;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        active = state == AppLifecycleState.resumed;
        if (mounted) setState(_refresh);
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Flutter 3.35.7 (Android) predates TickerMode.valuesOf.
    // ignore: deprecated_member_use
    visible = TickerMode.of(context);
    _refresh();
  }

  void _refresh() {
    timer?.cancel();
    time = clock.now();
    if (!visible || !active) return;
    final next = widget.calendar
        ? DateTime(time.year, time.month, time.day + 1)
        : DateTime.fromMillisecondsSinceEpoch(
            (time.millisecondsSinceEpoch ~/ 1000 + 1) * 1000,
          );
    timer = Timer(next.difference(time), () {
      if (mounted) setState(_refresh);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.calendar
      ? FittedBox(
          child: SizedBox.square(
            dimension: 64,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  top: 6,
                  child: Text(
                    context.tr('weekdays').split('|')[time.weekday - 1],
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(
                      fontSize: 10.7,
                      height: 1.16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xffff2424),
                    ),
                  ),
                ),
                Positioned(
                  top: 17.8,
                  child: Text(
                    '${time.day}',
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(
                      fontSize: 37.5,
                      height: 1.05,
                      letterSpacing: -1.1,
                      fontWeight: FontWeight.w300,
                      color: Color(0xff1c1c1e),
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
      : CustomPaint(painter: _Hands(time));
}

class _Hands extends CustomPainter {
  const _Hands(this.time);
  final DateTime time;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / 64);
    final ink = Paint()..strokeCap = StrokeCap.round;
    void hand(
      double turns,
      double length,
      double tail,
      double width,
      Color color,
    ) {
      canvas.save();
      canvas.rotate(turns * math.pi * 2);
      canvas.drawLine(
        Offset(0, tail),
        Offset(0, -length),
        ink
          ..strokeWidth = width
          ..color = color,
      );
      canvas.restore();
    }

    hand((time.hour + time.minute / 60) / 12, 13, 1, 2.3, Colors.black);
    hand((time.minute + time.second / 60) / 60, 24, 1, 2.1, Colors.black);
    canvas.drawCircle(Offset.zero, 1.9, ink);
    const orange = Color(0xffff8700);
    hand(time.second / 60, 25.4, 4, .8, orange);
    canvas.drawCircle(Offset.zero, 1, ink);
  }

  @override
  bool shouldRepaint(_Hands oldDelegate) => oldDelegate.time != time;
}

/// Measure the painted app icon at gesture time, independently of its label,
/// hit area and position in a scrolling grid or a library list.
class IconAnchor extends StatefulWidget {
  const IconAnchor({super.key, required this.builder});
  final Widget Function(GlobalKey key, Rect Function() bounds) builder;

  @override
  State<IconAnchor> createState() => IconAnchorState();
}

class IconAnchorState extends State<IconAnchor> {
  final icon = GlobalKey();

  Rect bounds() {
    final box = icon.currentContext!.findRenderObject()! as RenderBox;
    return Rect.fromCenter(
      center: box.localToGlobal(box.size.center(Offset.zero)),
      width: box.size.width,
      height: box.size.height,
    );
  }

  @override
  Widget build(BuildContext context) => widget.builder(icon, bounds);
}
