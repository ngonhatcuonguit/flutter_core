import 'dart:math' as math;
import 'package:clock/clock.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/art.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../data/scenario.dart';
import 'appearance.dart';
import 'artwork.dart';
import 'layout.dart';

typedef AppAction = void Function(Rect, LauncherApp);

class AppLibrary extends StatefulWidget {
  const AppLibrary({
    super.key,
    required this.back,
    required this.data,
    required this.layout,
    required this.open,
    required this.actions,
  });
  final VoidCallback back;
  final Scenario data;
  final HomeLayout layout;
  final AppAction open;
  final AppAction actions;
  @override
  State<AppLibrary> createState() => _AppLibraryState();
}

class _AppLibraryState extends State<AppLibrary> {
  final field = FocusNode();
  final query = TextEditingController();
  String? group;
  final firstIcon = GlobalKey<IconAnchorState>();

  @override
  void initState() {
    super.initState();
    field.addListener(refresh);
    query.addListener(refresh);
  }

  void refresh() => setState(() {});

  @override
  void dispose() {
    field.dispose();
    query.dispose();
    super.dispose();
  }

  void closeList() {
    field.unfocus();
    query.clear();
    setState(() => group = null);
  }

  @override
  Widget build(BuildContext context) {
    final layout = widget.layout;
    final all = layout.installed;
    final groups = {
      'suggestions': suggestedApps.take(4),
      'recent': [
        LauncherApp.exercise,
        LauncherApp.store,
        LauncherApp.line,
        LauncherApp.youtube,
      ],
      ...libraryGroups,
    };
    final listing = group != null || query.text.isNotEmpty || field.hasFocus;
    final results =
        (groups[group] ?? all)
            .where(
              (app) =>
                  !layout.removed.contains(app) &&
                  (normalize(query.text).isEmpty ||
                      app.matches(context, widget.data, query.text)),
            )
            .toList()
          ..sort(
            (a, b) => normalize(
              a.title(context, widget.data),
            ).compareTo(normalize(b.title(context, widget.data))),
          );
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final margin = MediaQuery.sizeOf(context).width * .067;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (popped) return;
        if (listing) {
          closeList();
        } else {
          widget.back();
        }
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(margin, 25, margin, bottom),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: CupertinoTextField(
                    key: const Key('library-query'),
                    controller: query,
                    focusNode: field,
                    autocorrect: false,
                    textInputAction: TextInputAction.search,
                    placeholder: context.tr('home.${group ?? "library"}'),
                    placeholderStyle: systemText(
                      16,
                      color: Colors.white70,
                      weight: FontWeight.w500,
                    ),
                    style: systemText(16, color: Colors.white),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 8,
                    ),
                    prefix: Padding(
                      padding: EdgeInsets.only(
                        left: listing
                            ? 15
                            : math.max(
                                10,
                                (MediaQuery.sizeOf(context).width -
                                            margin * 2) *
                                        .5 -
                                    92,
                              ),
                      ),
                      child: const Icon(
                        CupertinoIcons.search,
                        color: Colors.white70,
                        size: 21,
                      ),
                    ),
                    clearButtonMode: OverlayVisibilityMode.editing,
                    decoration: glass(28),
                    keyboardAppearance: Brightness.dark,
                    onSubmitted: (_) {
                      if (results.length == 1) {
                        final rect =
                            firstIcon.currentState?.bounds() ??
                            Rect.fromCenter(
                              center: MediaQuery.sizeOf(
                                context,
                              ).center(Offset.zero),
                              width: 60,
                              height: 60,
                            );
                        widget.open(rect, results.single);
                      }
                    },
                  ),
                ),
                if (listing)
                  CupertinoButton(
                    padding: const EdgeInsets.only(left: 9),
                    onPressed: closeList,
                    child: Text(
                      context.tr('cancel'),
                      style: systemText(15, color: Colors.white),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: motion(context, 200),
                child: listing
                    ? ListView.builder(
                        key: const Key('library-list'),
                        padding: const EdgeInsets.only(top: 16, bottom: 40),
                        itemCount: math.max(1, results.length),
                        itemBuilder: (ctx, i) {
                          if (results.isEmpty) {
                            return Center(
                              child: Text(
                                context.tr('empty'),
                                style: systemText(15, color: Colors.white),
                              ),
                            );
                          }
                          final app = results[i];
                          return IconAnchor(
                            key: i == 0 ? firstIcon : null,
                            builder: (key, bounds) => ListTile(
                              key: Key('library-${app.name}'),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 4,
                              ),
                              leading: TileArt(app, key: key, size: 46),
                              title: Text(
                                app.title(context, widget.data),
                                style: systemText(
                                  17,
                                  color: Colors.white,
                                  weight: FontWeight.w500,
                                ),
                              ),
                              onTap: () => widget.open(bounds(), app),
                              onLongPress: () => widget.actions(bounds(), app),
                            ),
                          );
                        },
                      )
                    : SingleChildScrollView(
                        key: const PageStorageKey('library-groups'),
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(top: 32, bottom: 40),
                        child: LayoutBuilder(
                          builder: (context, c) {
                            final width = (c.maxWidth - 24) / 2;
                            return Wrap(
                              spacing: 24,
                              runSpacing: 16,
                              children: [
                                for (final entry in groups.entries)
                                  if (entry.value.any(all.contains))
                                    folder(
                                      entry.key,
                                      entry.value.where(all.contains).toList(),
                                      width,
                                    ),
                              ],
                            );
                          },
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget folder(String id, List<LauncherApp> apps, double width) {
    // Subtract the glass border as well as the padding and centre gap.
    final size = (width * (1 - .076 * 2 - .07) - 1.6) / 2 - .01;
    final title = context.tr('home.$id');
    void expand() => setState(() => group = id);
    return SizedBox(
      width: width,
      child: Column(
        children: [
          Container(
            key: Key('group-$id'),
            height: width,
            width: width,
            padding: EdgeInsets.all(width * .076),
            decoration: glass(width * .22),
            child: Wrap(
              spacing: width * .07,
              runSpacing: width * .07,
              children: [
                for (final app in apps.take(apps.length > 4 ? 3 : 4))
                  IconAnchor(
                    builder: (key, bounds) => PressScale(
                      onTap: () => widget.open(bounds(), app),
                      onLongPress: () => widget.actions(bounds(), app),
                      child: Semantics(
                        button: true,
                        label: app.title(context, widget.data),
                        child: TileArt(app, key: key, size: size),
                      ),
                    ),
                  ),
                if (apps.length > 4)
                  PressScale(
                    onTap: expand,
                    child: Semantics(
                      label: title,
                      button: true,
                      child: SizedBox.square(
                        dimension: size,
                        child: Wrap(
                          spacing: size * .08,
                          runSpacing: size * .08,
                          children: [
                            for (final app in apps.skip(3).take(4))
                              TileArt(app, size: size * .455),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          GestureDetector(
            onTap: expand,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: systemText(
                  13,
                  color: Colors.white,
                  weight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

BoxDecoration glass(double radius) => BoxDecoration(
  gradient: const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x4effffff), Color(0x24ffffff)],
  ),
  border: Border.all(color: Colors.white24, width: .8),
  borderRadius: BorderRadius.circular(radius),
);

class TodayView extends StatelessWidget {
  const TodayView({super.key});

  @override
  Widget build(BuildContext context) {
    final time = clock.now();
    Widget card(Color color, List<Widget> contents) => Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: color,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: contents,
      ),
    );
    return ListView(
      key: const Key('today-view'),
      padding: const EdgeInsets.all(24),
      children: [
        card(Colors.white.withValues(alpha: .92), [
          Text(
            context.tr('weekdays').split('|')[time.weekday - 1],
            style: systemText(15, color: Colors.red, weight: FontWeight.w600),
          ),
          Text('${time.day}', style: systemText(42, weight: FontWeight.w500)),
          const SizedBox(height: 24),
          Text(
            context.tr('home.events'),
            style: systemText(15, color: Colors.black54),
          ),
        ]),
        const SizedBox(height: 18),
        card(const Color(0xe83078c6), [
          Text(
            context.tr('home.weather'),
            style: systemText(20, color: Colors.white, weight: FontWeight.w600),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('18°', style: systemText(48, color: Colors.white)),
              const Icon(
                CupertinoIcons.sun_max_fill,
                size: 44,
                color: Colors.amber,
              ),
            ],
          ),
          Text(
            context.tr('home.sunny'),
            style: systemText(16, color: Colors.white),
          ),
        ]),
        const SizedBox(height: 18),
        card(const Color(0xdc282938), [
          const Icon(
            CupertinoIcons.music_note_2,
            color: Colors.pinkAccent,
            size: 34,
          ),
          const SizedBox(height: 22),
          Text(
            context.tr('home.music'),
            style: systemText(20, color: Colors.white, weight: FontWeight.w600),
          ),
        ]),
      ],
    );
  }
}
