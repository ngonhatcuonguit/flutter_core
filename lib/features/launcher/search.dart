import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/art.dart';
import '../../core/localization.dart';
import '../../data/scenario.dart';
import 'appearance.dart';
import 'artwork.dart';
import 'layout.dart';
import 'library.dart' show AppAction;

/// This surface filters the local demo library. It never queries
/// Siri, the system's installed apps, contacts or online results.
class SearchOverlay extends StatefulWidget {
  const SearchOverlay({
    super.key,
    required this.progress,
    required this.focus,
    required this.query,
    required this.data,
    required this.open,
    required this.actions,
    required this.close,
  });

  final double progress;
  final FocusNode focus;
  final TextEditingController query;
  final Scenario data;
  final AppAction open;
  final AppAction actions;
  final VoidCallback close;

  @override
  State<SearchOverlay> createState() => _SearchOverlayState();
}

class _SearchOverlayState extends State<SearchOverlay> {
  bool expanded = false;
  final firstIcon = GlobalKey<IconAnchorState>();

  List<LauncherApp> matches(String input) {
    final layout = HomeLayout.read(widget.data);
    if (normalize(input).isEmpty) {
      return {...suggestedApps, ...layout.installed}
          .where((app) => !layout.removed.contains(app))
          .take(expanded ? 8 : 4)
          .toList();
    }
    return layout.installed
        .where((app) => app.matches(context, widget.data, input))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final t = widget.progress;
    final width = math.min(490.0, media.size.width);
    final sigma = width * .073 * t;
    final bottom = math.max(media.viewPadding.bottom, media.viewInsets.bottom);
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: sigma,
          sigmaY: sigma,
          tileMode: TileMode.clamp,
        ),
        child: DecoratedBox(
          key: const Key('search-backdrop'),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xff45586a).withValues(alpha: .95 * t),
                const Color(0xff44576a).withValues(alpha: .91 * t),
                const Color(0xff313136).withValues(alpha: .64 * t),
                const Color(0xff282634).withValues(alpha: .62 * t),
                const Color(0xff17171d).withValues(alpha: .68 * t),
              ],
              stops: const [0, .078, .24, .43, 1],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Semantics(
                label: context.tr('cancel'),
                button: true,
                child: GestureDetector(
                  key: const Key('dismiss-search'),
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.close,
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: width,
                  child: Opacity(
                    opacity: t,
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: math.max(0, media.padding.top - 6),
                        bottom: bottom + 8,
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Transform.translate(
                                offset: Offset(0, -22 * (1 - t)),
                                child: SingleChildScrollView(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: width * .047,
                                  ),
                                  child: ValueListenableBuilder(
                                    valueListenable: widget.query,
                                    builder: (context, editing, _) {
                                      final empty = normalize(
                                        editing.text,
                                      ).isEmpty;
                                      final apps = matches(editing.text);
                                      if (apps.isEmpty) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 24,
                                          ),
                                          child: Text(
                                            context.tr('empty'),
                                            style: systemText(
                                              16,
                                              color: Colors.white,
                                            ),
                                          ),
                                        );
                                      }
                                      return _section(width, empty, apps);
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Transform.translate(
                            offset: Offset(0, 14 * (1 - t)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: _field(),
                            ),
                          ),
                        ],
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

  Widget _section(double width, bool suggestions, List<LauncherApp> apps) {
    final title = context.tr(suggestions ? 'home.suggest' : 'home.apps');
    final textStyle = systemText(
      16,
      color: Colors.white,
      weight: FontWeight.w500,
    );
    final large = MediaQuery.textScalerOf(context).scale(16) * 16 > width;
    final controls = [
      Text(title, style: textStyle),
      if (suggestions)
        GestureDetector(
          key: const Key('toggle-suggestions'),
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => expanded = !expanded),
          child: Semantics(
            button: true,
            expanded: expanded,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Align(
                widthFactor: 1,
                alignment: Alignment.centerRight,
                child: Text(
                  context.tr(expanded ? 'home.less' : 'home.more'),
                  style: textStyle,
                ),
              ),
            ),
          ),
        ),
    ];
    final count = apps.length;
    final columns = large ? 2 : 4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Transform.translate(
          offset: const Offset(0, 4),
          child: Container(
            alignment: Alignment.centerLeft,
            constraints: const BoxConstraints(minHeight: 44),
            width: double.infinity,
            child: OverflowBar(
              spacing: 6,
              alignment: MainAxisAlignment.spaceBetween,
              children: controls,
            ),
          ),
        ),
        Container(
          key: Key(suggestions ? 'suggestion-panel' : 'result-panel'),
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            width * .017,
            width * .0465,
            width * .017,
            width * .043,
          ),
          decoration: ShapeDecoration(
            color: const Color(0x29ffffff),
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(width * .09),
            ),
          ),
          child: resizeTransition(
            context,
            milliseconds: 240,
            alignment: Alignment.topCenter,
            child: Column(
              children: [
                for (var i = 0; i < count; i += columns) ...[
                  if (i > 0) const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var j = 0; j < columns; j++)
                        Expanded(
                          child: i + j >= count
                              ? const SizedBox.shrink()
                              : _tile(
                                  apps[i + j],
                                  math.min(width * .158, 72),
                                  i + j == 0,
                                ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _tile(LauncherApp app, double size, bool first) {
    final primary = app == LauncherApp.exercise;
    final name = app.title(context, widget.data);
    return IconAnchor(
      key: first ? firstIcon : null,
      builder: (key, bounds) => PressScale(
        key: primary
            ? const Key('result-icon')
            : Key('suggestion-${app.asset}'),
        onTap: () => widget.open(bounds(), app),
        onLongPress: () => widget.actions(bounds(), app),
        child: Semantics(
          label: name,
          button: true,
          excludeSemantics: true,
          child: Column(
            children: [
              TileArt(app, key: key, size: size),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  name,
                  maxLines: primary ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style:
                      systemText(
                        12,
                        color: Colors.white,
                        weight: FontWeight.w500,
                      ).copyWith(
                        shadows: const [
                          Shadow(
                            color: Color(0x47000000),
                            blurRadius: 4,
                            offset: Offset(0, 1),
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

  Widget _field() => Container(
    key: const Key('search-capsule'),
    constraints: const BoxConstraints(minHeight: 48),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(64),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x64ffffff),
          Color(0x08000000),
          Color(0x0a000000),
          Color(0x50ffffff),
        ],
        stops: [0, .065, .935, 1],
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x14000000),
          blurRadius: 6,
          offset: Offset(0, 1),
        ),
      ],
    ),
    padding: const EdgeInsets.all(.9),
    child: CupertinoTheme(
      data: const CupertinoThemeData(brightness: Brightness.dark),
      child: CupertinoTextField(
        key: const Key('launcher-query'),
        controller: widget.query,
        focusNode: widget.focus,
        cursorColor: const Color(0xff258dff),
        placeholder: context.tr('search'),
        placeholderStyle: systemText(17, color: const Color(0x74ffffff)),
        decoration: BoxDecoration(
          color: const Color(0x431a1820),
          borderRadius: BorderRadius.circular(64),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 9),
        prefix: const Padding(
          padding: EdgeInsets.only(left: 13),
          child: Icon(CupertinoIcons.search, color: Colors.white, size: 20),
        ),
        clearButtonMode: OverlayVisibilityMode.editing,
        style: systemText(17, color: Colors.white),
        keyboardType: TextInputType.text,
        keyboardAppearance: Brightness.dark,
        textInputAction: TextInputAction.search,
        autocorrect: false,
        onSubmitted: (value) {
          final results = matches(value);
          if (normalize(value).isNotEmpty && results.isNotEmpty) {
            final rect =
                firstIcon.currentState?.bounds() ??
                Rect.fromCenter(
                  center: MediaQuery.sizeOf(context).center(Offset.zero),
                  width: 60,
                  height: 60,
                );
            widget.open(rect, results.first);
          }
        },
      ),
    ),
  );
}
