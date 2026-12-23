import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import '../../core/art.dart';
import '../../core/localization.dart';
import 'appearance.dart';

/// Layered curved surfaces, drawn at device resolution.
class Wallpaper extends CustomPainter {
  const Wallpaper();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 430, size.height / 932);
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

    const screen = Rect.fromLTWH(0, 0, 430, 932);
    fill(
      Path()..addRect(screen),
      screen,
      [0xffa9d4dd, 0xffd2e5e9, 0xffe9eae0, 0xffc3def6, 0xff54b7ef],
      Alignment.topLeft,
      Alignment.bottomRight,
    );
    void glow(Rect bounds, Color color) {
      canvas.drawRect(
        screen,
        Paint()
          ..shader = RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ).createShader(bounds),
      );
    }

    final blue = Path()
      ..moveTo(227, -54)
      ..cubicTo(79, 141, 140, 435, 437, 479)
      ..lineTo(470, -54)
      ..close();
    fill(
      blue,
      const Rect.fromLTRB(140, 0, 430, 480),
      [0xff020b2b, 0xff0b2362, 0xff3b67ce, 0xff93baff, 0xffd4edfe],
      Alignment.topRight,
      Alignment.bottomLeft,
    );
    canvas.save();
    canvas.clipPath(blue);
    glow(const Rect.fromLTRB(30, 73, 380, 423), const Color(0x97dcfaff));
    final arc = Path()
      ..moveTo(295, -20)
      ..cubicTo(368, 98, 432, 270, 389, 487)
      ..lineTo(454, 512)
      ..lineTo(454, -20)
      ..close();
    fill(
      arc,
      const Rect.fromLTRB(295, 0, 430, 487),
      [0xff020925, 0xff0b205b, 0xff1745af, 0xff385dcd],
      Alignment.topCenter,
      Alignment.bottomCenter,
    );
    canvas.drawPath(
      arc,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0x655c97ee),
    );
    canvas.drawPath(
      blue,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..color = const Color(0x4fdbefff),
    );
    canvas.restore();

    // The aqua sheet overlaps the blue arc and bends under the frosted dock.
    final aqua = Path()
      ..moveTo(-40, 320)
      ..cubicTo(211, 383, 409, 614, 322, 984)
      ..lineTo(-40, 984)
      ..close();
    fill(
      aqua.shift(const Offset(7, 0)),
      screen,
      [0x000592ac, 0x992785bc],
      Alignment.topCenter,
      Alignment.bottomCenter,
      blur: 9,
    );
    fill(
      aqua,
      const Rect.fromLTRB(0, 302, 331, 924),
      [0xffb8e8df, 0xff90e1dc, 0xff64c6da, 0xff1598c2, 0xff12308c],
      Alignment.topCenter,
      Alignment.bottomCenter,
    );
    glow(const Rect.fromLTRB(235, 341, 521, 627), const Color(0x77d8e8f0));
    final fold = Path()
      ..moveTo(-20, 321)
      ..cubicTo(129, 361, 267, 482, 322, 623)
      ..cubicTo(247, 752, 127, 842, -20, 886)
      ..close();
    fill(
      fold,
      screen,
      [0xffc7f2e8, 0xff83dfd3, 0xff86e3dc, 0xff209bb8],
      Alignment.topLeft,
      Alignment.bottomRight,
    );
    canvas.save();
    canvas.clipPath(fold);
    glow(const Rect.fromLTRB(-196, 324, 375, 895), const Color(0xb7e1faf3));
    glow(const Rect.fromLTRB(-120, 380, 288, 788), const Color(0x9964dcc7));
    canvas.drawPath(
      fold,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..color = const Color(0x60d0f9f1),
    );
    canvas.restore();
    final rim = Path()
      ..moveTo(-10, 883)
      ..cubicTo(156, 830, 334, 684, 392, 453);
    canvas.drawPath(
      rim,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..shader = const LinearGradient(
          colors: [
            Color(0xff1744a8),
            Color(0xff1f8cef),
            Color(0xaaedffff),
            Color(0x00ffffff),
          ],
        ).createShader(const Rect.fromLTRB(50, 450, 401, 881)),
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
  const TileArt(
    this.app, {
    super.key,
    required this.size,
    this.inStore = false,
  });
  final bool inStore;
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
          boxShadow: inStore
              ? null
              : const [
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
              if (inStore)
                DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: RoundedSuperellipseBorder(
                      borderRadius: radius,
                      side: const BorderSide(
                        width: .6,
                        color: Color(0x26000000),
                      ),
                    ),
                  ),
                )
              else if (app.vector)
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
                    style: systemText(
                      12.5,
                      weight: FontWeight.w500,
                      color: const Color(0xffff2424),
                    ).copyWith(height: 1.16),
                  ),
                ),
                Positioned(
                  top: 17.8,
                  child: Text(
                    '${time.day}',
                    textScaler: TextScaler.noScaling,
                    style: systemText(
                      38,
                      color: const Color(0xff1c1c1e),
                    ).copyWith(height: 1.05, letterSpacing: -1.1),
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
