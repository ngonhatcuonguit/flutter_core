import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Cupertino uses the system's text and display faces on Apple platforms.
/// On other platforms a null family asks the engine for its system default.
/// Never inherit the exercise's font or override the OS glyph fallback chain.
TextStyle systemText(
  double size, {
  Color color = CupertinoColors.black,
  FontWeight weight = FontWeight.w400,
}) {
  final apple =
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;
  return TextStyle(
    inherit: false,
    fontFamily: apple
        ? (size >= 20 ? 'CupertinoSystemDisplay' : 'CupertinoSystemText')
        : null,
    fontSize: size,
    fontWeight: weight,
    color: color,
    // Use the line boxes of the corresponding iOS text styles. In particular,
    // letter spacing for a caption is different from a 17 pt body label.
    height: switch (size) {
      34 => 41 / 34,
      28 => 34 / 28,
      22 => 28 / 22,
      20 => 25 / 20,
      17 => 22 / 17,
      16 => 21 / 16,
      15 => 20 / 15,
      13 => 18 / 13,
      12 => 16 / 12,
      11 => 13 / 11,
      _ => size >= 20 ? 1.2 : 1.29,
    },
    letterSpacing: switch (size) {
      >= 28 => .38,
      >= 20 => .35,
      >= 17 => -.41,
      >= 16 => -.32,
      >= 15 => -.23,
      >= 14 => -.15,
      >= 13 => -.08,
      >= 12 => 0,
      _ => .06,
    },
    decoration: TextDecoration.none,
  );
}

/// Skip the render object's layout animation completely when Reduce Motion
/// is enabled. A zero-duration AnimatedSize can invalidate its own layout.
Widget resizeTransition(
  BuildContext context, {
  required int milliseconds,
  required Widget child,
  Alignment alignment = Alignment.center,
}) {
  if (MediaQuery.disableAnimationsOf(context)) return child;
  return AnimatedSize(
    duration: Duration(milliseconds: milliseconds),
    alignment: alignment,
    curve: Curves.easeOutCubic,
    child: child,
  );
}

/// Draw the installed version of each SF Symbol on iPhone. Cupertino glyphs
/// cover other platforms and older iOS versions without the requested symbol.
enum SystemSymbol {
  edit('iphone.home.screen', CupertinoIcons.square_grid_2x2),
  share('square.and.arrow.up', CupertinoIcons.square_arrow_up),
  remove('minus.circle', CupertinoIcons.minus_circle),
  add('plus.app', CupertinoIcons.plus_app),
  settings('gearshape', CupertinoIcons.gear_alt),
  search('magnifyingglass', CupertinoIcons.search),
  games('rocket.fill', CupertinoIcons.rocket_fill),
  apps('square.stack.3d.up.fill', CupertinoIcons.square_stack_3d_up_fill);

  const SystemSymbol(this.symbol, this.fallback);
  final String symbol;
  final IconData fallback;

  static const _channel = MethodChannel('training/symbols');
  static final _images = _load();

  static Future<Map<String, Uint8List>> _load() async {
    try {
      return await _channel.invokeMapMethod<String, Uint8List>('render', [
            for (final item in values) item.symbol,
          ]) ??
          {};
    } on MissingPluginException {
      return {};
    } on PlatformException {
      return {};
    }
  }

  Widget icon({required double size, required Color color}) {
    final glyph = this == edit
        ? CustomPaint(size: Size.square(size), painter: _HomeGridIcon(color))
        : Icon(fallback, size: size, color: color);
    if (defaultTargetPlatform != TargetPlatform.iOS) return glyph;
    return FutureBuilder<Map<String, Uint8List>>(
      future: _images,
      builder: (_, snapshot) {
        final image = snapshot.data?[symbol];
        if (image == null) return glyph;
        return Image.memory(
          image,
          width: size,
          height: size,
          color: color,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        );
      },
    );
  }
}

class _HomeGridIcon extends CustomPainter {
  const _HomeGridIcon(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 21);
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(5.2, 1.6, 10.6, 17.8),
        const Radius.circular(2.2),
      ),
      pen,
    );
    pen.style = PaintingStyle.fill;
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 3; col++) {
        canvas.drawCircle(Offset(8 + 2.5 * col, 5 + 2.5 * row), .8, pen);
      }
    }
    canvas.drawCircle(const Offset(10.5, 16.6), .85, pen);
  }

  @override
  bool shouldRepaint(_HomeGridIcon oldDelegate) => color != oldDelegate.color;
}
