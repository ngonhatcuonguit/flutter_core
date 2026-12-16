import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../data/scenario.dart';
import '../practice/practice.dart';
import 'artwork.dart';

class Launcher extends StatefulWidget {
  const Launcher({super.key, this.needsRecovery = false});
  final bool needsRecovery;
  @override
  State<Launcher> createState() => _LauncherState();
}

class _LauncherState extends State<Launcher> {
  final query = TextEditingController();
  final field = FocusNode();
  bool searching = false;
  bool opening = false;
  @override
  void initState() {
    super.initState();
    if (widget.needsRecovery) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Không đọc được cấu hình'),
            content: const Text(
              'Đang dùng mẫu tạm thời. Bản trên máy vẫn được giữ cho đến khi bạn lưu thay đổi trong Cấu hình.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Đã hiểu'),
              ),
            ],
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    field.dispose();
    query.dispose();
    super.dispose();
  }

  void search(bool show) {
    if (searching == show) return;
    if (show) {
      field.requestFocus();
    } else {
      field.unfocus();
      query.clear();
    }
    setState(() => searching = show);
  }

  Future<void> openApp(BuildContext source) async {
    if (opening) return;
    opening = true;
    final box = source.findRenderObject() as RenderBox;
    final center = box.localToGlobal(box.size.center(Offset.zero));
    final screen = MediaQuery.sizeOf(context);
    final anchor = Alignment(
      center.dx * 2 / screen.width - 1,
      center.dy * 2 / screen.height - 1,
    );
    search(false);
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 290,
        ),
        pageBuilder: (_, _, _) => const PracticePage(),
        transitionsBuilder: (_, animation, _, child) {
          final curve = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curve,
            child: ScaleTransition(
              alignment: anchor,
              scale: Tween<double>(begin: .17, end: 1).animate(curve),
              child: child,
            ),
          );
        },
      ),
    );
    opening = false;
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<ScenarioCubit>().state;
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
            onVerticalDragEnd: (details) {
              if ((details.primaryVelocity ?? 0) > 140) search(true);
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                const RepaintBoundary(child: CustomPaint(painter: Wallpaper())),
                SafeArea(
                  minimum: const EdgeInsets.only(bottom: 8),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 490),
                      child: LayoutBuilder(
                        builder: (context, c) {
                          final dock = (c.maxWidth * .25).clamp(74.0, 107.0);
                          final row = (c.maxHeight - dock - 55) / 6;
                          final size = math.min(
                            (c.maxWidth * .17).clamp(42.0, 73.0),
                            math.max(33.0, row - 24),
                          );
                          final labelSize = (size * .19).clamp(10.0, 13.0);
                          return Column(
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: c.maxWidth * .035,
                                  ),
                                  child: Column(
                                    children: [
                                      for (int i = 0; i < 6; i++)
                                        Expanded(
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              for (int j = 0; j < 4; j++)
                                                Expanded(
                                                  child:
                                                      i * 4 + j <
                                                          tileNames.length
                                                      ? _icon(
                                                          data,
                                                          i * 4 + j,
                                                          size,
                                                          labelSize,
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
                              SizedBox(
                                height: 49,
                                child: Center(
                                  child: GestureDetector(
                                    key: const Key('open-search'),
                                    onTap: () => search(true),
                                    child: Semantics(
                                      button: true,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 13,
                                          vertical: 7,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: .22,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            32,
                                          ),
                                          border: Border.all(
                                            color: Colors.white24,
                                            width: .6,
                                          ),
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
                                              style: jp(
                                                12,
                                                color: Colors.white,
                                                weight: 600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    dock * .36,
                                  ),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 19,
                                      sigmaY: 19,
                                    ),
                                    child: Container(
                                      height: dock,
                                      decoration: BoxDecoration(
                                        color: const Color(0x3a9ce6ff),
                                        border: Border.all(
                                          width: .8,
                                          color: Colors.white38,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          dock * .36,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          for (int i = 22; i < 26; i++)
                                            GestureDetector(
                                              onTap: () => outside(context),
                                              child: TileArt(i, size: size),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
                if (searching) _searchView(data),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _icon(Scenario data, int i, double size, double labelSize) {
    final primary = i == bankIndex;
    final name = primary
        ? data.launcher['displayName'] as String
        : tileNames[i];
    return Builder(
      builder: (ctx) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        key: primary ? const Key('launch-icon') : null,
        onTap: () => primary ? openApp(ctx) : outside(ctx),
        child: Semantics(
          button: true,
          label: name,
          excludeSemantics: true,
          child: Column(
            children: [
              const SizedBox(height: 3),
              TileArt(i, size: size),
              const SizedBox(height: 4),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (i < 17 && i != 7)
                        Icon(
                          CupertinoIcons.cloud_download,
                          size: labelSize + 1,
                          color: Colors.white,
                        ),
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textScaler: TextScaler.noScaling,
                          style: jp(labelSize, color: Colors.white, weight: 415)
                              .copyWith(
                                shadows: const [
                                  Shadow(
                                    blurRadius: 4,
                                    offset: Offset(0, 1),
                                    color: Colors.black54,
                                  ),
                                  Shadow(blurRadius: 6, color: Colors.black38),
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

  Widget _searchView(Scenario data) => ClipRect(
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
      child: ColoredBox(
        color: const Color(0x700a1b34),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              17,
              15,
              17,
              MediaQuery.viewInsetsOf(context).bottom + 6,
            ),
            child: Column(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => search(false),
                    child: ValueListenableBuilder(
                      valueListenable: query,
                      builder: (context, text, _) {
                        if (normalize(text.text).isEmpty) {
                          return const SizedBox.expand();
                        }
                        if (!data.matches(text.text)) {
                          return Center(
                            child: Text(
                              context.tr('empty'),
                              style: jp(16, color: Colors.white),
                            ),
                          );
                        }
                        return ListView(
                          padding: EdgeInsets.zero,
                          children: [
                            Text(
                              'アプリ',
                              style: jp(15, weight: 650, color: Colors.white),
                            ),
                            const SizedBox(height: 10),
                            Builder(
                              builder: (ctx) => GestureDetector(
                                key: const Key('result-icon'),
                                onTap: () => openApp(ctx),
                                child: Container(
                                  padding: const EdgeInsets.all(15),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: .18),
                                    borderRadius: BorderRadius.circular(23),
                                  ),
                                  child: Row(
                                    children: [
                                      const TileArt(bankIndex, size: 56),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Text(
                                          data.launcher['displayName'],
                                          style: jp(
                                            17,
                                            color: Colors.white,
                                            weight: 600,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        CupertinoIcons.chevron_right,
                                        size: 17,
                                        color: Colors.white70,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: CupertinoSearchTextField(
                        key: const Key('launcher-query'),
                        controller: query,
                        focusNode: field,
                        placeholder: context.tr('search'),
                        backgroundColor: Colors.white.withValues(alpha: .87),
                        borderRadius: BorderRadius.circular(17),
                        padding: const EdgeInsets.all(12),
                        style: jp(17),
                        autocorrect: false,
                        onSubmitted: (value) {
                          if (data.matches(value)) openApp(context);
                        },
                      ),
                    ),
                    TextButton(
                      onPressed: () => search(false),
                      child: Text(
                        context.tr('cancel'),
                        style: jp(14, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
