import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/scenario.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../core/art.dart';
import '../overview/overview.dart';

Widget practiceScreen(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ja'
    ? const PracticePage()
    : Localizations.override(
        context: context,
        locale: const Locale('ja', 'JP'),
        child: const PracticePage(),
      );

class PracticePage extends StatefulWidget {
  const PracticePage({super.key});
  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  Timer? timer;
  bool launching = true;
  bool busy = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    timer ??= Timer(
      motion(context, 1500),
      () => setState(() => launching = false),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void enter() {
    if (busy) return;
    setState(() => busy = true);
    timer = Timer(motion(context, 570), () {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isCurrent) {
        setState(() => busy = false);
        return;
      }
      final dashboard = PageRouteBuilder<void>(
        transitionDuration: motion(context, 1210),
        reverseTransitionDuration: motion(context, 240),
        pageBuilder: (_, _, _) => const Overview(),
        transitionsBuilder: (_, animation, _, child) {
          if (animation.isCompleted) return child;
          // The practice view gives way to the dashboard before the
          // indicator ends. Ignore taps until the veil clears.
          return AbsorbPointer(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (animation.value < .89)
                  const ExcludeSemantics(child: Overview(loading: true))
                else
                  child,
                FadeTransition(
                  opacity: ReverseAnimation(
                    animation.drive(
                      CurveTween(
                        curve: const Interval(.89, 1, curve: Curves.easeOut),
                      ),
                    ),
                  ),
                  child: const ColoredBox(
                    key: Key('overview-wait'),
                    color: Color(0xc0ffffff),
                    child: Padding(
                      padding: EdgeInsets.only(top: 18),
                      child: Center(child: Dots()),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
      if (route.isFirst) {
        // Keep the native shortcut listener alive through login and logout.
        Navigator.push(context, dashboard).then((_) {
          if (mounted) setState(() => busy = false);
        });
      } else {
        Navigator.pushReplacement(context, dashboard);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (launching) {
      return Scaffold(
        body: TweenAnimationBuilder<double>(
          duration: motion(context, 930),
          tween: Tween(begin: 0, end: 1),
          builder: (context, t, _) {
            final fade = const Interval(
              .7,
              1,
              curve: Curves.easeInOut,
            ).transform(t);
            return Stack(
              alignment: Alignment.center,
              children: [
                if (fade < 1)
                  Center(
                    child: Opacity(
                      opacity: 1 - fade,
                      child: const Art(
                        'training',
                        130,
                        key: Key('splash-logo'),
                      ),
                    ),
                  ),
                if (fade > 0)
                  Opacity(
                    opacity: fade,
                    child: const Padding(
                      padding: EdgeInsets.only(top: 18),
                      child: Center(child: Dots()),
                    ),
                  ),
              ],
            );
          },
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                SizedBox(height: headerGap(context) + 12),
                Text('ログイン', style: jp(14.5, weight: 600)),
                const SizedBox(height: 35),
                Text(
                  context.tr('practice'),
                  textAlign: TextAlign.center,
                  style: jp(13, weight: 500),
                ),
                const SizedBox(height: 29),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final size = math.min(
                        c.maxWidth - 70,
                        math.min(356.0, c.maxHeight),
                      );
                      return Align(
                        alignment: const Alignment(0, -.9),
                        child: SizedBox.square(
                          dimension: size,
                          child: _TrainingGrid(onComplete: enter),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                  child: Text(
                    context.tr('practiceNotice'),
                    textAlign: TextAlign.center,
                    style: jp(11, color: muted),
                  ),
                ),
                Container(
                  constraints: const BoxConstraints(minHeight: 68),
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x18000000),
                        offset: Offset(0, -6),
                        blurRadius: 22,
                      ),
                    ],
                  ),
                  child: TextButton(
                    key: const Key('skip-practice'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.only(top: 24),
                    ),
                    onPressed: enter,
                    child: Text(
                      context.tr('patternReset'),
                      style: jp(13, weight: 600, color: blue),
                    ),
                  ),
                ),
              ],
            ),
            if (busy)
              const Positioned.fill(
                child: ColoredBox(
                  color: Colors.white70,
                  child: Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Center(child: Dots()),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// This exercise never compares the gesture with a stored secret. Clear the
// drawing on lift or cancellation, including before changing screens.
class _TrainingGrid extends StatefulWidget {
  const _TrainingGrid({required this.onComplete});
  final VoidCallback onComplete;
  @override
  State<_TrainingGrid> createState() => _TrainingGridState();
}

class _TrainingGridState extends State<_TrainingGrid> {
  final visited = <Offset>[];
  Offset? end;
  void track(Offset point, double width) {
    setState(() {
      end = point;
      for (final center in _centers(width)) {
        if ((center - point).distance < width * .092 &&
            !visited.contains(center)) {
          visited.add(center);
        }
      }
    });
  }

  void finish(bool cancelled) {
    final pass = visited.length >= 4 && !cancelled;
    setState(() {
      visited.clear();
      end = null;
    });
    if (pass) widget.onComplete();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => GestureDetector(
      key: const Key('practice-grid'),
      behavior: HitTestBehavior.opaque,
      onPanDown: (e) => track(e.localPosition, c.maxWidth),
      onPanUpdate: (e) => track(e.localPosition, c.maxWidth),
      onPanEnd: (_) => finish(false),
      onPanCancel: () => finish(true),
      child: CustomPaint(
        painter: context.watch<HideTraceCubit>().state
            ? _GridPaint(const [], null)
            : _GridPaint(List.of(visited), end),
        size: Size.square(c.maxWidth),
      ),
    ),
  );
}

Iterable<Offset> _centers(double width) => List.generate(
  9,
  (i) => Offset((i % 3 + .5) * width / 3, (i ~/ 3 + .5) * width / 3),
);

class _GridPaint extends CustomPainter {
  _GridPaint(this.visited, this.end);
  final List<Offset> visited;
  final Offset? end;
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = blue
      ..strokeWidth = 2;
    final pathPoints = [...visited, ?end];
    for (int i = 1; i < pathPoints.length; i++) {
      canvas.drawLine(pathPoints[i - 1], pathPoints[i], pen);
    }
    for (final center in _centers(size.width)) {
      final active = visited.contains(center);
      if (active) {
        canvas.drawCircle(
          center,
          size.width * .105,
          Paint()
            ..color = blue.withValues(alpha: .45)
            ..style = PaintingStyle.stroke,
        );
      }
      canvas.drawCircle(
        center,
        8,
        Paint()..color = active ? blue : const Color(0xff909090),
      );
    }
  }

  @override
  bool shouldRepaint(_GridPaint old) =>
      old.end != end || old.visited.length != visited.length;
}
