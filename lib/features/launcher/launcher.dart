import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../core/art.dart';
import '../../data/scenario.dart';
import '../editor/editor.dart';
import '../practice/practice.dart';
import 'artwork.dart';
import 'search.dart';

class Launcher extends StatefulWidget {
  const Launcher({super.key, this.needsRecovery = false});
  final bool needsRecovery;
  @override
  State<Launcher> createState() => _LauncherState();
}

class _LauncherState extends State<Launcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController reveal;
  final query = TextEditingController();
  final field = FocusNode();
  bool searching = false;
  bool opening = false;
  double drag = 0;
  final resultOrigin = GlobalKey();
  final homeOrigin = GlobalKey();
  @override
  void initState() {
    super.initState();
    reveal = AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status == AnimationStatus.dismissed && !searching) query.clear();
      });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final app in suggestedApps.take(4)) {
        precacheImage(AssetImage(app.path), context);
      }
    });
    if (widget.needsRecovery) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('設定を読み込めませんでした'),
            content: const Text('一時的にサンプルを表示しています。設定を保存するまで端末内のデータは保持されます。'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('閉じる'),
              ),
            ],
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    reveal.dispose();
    field.dispose();
    query.dispose();
    super.dispose();
  }

  void search(bool show) {
    if (opening && show) return;
    if (show != searching) {
      setState(() => searching = show);
      if (show) {
        field.requestFocus();
      } else {
        field.unfocus();
      }
    }
    final target = show ? 1.0 : 0.0;
    if (reveal.value == target && !reveal.isAnimating) {
      if (!show && query.text.isNotEmpty) query.clear();
      return;
    }
    final duration = motion(context, show ? 280 : 205);
    if (duration == Duration.zero) {
      reveal.value = target;
    } else if (show) {
      reveal.animateTo(1, duration: duration, curve: Curves.easeOutCubic);
    } else {
      reveal.animateBack(0, duration: duration, curve: Curves.easeOutCubic);
    }
  }

  void dragSearch(DragUpdateDetails details) {
    drag += details.primaryDelta ?? 0;
    if (opening || MediaQuery.disableAnimationsOf(context)) return;
    // Preview a downward pull without focusing the IME until it commits.
    final pull = searching
        ? 1 + math.min(drag, 0.0) / 135
        : math.max(drag, 0.0) / 135;
    reveal.value = pull.clamp(0.0, 1.0);
  }

  void endSearchDrag(DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;
    if (speed.abs() > 200) {
      search(speed > 0);
    } else {
      search(searching ? drag > -42 : drag > 42);
    }
  }

  Future<void> openApp(BuildContext source) async {
    if (opening) return;
    opening = true;
    // Keep transient Home notifications out of the next practice screen.
    ScaffoldMessenger.of(context).clearSnackBars();
    final origin = searching ? resultOrigin : homeOrigin;
    final box =
        (origin.currentContext ?? source).findRenderObject() as RenderBox;
    final start = box.localToGlobal(Offset.zero) & box.size;
    final screen = MediaQuery.sizeOf(context);
    search(false);
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: motion(context, 275),
        reverseTransitionDuration: motion(context, 225),
        pageBuilder: (_, _, _) => const PracticePage(),
        transitionsBuilder: (_, animation, _, child) {
          if (animation.isCompleted) return child;
          final t = const Cubic(.22, .72, .16, 1).transform(animation.value);
          final frame = Rect.lerp(start, Offset.zero & screen, t)!;
          // Expand the visible window from the tapped square, without stretching
          // the content to the phone aspect ratio.
          return Stack(
            children: [
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: .16 * t),
                ),
              ),
              Positioned.fromRect(
                rect: frame,
                child: ClipRSuperellipse(
                  key: const Key('launch-window'),
                  borderRadius: BorderRadius.circular(
                    lerpDouble(start.width * .24, 42, t)! * (1 - t * t * t * t),
                  ),
                  child: ColoredBox(
                    color: Colors.white,
                    child: OverflowBox(
                      minWidth: screen.width,
                      maxWidth: screen.width,
                      minHeight: screen.height,
                      maxHeight: screen.height,
                      child: Transform.scale(
                        scale: lerpDouble(.48, 1, t),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
    opening = false;
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<ScenarioCubit>().state;
    final screen = MediaQuery.sizeOf(context);
    final compact =
        screen.height < 750 && MediaQuery.viewPaddingOf(context).bottom == 0;
    final dock = (screen.width * (compact ? .2453 : .25)).clamp(74.0, 107.0);
    final tallInset =
        MediaQuery.viewPaddingOf(context).top >= 54 && screen.height >= 780;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: PopScope(
        canPop: !searching,
        onPopInvokedWithResult: (pop, _) {
          if (!pop) search(false);
        },
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragStart: (_) => drag = 0,
            onVerticalDragUpdate: dragSearch,
            onVerticalDragEnd: endSearchDrag,
            onVerticalDragCancel: () => search(searching),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const RepaintBoundary(child: CustomPaint(painter: Wallpaper())),
                ExcludeSemantics(
                  excluding: searching,
                  child: TickerMode(
                    enabled: !searching,
                    child: SafeArea(
                      bottom: false,
                      minimum: EdgeInsets.only(
                        // The glass reaches into the home-indicator inset, but each
                        // icon keeps a 44-point tap target above it.
                        bottom: math.max(
                          compact
                              ? 0
                              : tallInset
                              ? 18.0
                              : 9.0,
                          MediaQuery.viewPaddingOf(context).bottom +
                              22 -
                              dock / 2,
                        ),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 490),
                          child: LayoutBuilder(
                            builder: (_, c) =>
                                _grid(c, data, dock, tallInset, compact),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: reveal,
                  builder: (context, _) {
                    if (reveal.value == 0 && !searching) {
                      return const SizedBox.shrink();
                    }
                    return IgnorePointer(
                      ignoring: !searching,
                      child: SearchOverlay(
                        progress: reveal.value,
                        focus: field,
                        query: query,
                        data: data,
                        resultKey: resultOrigin,
                        open: openApp,
                        close: () => search(false),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _grid(
    BoxConstraints c,
    Scenario data,
    double dock,
    bool tallInset,
    bool compact,
  ) {
    final apps = compact ? compactApps : homeApps;
    final scaler = MediaQuery.textScalerOf(context);
    final labelSize = (c.maxWidth * .0315).clamp(10.0, 13.0);
    final strip = compact
        ? 30.5
        : math.max(tallInset ? 64.0 : 49.0, 26 + scaler.scale(12) * 1.38);
    final space = c.maxHeight - dock - strip;
    // Fit six rows between the real status bar and search.
    // In the tall-inset photo the first icon begins at 10.3% of the screen.
    // Preserve the compact video spacing when there isn't that much room.
    final topGap = compact
        ? 8.5
        : tallInset
        ? (MediaQuery.sizeOf(context).height * .103 -
                  MediaQuery.paddingOf(context).top -
                  1)
              .clamp(6.0, 38.0)
        : (space - c.maxWidth * 1.42).clamp(6.0, 20.0);
    final row = math.min(
      (space - topGap) / 6,
      c.maxWidth * (tallInset ? .25 : .254),
    );
    final gap = math.max(0.0, space - topGap - 6 * row);
    final size = math.min(
      (c.maxWidth *
              (compact
                  ? .16
                  : tallInset
                  ? .159
                  : .17))
          .clamp(42.0, 70.0),
      math.max(30.0, row - 8 - scaler.scale(labelSize) * 1.38),
    );
    final grid = Column(
      children: [
        SizedBox(height: topGap),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: c.maxWidth * (compact ? .04 : .035),
            ),
            child: Column(
              children: [
                for (int i = 0; i < 6; i++)
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int j = 0; j < 4; j++)
                          Expanded(
                            child: i * 4 + j < apps.length
                                ? _icon(
                                    data,
                                    apps[i * 4 + j],
                                    size,
                                    labelSize,
                                    cloud:
                                        compact &&
                                        (i < 4 &&
                                                apps[i * 4 + j] !=
                                                    LauncherApp.utilities ||
                                            i == 4 && j == 0),
                                  )
                                : const SizedBox.shrink(),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: gap),
        if (compact) SizedBox(height: strip) else _searchButton(strip),
        _dock(dock, size, tallInset, compact),
      ],
    );
    if (!compact) return grid;

    // The indicator can overlap empty space at the sides of the last row.
    // Keep the entire 44pt touch target even on a 320pt-wide screen.
    return Stack(
      fit: StackFit.expand,
      children: [
        grid,
        Positioned(
          bottom: dock + (strip - 44) / 2,
          left: (c.maxWidth - 64) / 2,
          child: Semantics(
            label: context.tr('search'),
            button: true,
            child: GestureDetector(
              key: const Key('open-search'),
              behavior: HitTestBehavior.opaque,
              onTap: () => search(true),
              child: const SizedBox(
                width: 64,
                height: 44,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      CupertinoIcons.circle_fill,
                      size: 8,
                      color: Colors.white54,
                    ),
                    SizedBox(width: 10),
                    Icon(
                      CupertinoIcons.circle_fill,
                      size: 8,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _searchButton(double strip) => SizedBox(
    height: strip,
    child: Center(
      child: GestureDetector(
        key: const Key('open-search'),
        behavior: HitTestBehavior.opaque,
        onTap: () => search(true),
        child: Semantics(
          button: true,
          child: Align(
            widthFactor: 1,
            alignment: const Alignment(0, -.2),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .17),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: Colors.white38, width: .65),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    CupertinoIcons.search,
                    color: Colors.white,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    context.tr('search'),
                    style: jp(12, color: Colors.white, weight: 600),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget _dock(double dock, double size, bool tallInset, bool compact) =>
      Padding(
        padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 11),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(compact ? 0 : dock * .405),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 19, sigmaY: 19),
            child: Container(
              key: const Key('home-dock'),
              height: dock,
              padding: EdgeInsets.symmetric(
                horizontal: compact
                    ? dock * .163
                    : tallInset
                    ? dock * .10
                    : 0,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0x486ab7cd),
                    Color(0x352976bd),
                    Color(0x4bb1f2ff),
                  ],
                ),
                border: compact
                    ? null
                    : Border.all(width: 1.1, color: Colors.white30),
                borderRadius: BorderRadius.circular(compact ? 0 : dock * .405),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final app in dockApps)
                    Semantics(
                      button: true,
                      label: app.label,
                      child: GestureDetector(
                        onTap: () => outside(context),
                        child: TileArt(app, size: size),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
  Widget _icon(
    Scenario data,
    LauncherApp app,
    double size,
    double labelSize, {
    required bool cloud,
  }) {
    final primary = app == LauncherApp.exercise;
    final name = primary ? data.launcher['displayName'] as String : app.label;
    return Builder(
      builder: (ctx) => PressScale(
        key: primary ? const Key('launch-icon') : null,
        onTap: () => primary ? openApp(ctx) : outside(ctx),
        onLongPress: primary ? () => EditorPage.open(ctx) : null,
        child: Semantics(
          button: true,
          label: name,
          excludeSemantics: true,
          child: Column(
            children: [
              const SizedBox(height: 1),
              TileArt(app, key: primary ? homeOrigin : null, size: size),
              const SizedBox(height: 4),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (cloud) ...[
                        Icon(
                          CupertinoIcons.cloud_download,
                          color: Colors.white,
                          size: labelSize * 1.28,
                          shadows: const [
                            Shadow(blurRadius: 4, color: Color(0x62001f3e)),
                          ],
                        ),
                        const SizedBox(width: 2),
                      ],
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: jp(labelSize, color: Colors.white, weight: 500)
                              .copyWith(
                                shadows: const [
                                  Shadow(
                                    blurRadius: 3.4,
                                    offset: Offset(0, 1.35),
                                    color: Color(0x80001f3e),
                                  ),
                                  Shadow(
                                    blurRadius: 7,
                                    color: Color(0x58053251),
                                  ),
                                ],
                              ),
                        ),
                      ),
                    ],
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
