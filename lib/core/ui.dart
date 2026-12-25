import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'localization.dart';

const blue = Color(0xff3895ff);
const linkBlue = Color(0xff3895ff);
const ink = Color(0xff242323);
const muted = Color(0xff606060);
const navy = Color(0xff002970);
const panel = Color(0xfff7f7f7);
const line = Color(0xffbababc);

// UIKit selects the system typeface and Japanese glyphs on the actual iPhone.
bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;
String get uiFamily => _ios ? 'CupertinoSystemText' : 'Noto Sans JP';

// Allow the same optical margin on notch displays without shrinking larger
// insets (Dynamic Island, phone calls) or reserving space on compact phones.
double headerGap(BuildContext context) {
  final top = MediaQuery.paddingOf(context).top;
  return top >= 40 ? (53 - top).clamp(0.0, 8.0) : 0;
}

Duration motion(BuildContext context, int ms) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: ms);

TextStyle jp(double size, {Color color = ink, int weight = 400}) => TextStyle(
  fontFamily: _ios && size >= 20 ? 'CupertinoSystemDisplay' : uiFamily,
  fontFamilyFallback: _ios ? const ['Hiragino Sans'] : null,
  color: color,
  fontSize: size,
  height: 1.38,
  fontWeight: _ios
      ? weight >= 700
            ? FontWeight.w800
            : weight >= 560
            ? FontWeight.w700
            : FontWeight.values[(weight / 100).round().clamp(1, 9) - 1]
      : null,
  fontVariations: _ios ? null : [FontVariation('wght', weight.toDouble())],
);

void outside(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(context.tr('outside')),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

class ActionButton extends StatelessWidget {
  const ActionButton(
    this.title,
    this.action, {
    this.outline = false,
    super.key,
  });
  final String title;
  final VoidCallback? action;
  final bool outline;
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: action,
    style: FilledButton.styleFrom(
      textStyle: jp(14, weight: 700),
      foregroundColor: outline ? linkBlue : Colors.white,
      backgroundColor: outline ? Colors.white : blue,
      disabledBackgroundColor: const Color(0xffeaeaea),
      disabledForegroundColor: const Color(0xff9b9b9b),
      minimumSize: const Size(68, 46),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: outline && action != null
            ? const BorderSide(color: blue)
            : BorderSide.none,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
    child: Text(title),
  );
}

class Dots extends StatefulWidget {
  const Dots({super.key});
  @override
  State<Dots> createState() => _DotsState();
}

class _DotsState extends State<Dots> with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.stop();
    } else if (!controller.isAnimating) {
      controller.repeat();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (_, _) => Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        // Move one centre every 300ms. The peak is 16pt, the adjacent
        // dot is 8pt and the remaining dots rest at 6pt.
        final distance = ((controller.value * 5 - i + 2.5) % 5 - 2.5).abs();
        final t = (1 - .8 * distance).clamp(0.0, 1.0);
        return SizedBox.square(
          dimension: 31,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color.lerp(const Color(0xff052451), blue, t * t * t * t),
              ),
              child: SizedBox.square(
                key: ValueKey('loading-dot-$i'),
                dimension: 6 + 10 * t,
              ),
            ),
          ),
        );
      }),
    ),
  );
}

class Money extends StatelessWidget {
  const Money(
    this.amount, {
    this.color = ink,
    this.size = 28,
    this.numberFont,
    this.numberShadows,
    this.separatorSize = 6,
    super.key,
  });
  final String? numberFont;
  final List<Shadow>? numberShadows;
  final double separatorSize;
  final String amount;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text.rich(
      TextSpan(
        style: jp(size, color: color, weight: 750).copyWith(
          fontFamily: numberFont,
          height: 1.15,
          letterSpacing: numberFont == null ? -.28 : 0,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        children: [
          TextSpan(
            text: amount,
            style: numberShadows == null
                ? null
                : TextStyle(shadows: numberShadows),
          ),
          TextSpan(text: ' ', style: jp(separatorSize)),
          TextSpan(
            text: '円',
            style: jp(
              size >= 25 ? size * .5 : size * .55,
              color: color,
              weight: 700,
            ),
          ),
        ],
      ),
    ),
  );
}
