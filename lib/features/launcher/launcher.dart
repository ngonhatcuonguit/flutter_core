import 'dart:async';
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
import 'appearance.dart';
import 'artwork.dart';
import 'search.dart';
import 'actions.dart';
import 'layout.dart';
import 'library.dart';
import 'store.dart';

class Launcher extends StatefulWidget {
  const Launcher({super.key, this.needsRecovery = false});
  final bool needsRecovery;
  @override
  State<Launcher> createState() => _LauncherState();
}

class _LauncherState extends State<Launcher> with TickerProviderStateMixin {
  late final AnimationController reveal;
  final query = TextEditingController();
  final field = FocusNode();
  bool searching = false;
  bool opening = false;
  double drag = 0;
  final pages = PageController(initialPage: 1);
  final dragLayout = ValueNotifier<HomeLayout?>(null);
  late final AnimationController wiggle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 145),
  );
  int page = 1;
  bool editing = false;
  bool saving = false;
  bool scrolling = false;
  Timer? dotsTimer;
  Timer? edgeTimer;
  late Scenario data;
  late HomeLayout layout;
  Scenario? recoverySample;
  bool get onHome => page == 1 || page == 2;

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
      recoverySample = context.read<ScenarioCubit>().state;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showCupertinoDialog<void>(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            title: const Text('設定を読み込めませんでした'),
            content: const Text('一時的にサンプルを表示しています。設定を保存するまで端末内のデータは保持されます。'),
            actions: [
              CupertinoDialogAction(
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
    dragLayout.dispose();
    pages.dispose();
    wiggle.dispose();
    dotsTimer?.cancel();
    edgeTimer?.cancel();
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

  Future<void> openApp(Rect start, LauncherApp app, {int storeTab = 0}) async {
    if (app != LauncherApp.exercise && app != LauncherApp.store) {
      launcherMessage(context);
      return;
    }
    if (opening) return;
    opening = true;
    ScaffoldMessenger.of(context).clearSnackBars();
    FocusManager.instance.primaryFocus?.unfocus();
    search(false);
    try {
      await Navigator.of(context).push(
        PageRouteBuilder<void>(
          transitionDuration: motion(context, 440),
          reverseTransitionDuration: motion(context, 340),
          pageBuilder: (ctx, _, _) => app == LauncherApp.store
              ? StorePage(initialTab: storeTab)
              : practiceScreen(ctx),
          transitionsBuilder: (ctx, animation, _, child) {
            final screen = MediaQuery.sizeOf(ctx);
            final t =
                (animation.status == AnimationStatus.reverse
                        ? const Cubic(.55, 0, .82, .45)
                        : const Cubic(.24, .71, .16, 1))
                    .transform(animation.value);
            final frame = Rect.lerp(start, Offset.zero & screen, t)!;
            final reveal = const Interval(
              .06,
              .44,
              curve: Curves.easeOut,
            ).transform(t);
            final corner =
                lerpDouble(start.width * .24, 48, t)! *
                (1 - const Interval(.76, 1).transform(t));
            // Keep the same child mounted through opening and closing. The
            // content scales uniformly while the clipping window changes shape.
            return Stack(
              children: [
                Positioned.fill(
                  child: BackdropFilter(
                    enabled: t > 0 && t < 1,
                    filter: ImageFilter.blur(sigmaX: 8 * t, sigmaY: 8 * t),
                    child: ColoredBox(
                      color: Colors.black.withValues(alpha: .12 * t),
                    ),
                  ),
                ),
                Positioned.fromRect(
                  rect: frame,
                  child: ClipRSuperellipse(
                    key: const Key('launch-window'),
                    borderRadius: BorderRadius.circular(corner),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        OverflowBox(
                          minWidth: screen.width,
                          maxWidth: screen.width,
                          minHeight: screen.height,
                          maxHeight: screen.height,
                          child: Transform.scale(
                            scale: frame.width / screen.width,
                            child: child,
                          ),
                        ),
                        if (reveal < 1)
                          IgnorePointer(
                            child: Opacity(
                              opacity: 1 - reveal,
                              child: FittedBox(
                                fit: BoxFit.cover,
                                child: TileArt(app, size: start.width),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
    } finally {
      opening = false;
    }
  }

  void edit(bool value) {
    if (searching) search(false);
    if (value && !onHome) pages.jumpToPage(page == 3 ? 2 : 1);
    setState(() => editing = value);
    if (value && !MediaQuery.disableAnimationsOf(context)) {
      wiggle.repeat(reverse: true);
    } else {
      edgeTimer?.cancel();
      wiggle.stop();
    }
  }

  Future<bool> persist(HomeLayout? next) async {
    if (next == null || identical(data, recoverySample)) {
      launcherMessage(context, next == null ? 'home.full' : 'home.failed');
      return false;
    }
    if (saving || identical(layout, next)) return false;
    saving = true;
    final draft = data.draft();
    draft['launcher']['layout'] = next.toJson();
    try {
      await context.read<ScenarioCubit>().save(draft);
      return true;
    } catch (_) {
      if (mounted) launcherMessage(context, 'home.failed');
      return false;
    } finally {
      saving = false;
    }
  }

  Future<void> remove(LauncherApp app) async {
    final delete = await confirmRemoval(
      context,
      app.title(context, data),
      layout.slots.contains(app),
    );
    if (mounted && delete != null) {
      await persist(layout.remove(app, delete: delete));
    }
  }

  Future<void> add(LauncherApp app) async {
    final next = layout.add(app, page == 3 ? 2 : page);
    if (!await persist(next) || !mounted || next == null) return;
    final target = next.slots.indexOf(app) ~/ HomeLayout.pageSize + 1;
    if (searching) search(false);
    if (page != target) go(target);
  }

  Future<void> actions(Rect origin, LauncherApp app) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final choice = await quickMenu(
      context,
      origin,
      app,
      layout.slots.contains(app),
    );
    if (!mounted) return;
    switch (choice) {
      case QuickAction.search:
        await openApp(origin, app, storeTab: 4);
      case QuickAction.games:
        await openApp(origin, app, storeTab: 1);
      case QuickAction.settings:
        if (searching) search(false);
        EditorPage.open(context);
      case QuickAction.edit:
        edit(true);
      case QuickAction.share:
        await shareDemo(context, app, data);
      case QuickAction.remove:
        await remove(app);
      case QuickAction.add:
        await add(app);
      case null:
        break;
    }
  }

  void go(int target) {
    if (MediaQuery.disableAnimationsOf(context)) {
      pages.jumpToPage(target);
    } else {
      pages.animateToPage(
        target,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void moveAtEdge(DragUpdateDetails details) {
    final x = details.globalPosition.dx;
    final width = MediaQuery.sizeOf(context).width;
    if (page == 1 && x > width - 26 || page == 2 && x < 26) {
      if (edgeTimer?.isActive != true) {
        edgeTimer = Timer(const Duration(milliseconds: 420), () {
          if (mounted && editing) go(3 - page);
        });
      }
    } else {
      edgeTimer?.cancel();
    }
  }

  bool pageMotion(ScrollNotification event) {
    if (event.depth != 0 || event.metrics.axis != Axis.horizontal) return false;
    if (event is ScrollStartNotification) {
      dotsTimer?.cancel();
      if (!scrolling) setState(() => scrolling = true);
    } else if (event is ScrollEndNotification) {
      dotsTimer?.cancel();
      dotsTimer = Timer(const Duration(milliseconds: 950), () {
        if (mounted) setState(() => scrolling = false);
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    data = context.watch<ScenarioCubit>().state;
    layout = HomeLayout.read(data);
    final screen = MediaQuery.sizeOf(context);
    final compact =
        screen.height < 750 && MediaQuery.viewPaddingOf(context).bottom == 0;
    final tallInset =
        MediaQuery.viewPaddingOf(context).top >= 54 && screen.height >= 780;
    final dock = (screen.width * (compact || tallInset ? .245 : .25)).clamp(
      74.0,
      107.0,
    );
    final pull = !editing && (onHome || searching);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: PopScope(
        canPop: !searching && !editing && page == 1,
        onPopInvokedWithResult: (pop, _) {
          if (pop) return;
          if (searching) {
            search(false);
          } else if (editing) {
            edit(false);
          } else if (page == 0 || page == 2) {
            go(1);
          }
        },
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragStart: pull ? (_) => drag = 0 : null,
            onVerticalDragUpdate: pull ? dragSearch : null,
            onVerticalDragEnd: pull ? endSearchDrag : null,
            onVerticalDragCancel: pull ? () => search(searching) : null,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const RepaintBoundary(child: CustomPaint(painter: Wallpaper())),
                AnimatedBuilder(
                  animation: pages,
                  builder: (_, _) {
                    final index = pages.hasClients ? pages.page ?? 1.0 : 1.0;
                    final t = (index - index.clamp(1.0, 2.0)).abs().clamp(
                      0.0,
                      1.0,
                    );
                    if (t == 0) return const SizedBox.shrink();
                    return IgnorePointer(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: t * 26,
                          sigmaY: t * 26,
                        ),
                        child: ColoredBox(
                          color: const Color(
                            0xff152945,
                          ).withValues(alpha: .48 * t),
                        ),
                      ),
                    );
                  },
                ),
                ExcludeSemantics(
                  excluding: searching,
                  child: TickerMode(
                    enabled: !searching,
                    child: SafeArea(
                      bottom: false,
                      minimum: EdgeInsets.only(
                        bottom: math.max(
                          compact
                              ? 0
                              : tallInset
                              ? 15.0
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
                                _grid(c, dock, tallInset, compact),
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
                        open: openApp,
                        actions: actions,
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

  Widget _grid(BoxConstraints c, double dock, bool tallInset, bool compact) {
    final scaler = MediaQuery.textScalerOf(context);
    // SpringBoard keeps the same caption size across regular display widths.
    final labelSize = c.maxWidth < 350 ? 11.0 : 12.0;
    final strip = compact
        ? 30.5
        : math.max(tallInset ? 74.0 : 49.0, 26 + scaler.scale(12) * 1.38);
    final space = c.maxHeight - dock - strip;
    final topGap = editing
        ? 49.0
        : compact
        ? 8.5
        : tallInset
        ? (c.maxWidth * .057).clamp(18.0, 26.0)
        : (space - c.maxWidth * 1.42).clamp(6.0, 20.0);
    final row = math.min(
      (space - topGap) / 6,
      c.maxWidth * (tallInset ? .2475 : .254),
    );
    final size = math.min(
      (c.maxWidth *
              (compact
                  ? .16
                  : tallInset
                  ? .158
                  : .17))
          .clamp(42.0, 70.0),
      math.max(30.0, row - 8 - scaler.scale(labelSize) * 1.38),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: pageMotion,
          child: PageView.builder(
            controller: pages,
            physics: const BouncingScrollPhysics(),
            itemCount: 4,
            onPageChanged: (value) {
              FocusManager.instance.primaryFocus?.unfocus();
              setState(() => page = value);
              if (editing && !onHome) edit(false);
            },
            itemBuilder: (ctx, index) {
              if (index == 0) return const TodayView();
              if (index == 3) {
                return AppLibrary(
                  back: () {
                    if (page == 3) go(2);
                  },
                  data: data,
                  layout: layout,
                  open: openApp,
                  actions: actions,
                );
              }
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onLongPress: () => edit(true),
                onTap: editing ? () => edit(false) : null,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal:
                        c.maxWidth * (compact || tallInset ? .042 : .035),
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: topGap),
                      for (var i = 0; i < 6; i++)
                        SizedBox(
                          height: row,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var j = 0; j < 4; j++)
                                Expanded(
                                  child: _slot(
                                    (index - 1) * HomeLayout.pageSize +
                                        i * 4 +
                                        j,
                                    size,
                                    labelSize,
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (editing)
          Positioned(
            top: 0,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _editButton(
                  'add-app',
                  const Icon(
                    CupertinoIcons.plus,
                    color: Colors.white,
                    size: 21,
                  ),
                  () async {
                    final app = await addPicker(context, layout, data);
                    if (mounted && app != null) await add(app);
                  },
                ),
                _editButton(
                  'finish-edit',
                  Text(
                    context.tr('home.done'),
                    style: systemText(
                      15,
                      color: Colors.white,
                      weight: FontWeight.w600,
                    ),
                  ),
                  () => edit(false),
                ),
              ],
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: AnimatedBuilder(
            animation: pages,
            builder: (_, child) {
              final index = pages.hasClients ? pages.page ?? 1.0 : 1.0;
              return Transform.translate(
                offset: Offset((index.clamp(1.0, 2.0) - index) * c.maxWidth, 0),
                child: child,
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _searchButton(math.max(strip, 44), compact),
                _dock(dock, size, tallInset, compact),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _editButton(String key, Widget child, VoidCallback tap) =>
      GestureDetector(
        key: Key(key),
        behavior: HitTestBehavior.opaque,
        onTap: tap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black38,
              borderRadius: BorderRadius.circular(30),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: child,
          ),
        ),
      );

  Widget _searchButton(double strip, bool compact) => SizedBox(
    height: strip,
    child: Center(
      child: GestureDetector(
        key: const Key('open-search'),
        behavior: HitTestBehavior.opaque,
        onTap: editing ? () => go(3 - page) : () => search(true),
        onHorizontalDragEnd: (d) => go(
          (page + ((d.primaryVelocity ?? 0) > 0 ? -1 : 1)).clamp(
            editing ? 1 : 0,
            editing ? 2 : 3,
          ),
        ),
        child: Semantics(
          button: true,
          label: context.tr('search'),
          child: Align(
            widthFactor: 1,
            alignment: const Alignment(0, -.2),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .15),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: Colors.white38, width: .8),
                    boxShadow: const [
                      BoxShadow(color: Color(0x25002341), blurRadius: 8),
                    ],
                  ),
                  child: resizeTransition(
                    context,
                    milliseconds: 180,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (scrolling || editing || compact) ...[
                          for (var i = 1; i <= 2; i++)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 5,
                              ),
                              child: Icon(
                                CupertinoIcons.circle_fill,
                                size: 7,
                                color: page == i
                                    ? Colors.white
                                    : Colors.white54,
                              ),
                            ),
                        ] else ...[
                          const Icon(
                            CupertinoIcons.search,
                            color: Colors.white,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            context.tr('search'),
                            style: systemText(
                              12,
                              color: Colors.white,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _dock(double dock, double size, bool tallInset, bool compact) =>
      Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact
              ? 0
              : tallInset
              ? 14.5
              : 11,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(compact ? 0 : dock * .405),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              key: const Key('home-dock'),
              height: dock,
              padding: EdgeInsets.symmetric(
                horizontal: compact
                    ? dock * .163
                    : tallInset
                    ? dock * .026
                    : 0,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0x36ffffff),
                    Color(0x20daedff),
                    Color(0x40b1f2ff),
                  ],
                ),
                border: compact
                    ? null
                    : Border.all(width: .9, color: Colors.white30),
                borderRadius: BorderRadius.circular(compact ? 0 : dock * .405),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (var i = 0; i < 4; i++)
                    Expanded(
                      child: Center(
                        child: _slot(HomeLayout.dockStart + i, size, 0),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _slot(int index, double size, double labelSize) {
    final app = layout.slots[index];
    final isDock = index >= HomeLayout.dockStart;
    Widget icon = const SizedBox.expand();
    if (app != null) {
      final primary = app == LauncherApp.exercise;
      final name = app.title(context, data);
      Widget contents(Key? key) {
        final art = TileArt(app, key: key, size: size);
        return Semantics(
          button: true,
          label: name,
          excludeSemantics: true,
          child: isDock
              ? Center(child: art)
              : Column(
                  children: [
                    const SizedBox(height: 1),
                    art,
                    const SizedBox(height: 3.5),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ConstrainedBox(
                            // Keep short names (including the demo suffix)
                            // intact, but truncate long custom names.
                            constraints: BoxConstraints(maxWidth: size * 1.65),
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style:
                                  systemText(
                                    labelSize,
                                    color: Colors.white,
                                    weight: FontWeight.w500,
                                  ).copyWith(
                                    shadows: const [
                                      Shadow(
                                        blurRadius: 6,
                                        offset: Offset(0, 1),
                                        color: Color(0x96001830),
                                      ),
                                      Shadow(
                                        blurRadius: 12,
                                        color: Color(0x6600213c),
                                      ),
                                    ],
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        );
      }

      if (!editing) {
        icon = IconAnchor(
          builder: (key, bounds) => PressScale(
            key: primary ? const Key('launch-icon') : Key('tile-${app.name}'),
            onTap: () => openApp(bounds(), app),
            onLongPress: () => actions(bounds(), app),
            child: contents(key),
          ),
        );
      } else {
        icon = Draggable<int>(
          data: index,
          maxSimultaneousDrags: 1,
          dragAnchorStrategy: pointerDragAnchorStrategy,
          feedback: Transform.translate(
            offset: Offset(-size * .56, -size * .56),
            child: TileArt(app, size: size * 1.12),
          ),
          onDragUpdate: moveAtEdge,
          onDragEnd: (_) {
            edgeTimer?.cancel();
            dragLayout.value = null;
          },
          childWhenDragging: Opacity(
            opacity: .20,
            child: TileArt(app, size: size),
          ),
          child: AnimatedBuilder(
            animation: wiggle,
            child: contents(null),
            builder: (_, child) => Transform.rotate(
              angle: wiggle.isAnimating
                  ? (wiggle.value - .5) * .053 * (index.isEven ? 1 : -1)
                  : 0,
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  child!,
                  Positioned(
                    top: isDock ? 4 : -5,
                    left: 2,
                    child: GestureDetector(
                      key: Key('minus-${app.name}'),
                      onTap: () => remove(app),
                      behavior: HitTestBehavior.opaque,
                      child: const SizedBox.square(
                        dimension: 28,
                        child: Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color(0xffeeeeef),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              CupertinoIcons.minus,
                              size: 20,
                              color: Colors.black87,
                            ),
                          ),
                        ),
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
    return DragTarget<int>(
      key: Key('slot-$index'),
      onWillAcceptWithDetails: (details) {
        if (!editing || details.data == index) return false;
        dragLayout.value = layout.move(details.data, index);
        return true;
      },
      onLeave: (_) => dragLayout.value = null,
      onAcceptWithDetails: (details) {
        dragLayout.value = null;
        persist(layout.move(details.data, index));
      },
      builder: (_, candidates, _) => SizedBox.expand(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: candidates.isEmpty ? null : Colors.white30,
            borderRadius: BorderRadius.circular(16),
          ),
          child: !editing || app == null
              ? icon
              : ValueListenableBuilder<HomeLayout?>(
                  valueListenable: dragLayout,
                  child: icon,
                  builder: (_, preview, child) {
                    final to = preview?.slots.indexOf(app) ?? index;
                    // Animate neighbouring slots within one grid. A cross-page
                    // swap waits for the drop so the source remains draggable.
                    final samePage =
                        to ~/ HomeLayout.pageSize ==
                        index ~/ HomeLayout.pageSize;
                    return AnimatedSlide(
                      key: ValueKey(app),
                      duration: motion(context, 165),
                      curve: Curves.easeOutCubic,
                      offset: samePage
                          ? Offset(
                              (to % 4 - index % 4).toDouble(),
                              (to ~/ 4 - index ~/ 4).toDouble(),
                            )
                          : Offset.zero,
                      child: child,
                    );
                  },
                ),
        ),
      ),
    );
  }
}
