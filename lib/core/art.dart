import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vector_graphics/vector_graphics.dart' show AssetBytesLoader;

/// Local vector artwork. The parent supplies the accessible button label.
class Art extends StatelessWidget {
  const Art(this.name, this.size, {this.tint, super.key}) : height = size;
  const Art.wordmark(String id, {super.key})
    : name = 'wordmark_$id',
      size = 80,
      height = 44,
      tint = null;
  final String name;
  final double size;
  final double height;
  final Color? tint;

  @override
  Widget build(BuildContext context) => SvgPicture(
    // Built in a single pass by tool/compile_icons.dart. No XML parsing on mobile.
    AssetBytesLoader('assets/compiled_icons/$name.vec'),
    width: size,
    height: height,
    excludeFromSemantics: true,
    colorFilter: tint == null ? null : ColorFilter.mode(tint!, BlendMode.srcIn),
  );
}

/// A short press response that also cancels when a scroll wins the gesture.
class PressScale extends StatefulWidget {
  const PressScale({
    required this.child,
    required this.onTap,
    this.onLongPress,
    super.key,
  });
  final Widget child;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool down = false;
  void hold(bool value) {
    if (mounted && value != down) setState(() => down = value);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapDown: (_) => hold(true),
    onTapCancel: () => hold(false),
    onTapUp: (_) => hold(false),
    onTap: widget.onTap,
    onLongPress: widget.onLongPress,
    child: AnimatedScale(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Duration(milliseconds: down ? 72 : 160),
      curve: Curves.easeOutCubic,
      scale: down ? .935 : 1,
      child: widget.child,
    ),
  );
}
